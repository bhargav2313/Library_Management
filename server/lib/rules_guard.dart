import 'dart:convert';

import 'package:library_model/library_model.dart';
import 'package:postgres/postgres.dart';
import 'package:relic/relic.dart';
import 'package:vyuh_blueprint_protocol/vyuh_blueprint_protocol.dart';

/// Enforces library business rules on `POST /api/actions/execute` for all
/// entry points (both the all-in-one Library Workflow and standalone entity
/// screens such as `/book_copy`, `/loan`, `/member`, and `/fine`).
///
/// Uses its own [Pool] / [Session] ([db]) instead of the single shared
/// request [Connection] so policy lookups never collide with an open `runTx`.
Middleware libraryRulesGuard(Session db) {
  return (Handler next) {
    return (Request request) async {
      if (request.method != Method.post ||
          !request.url.path.endsWith('/actions/execute')) {
        return next(request);
      }

      final rawBody = await request.readAsString();
      final forwarded = request.copyWith(
        body: Body.fromString(
          rawBody,
          mimeType: request.mimeType ?? MimeType.json,
        ),
      );

      final Object? decoded;
      try {
        decoded = jsonDecode(rawBody);
      } catch (_) {
        return next(forwarded);
      }
      if (decoded is! Map<String, Object?>) {
        return next(forwarded);
      }

      final ActionRequest actionRequest;
      try {
        actionRequest = actionRequestCodec.decode(decoded);
      } catch (_) {
        return next(forwarded);
      }

      for (final command in actionRequest.commands) {
        final qualified = '${command.module}.${command.entity}';
        final reason = switch (qualified) {
          'members.member' => await _checkMember(db, command),
          'books.book' => await _checkBook(db, command),
          'books.book_copy' => await _checkBookCopy(db, command),
          'circulation.loan' => await _checkLoan(db, command),
          'circulation.fine' => await _checkFine(db, command),
          _ => null,
        };
        if (reason != null) {
          final rejected = AuditRecord(
            id: 'guard:${actionRequest.id}',
            requestId: actionRequest.id,
            status: ActionRecordStatus.failed,
            failures: [
              ActionFailure.of(
                LibraryRules.policyBlockedError,
                commandId: command.id,
                params: {'reason': reason},
              ),
            ],
          );
          return Response.ok(
            body: Body.fromString(
              jsonEncode(auditRecordCodec.encode(rejected)),
              mimeType: MimeType.json,
            ),
          );
        }
      }

      return next(forwarded);
    };
  };
}

Future<List<Map<String, Object?>>> _selectAll(
  Session db,
  String sql, [
  Map<String, Object?>? params,
]) async {
  final result = await db.execute(
    params == null ? sql : Sql.named(sql),
    parameters: params,
  );
  return [for (final row in result) row.toColumnMap()];
}

Future<String?> _checkMember(
  Session db,
  ActionCommand command,
) async {
  final isCreate = command.action == BlueprintStandardAction.create;
  final isUpdate = command.action == BlueprintStandardAction.update;
  if (!isCreate && !isUpdate) return null;

  Map<String, Object?>? existing;
  if (isUpdate && command.entityId != null) {
    final rows = await _selectAll(
      db,
      'SELECT joined_on, validate_till FROM members.member_master '
      'WHERE id = @id AND archived_at IS NULL',
      {'id': command.entityId},
    );
    existing = rows.firstOrNull;
  }

  final joinedOn = LibraryRules.parseDateOnly(
    command.payload.containsKey('joined_on')
        ? command.payload['joined_on']
        : existing?['joined_on'],
  );
  final validateTill = LibraryRules.parseDateOnly(
    command.payload.containsKey('validate_till')
        ? command.payload['validate_till']
        : existing?['validate_till'],
  );
  final today = LibraryRules.dateOnly(DateTime.now().toUtc());
  final check = LibraryRules.checkMemberDates(
    joinedOn: joinedOn,
    validateTill: validateTill,
    today: today,
  );
  return check.allowed ? null : check.reason;
}

Future<String?> _checkBook(
  Session db,
  ActionCommand command,
) async {
  final isCreate = command.action == BlueprintStandardAction.create;
  final isUpdate = command.action == BlueprintStandardAction.update;
  if (!isCreate && !isUpdate) return null;

  final rawIsbn = command.payload['isbn']?.toString().trim();
  if (rawIsbn == null || rawIsbn.isEmpty) return null;

  final rows = await _selectAll(
    db,
    'SELECT id, book_name FROM books.book_master '
    'WHERE archived_at IS NULL AND isbn IS NOT NULL '
    'AND lower(btrim(isbn)) = lower(btrim(@isbn))',
    {'isbn': rawIsbn},
  );
  final clash = rows.where((r) => r['id']?.toString() != command.entityId).firstOrNull;
  if (clash != null) {
    return 'ISBN "$rawIsbn" already belongs to "${clash['book_name']}"';
  }
  return null;
}

Future<String?> _checkBookCopy(
  Session db,
  ActionCommand command,
) async {
  final isCreate = command.action == BlueprintStandardAction.create;
  final isUpdate = command.action == BlueprintStandardAction.update;
  if (!isCreate && !isUpdate) return null;

  final copies = await _selectAll(
    db,
    'SELECT id, rack_id, status::text AS status, condition::text AS condition '
    'FROM books.book_copy_master WHERE archived_at IS NULL',
  );
  final existing = isUpdate
      ? copies
            .where((c) => c['id']?.toString() == command.entityId)
            .firstOrNull
      : null;

  final rackId =
      command.payload['rack_id']?.toString() ??
      existing?['rack_id']?.toString();
  final status =
      command.payload['status']?.toString() ?? existing?['status']?.toString();
  final condition =
      command.payload['condition']?.toString() ??
      existing?['condition']?.toString();

  if (rackId == null || rackId.isEmpty) return null;
  if (status == 'retired' || condition == 'lost') return null;

  final racks = await _selectAll(
    db,
    'SELECT id, rack_code, rack_name, capacity '
    'FROM locations.rack_master WHERE id = @id AND archived_at IS NULL',
    {'id': rackId},
  );
  if (racks.isEmpty) return null;

  final check = LibraryRules.checkRackCapacity(
    rack: racks.first,
    allCopies: copies,
    ignoreCopyId: isUpdate ? command.entityId : null,
  );
  return check.allowed ? null : check.reason;
}

Future<String?> _checkLoan(
  Session db,
  ActionCommand command,
) async {
  final isCreate = command.action == BlueprintStandardAction.create;
  final isUpdate = command.action == BlueprintStandardAction.update;
  if (!isCreate && !isUpdate) return null;

  final today = LibraryRules.dateOnly(DateTime.now().toUtc());
  final loans = await _selectAll(
    db,
    'SELECT id, copy_id, member_id, due_date, renewal_count, status::text AS status '
    'FROM circulation.loan_master WHERE archived_at IS NULL',
  );
  final existing = isUpdate
      ? loans.where((l) => l['id']?.toString() == command.entityId).firstOrNull
      : null;

  final memberId =
      command.payload['member_id']?.toString() ??
      existing?['member_id']?.toString();
  final copyId =
      command.payload['copy_id']?.toString() ??
      existing?['copy_id']?.toString();
  if (memberId == null || copyId == null) return null;

  final members = await _selectAll(
    db,
    'SELECT id, membership_type::text AS membership_type, validate_till, is_active '
    'FROM members.member_master WHERE id = @id AND archived_at IS NULL',
    {'id': memberId},
  );
  final copies = await _selectAll(
    db,
    'SELECT id, book_id, status::text AS status, condition::text AS condition '
    'FROM books.book_copy_master WHERE id = @id AND archived_at IS NULL',
    {'id': copyId},
  );
  if (members.isEmpty || copies.isEmpty) return null;

  final fines = await _selectAll(
    db,
    'SELECT id, member_id, amount, paid_amount, waived_amount, status::text AS status '
    'FROM circulation.fine_master WHERE archived_at IS NULL',
  );
  final reservations = await _selectAll(
    db,
    'SELECT id, book_id, member_id, status::text AS status '
    'FROM circulation.reservation_master WHERE archived_at IS NULL',
  );

  if (isCreate) {
    final issuedOn =
        LibraryRules.parseDateOnly(command.payload['issued_on']) ?? today;
    final dueDate = LibraryRules.parseDateOnly(command.payload['due_date']);
    final check = LibraryRules.checkIssueEligibility(
      member: members.first,
      copy: copies.first,
      allLoans: loans,
      allFines: fines,
      allReservations: reservations,
      issuedOn: issuedOn,
      dueDate: dueDate,
    );
    return check.allowed ? null : check.reason;
  }

  // On update, ensure active due_date never exceeds member validate_till and
  // enforce renewal rules when renewal_count increases or due_date moves forward.
  if (existing != null) {
    final nextStatus =
        command.payload['status']?.toString() ??
        existing['status']?.toString() ??
        'issued';
    if (nextStatus != 'returned' && nextStatus != 'lost') {
      final oldRenewals = LibraryRules.asInt(existing['renewal_count']);
      final newRenewals = command.payload.containsKey('renewal_count')
          ? LibraryRules.asInt(command.payload['renewal_count'])
          : oldRenewals;
      final oldDue = LibraryRules.parseDateOnly(existing['due_date']);
      final newDue = command.payload.containsKey('due_date')
          ? LibraryRules.parseDateOnly(command.payload['due_date'])
          : oldDue;
      final validTill = LibraryRules.parseDateOnly(members.first['validate_till']);
      if (newDue != null && validTill != null && newDue.isAfter(validTill)) {
        return 'Due Date (${LibraryRules.formatIsoDate(newDue)}) cannot exceed member Valid Till (${LibraryRules.formatIsoDate(validTill)})';
      }
      final extendedDue =
          oldDue != null && newDue != null && newDue.isAfter(oldDue);
      if (newRenewals > oldRenewals || extendedDue) {
        final check = LibraryRules.checkRenewEligibility(
          loan: existing,
          member: members.first,
          copy: copies.first,
          allFines: fines,
          allReservations: reservations,
          asOfDate: today,
          newDueDate: newDue,
        );
        return check.allowed ? null : check.reason;
      }
    }
  }
  return null;
}

Future<String?> _checkFine(
  Session db,
  ActionCommand command,
) async {
  final isCreate = command.action == BlueprintStandardAction.create;
  final isUpdate = command.action == BlueprintStandardAction.update;
  if (!isCreate && !isUpdate) return null;

  Map<String, Object?>? existing;
  if (isUpdate && command.entityId != null) {
    final rows = await _selectAll(
      db,
      'SELECT id, amount, paid_amount, waived_amount, payment_mode::text AS payment_mode, '
      'settlement_note, transaction_screenshot '
      'FROM circulation.fine_master WHERE id = @id AND archived_at IS NULL',
      {'id': command.entityId},
    );
    if (rows.isEmpty) return null;
    existing = rows.first;
  }

  final total = command.payload.containsKey('amount')
      ? LibraryRules.asInt(command.payload['amount'])
      : LibraryRules.asInt(existing?['amount']);
  final oldPaid = LibraryRules.asInt(existing?['paid_amount']);
  final oldWaived = LibraryRules.asInt(existing?['waived_amount']);
  final newPaid = command.payload.containsKey('paid_amount')
      ? LibraryRules.asInt(command.payload['paid_amount'])
      : oldPaid;
  final newWaived = command.payload.containsKey('waived_amount')
      ? LibraryRules.asInt(command.payload['waived_amount'])
      : oldWaived;
  final newlyPaidDelta = newPaid > oldPaid ? newPaid - oldPaid : 0;
  final newlyWaivedDelta = newWaived > oldWaived ? newWaived - oldWaived : 0;
  final paymentMode =
      command.payload['payment_mode']?.toString() ??
      existing?['payment_mode']?.toString();
  final note =
      command.payload['settlement_note']?.toString() ??
      existing?['settlement_note']?.toString();
  final screenshot =
      command.payload['transaction_screenshot']?.toString() ??
      existing?['transaction_screenshot']?.toString();

  final evaluated = LibraryRules.checkFineSettlement(
    totalAmount: total,
    newPaidTotal: newPaid,
    newWaivedTotal: newWaived,
    newlyWaivedDelta: newlyWaivedDelta,
    newlyPaidDelta: newlyPaidDelta,
    paymentMode: paymentMode,
    screenshot: screenshot,
    note: note,
  );
  return evaluated.check.allowed ? null : evaluated.check.reason;
}
