import 'package:flutter/services.dart';
import 'package:library_model/library_model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vyuh_blueprint/vyuh_blueprint.dart' as bp;
import 'package:vyuh_blueprint_protocol/vyuh_blueprint_protocol.dart';
import 'package:vyuh_blueprint_ui/vyuh_blueprint_ui.dart';
import 'package:vyuh_cdx_ui/vyuh_cdx_ui.dart' as cdx;
import 'package:vyuh_query/vyuh_query.dart' as q;

import 'screenshot_picker.dart';

/// Shared mutations, validations, quick-edit dialogs, and standalone-entity
/// toolbar/record actions used by both the 7-step Library Workflow and every
/// individual entity route (`/member`, `/loan`, `/fine`, `/reservation`,
/// `/book`, `/book_copy`, `/category`, `/section`, `/rack`).
abstract final class LibraryActions {
  static final lettersOnlyPattern = RegExp(r"^[A-Za-z .'-]*$");
  static final validNamePattern = RegExp(r"^[A-Za-z][A-Za-z .'-]{1,}$");
  static final digitsOnlyPattern = RegExp(r'^[0-9]*$');
  static final validPhonePattern = RegExp(r'^[0-9]{10}$');
  static final validIsbnPattern = RegExp(
    r'^(?:[0-9]{9}[0-9Xx]|[0-9]{13}|[0-9]{1,5}-[0-9]{1,7}-[0-9]{1,7}-[0-9Xx])$',
  );
  static final validBarcodePattern = RegExp(r'^[A-Za-z0-9-]+$');

  static DateTime? parseDate(Object? raw) => LibraryRules.parseDateOnly(raw);

  static String formatDdMmYyyy(Object? raw) {
    final parsed = LibraryRules.parseDateOnly(raw);
    if (parsed == null) return '-';
    final d = parsed.day.toString().padLeft(2, '0');
    final m = parsed.month.toString().padLeft(2, '0');
    final y = parsed.year.toString().padLeft(4, '0');
    return '$d-$m-$y';
  }

  static int? recordVersion(Map<String, Object?>? row) {
    if (row == null) return null;
    for (final key in const ['version', 'system_version', 'record_version']) {
      final v = LibraryRules.asInt(row[key], fallback: -1);
      if (v > 0) return v;
    }
    final system = row['system'];
    if (system is Map) {
      final v = LibraryRules.asInt(system['version'], fallback: -1);
      if (v > 0) return v;
    }
    return null;
  }

  static String humanizeError(Object error) {
    final msg = presentBlueprintFailure(error)?.message.trim();
    if (msg != null && msg.isNotEmpty && !msg.startsWith('Instance of ')) {
      return msg;
    }
    return error.toString().replaceFirst('Exception: ', '');
  }

  /// Always loads the freshest record detail (including latest `version`) for
  /// update/delete operations so cached list rows never cause version mismatches.
  static Future<Map<String, Object?>> fetchFreshRow(
    HostUIBindingContext site,
    String entityType,
    Map<String, Object?> row,
  ) async {
    final id = row['id']?.toString();
    if (id == null || id.isEmpty) return row;
    final parts = entityType.split('.');
    final detailResp = await site.client.queryEntity(
      BlueprintStudioQueryRequest(
        entityType: entityType,
        module: parts.first,
        entity: parts.last,
        entityId: id,
        projection: 'detail',
        fetchMode: QueryFetchMode.refresh,
        cachePartition: site.cachePartition,
        metadata: const {'consumer': 'record_editor', 'working': true},
      ),
    );
    final detailValues = blueprintItemResult(detailResp).data?.values;
    if (detailValues == null) return row;
    return {...row, ...detailValues};
  }

  static Future<List<Map<String, Object?>>> queryAll(
    HostUIBindingContext site,
    String entityType,
  ) async {
    final response = await site.queries.get(
      q.CollectionRequest(
        source: q.EntitySource(entityType: entityType, projectionRef: 'list'),
        query: const q.Query(),
        arrangement: const q.Arrangement(),
        fetch: const q.OffsetFetchRequest(limit: 500, offset: 0),
      ),
    );
    return switch (response) {
      final q.FlatFetchResponse<ProjectionObject> flat => [
        for (final row in flat.records) row.values,
      ],
      final q.PartitionFetchResponse<ProjectionObject> part => [
        for (final bucket in part.partitions.values)
          for (final row in bucket.records) row.values,
      ],
      final q.TreeFetchResponse<ProjectionObject> tree => [
        for (final node in tree.nodes) node.record.values,
      ],
    };
  }

  static Future<void> mutate(
    HostUIBindingContext site,
    String entityType, {
    required bp.EditorOperation operation,
    required Map<String, Object?> values,
    Map<String, Object?>? existingRow,
  }) async {
    final mutateFn = site.recordMutation;
    final collection = site.blueprint.entityUIFor(entityType);
    if (mutateFn == null || collection == null) {
      throw StateError('Mutation not configured for $entityType');
    }
    var rowForMutation = existingRow;
    if (operation == bp.EditorOperation.update && existingRow != null) {
      rowForMutation = await fetchFreshRow(site, entityType, existingRow);
    }
    await mutateFn(collection, operation, values, rowForMutation);
  }

  static Future<void> deleteRecord(
    HostUIBindingContext site,
    String entityType,
    Map<String, Object?> existingRow,
  ) async {
    final fresh = await fetchFreshRow(site, entityType, existingRow);
    final id = fresh['id']?.toString();
    final version = recordVersion(fresh);
    if (id == null || id.isEmpty || version == null) {
      throw StateError('Cannot delete record without an id and version.');
    }
    final parts = entityType.split('.');
    final audit = await site.client.execute(
      BlueprintStudioActionRequest(
        entityType: entityType,
        module: parts.first,
        entity: parts.last,
        facetName: BlueprintStandardAction.facet,
        actionName: BlueprintStandardAction.delete,
        entityId: id,
        expectedVersion: version,
        payload: const {},
      ),
    );
    if (audit.status != ActionRecordStatus.committed) {
      final msgs = [
        for (final failure in audit.failures)
          presentBlueprintActionFailure(failure).message,
      ];
      throw StateError(
        msgs.isEmpty ? 'Delete was not committed.' : msgs.join('\n'),
      );
    }
  }

  static Future<void> renewMembership(
    HostUIBindingContext site,
    Map<String, Object?> member, {
    required DateTime today,
  }) async {
    final currentEnd = parseDate(member['validate_till']) ?? today;
    final base = currentEnd.isAfter(today) ? currentEnd : today;
    final nextEnd = DateTime.utc(base.year + 1, base.month, base.day);
    await mutate(
      site,
      'members.member',
      operation: bp.EditorOperation.update,
      existingRow: member,
      values: {
        'validate_till': LibraryRules.formatIsoDate(nextEnd),
        'is_active': true,
      },
    );
  }

  static Future<void> toggleActive(
    HostUIBindingContext site,
    String entityType,
    Map<String, Object?> row,
  ) async {
    final next = !(row['is_active'] == true);
    await mutate(
      site,
      entityType,
      operation: bp.EditorOperation.update,
      existingRow: row,
      values: {'is_active': next},
    );
  }

  static Future<void> renewLoan(
    HostUIBindingContext site, {
    required Map<String, Object?> loan,
    required Map<String, Object?> member,
    required Map<String, Object?> copy,
    required List<Map<String, Object?>> fines,
    required List<Map<String, Object?>> reservations,
    required DateTime today,
  }) async {
    final check = LibraryRules.checkRenewEligibility(
      loan: loan,
      member: member,
      copy: copy,
      allFines: fines,
      allReservations: reservations,
      asOfDate: today,
    );
    if (!check.allowed) {
      throw StateError(check.reason!);
    }
    final policy = LibraryRules.policyFor(
      member['membership_type']?.toString(),
    );
    final currentDue = parseDate(loan['due_date']) ?? today;
    final base = currentDue.isAfter(today) ? currentDue : today;
    final newDue = base.add(Duration(days: policy.loanDays));
    final renewals = LibraryRules.asInt(loan['renewal_count']) + 1;
    await mutate(
      site,
      'circulation.loan',
      operation: bp.EditorOperation.update,
      existingRow: loan,
      values: {
        'due_date': LibraryRules.formatIsoDate(newDue),
        'renewal_count': renewals,
        'status': 'issued',
      },
    );
  }

  static Future<int> returnLoan(
    HostUIBindingContext site, {
    required Map<String, Object?> loan,
    required Map<String, Object?>? copy,
    required List<Map<String, Object?>> allLoans,
    required List<Map<String, Object?>> reservations,
    required DateTime today,
  }) async {
    final due = parseDate(loan['due_date']) ?? today;
    final replacementPrice = copy == null
        ? LibraryRules.defaultReplacementPriceRs
        : LibraryRules.asInt(
            copy['replacement_price'],
            fallback: LibraryRules.defaultReplacementPriceRs,
          );
    final fineAmount = LibraryRules.calculateOverdueFine(
      dueDate: due,
      returnedOn: today,
      replacementPriceRs: replacementPrice,
    );

    await mutate(
      site,
      'circulation.loan',
      operation: bp.EditorOperation.update,
      existingRow: loan,
      values: {
        'returned_on': LibraryRules.formatIsoDate(today),
        'status': 'returned',
      },
    );

    if (copy != null) {
      final copyId = copy['id']?.toString();
      final loanId = loan['id']?.toString();
      final hasOtherActiveLoan = allLoans.any(
        (other) =>
            other['id']?.toString() != loanId &&
            other['copy_id']?.toString() == copyId &&
            (other['status']?.toString() == 'issued' ||
                other['status']?.toString() == 'overdue'),
      );
      if (!hasOtherActiveLoan) {
        var nextCopyStatus = 'available';
        final bookId = copy['book_id']?.toString();
        Map<String, Object?>? nextQueued;
        for (final r in reservations) {
          if (r['book_id']?.toString() == bookId &&
              r['status']?.toString() == 'queued') {
            nextQueued = r;
            break;
          }
        }
        if (nextQueued != null) {
          nextCopyStatus = 'reserved';
          final pickupDeadline = today.add(
            const Duration(days: LibraryRules.reservationPickupHoldDays),
          );
          await mutate(
            site,
            'circulation.reservation',
            operation: bp.EditorOperation.update,
            existingRow: nextQueued,
            values: {
              'status': 'ready_for_pickup',
              'pickup_deadline': LibraryRules.formatIsoDate(pickupDeadline),
            },
          );
        }
        await mutate(
          site,
          'books.book_copy',
          operation: bp.EditorOperation.update,
          existingRow: copy,
          values: {'status': nextCopyStatus},
        );
      }
    }

    if (fineAmount > 0) {
      await mutate(
        site,
        'circulation.fine',
        operation: bp.EditorOperation.create,
        values: {
          'loan_id': loan['id'].toString(),
          'member_id': loan['member_id'].toString(),
          'reason': 'overdue',
          'amount': fineAmount,
          'paid_amount': 0,
          'waived_amount': 0,
          'status': 'unpaid',
          'assessed_on': LibraryRules.formatIsoDate(today),
        },
      );
    }

    return fineAmount;
  }

  static Future<int> markLoanLost(
    HostUIBindingContext site, {
    required Map<String, Object?> loan,
    required Map<String, Object?>? copy,
    required DateTime today,
  }) async {
    final replacementPrice = copy == null
        ? LibraryRules.defaultReplacementPriceRs
        : LibraryRules.asInt(
            copy['replacement_price'],
            fallback: LibraryRules.defaultReplacementPriceRs,
          );
    await mutate(
      site,
      'circulation.loan',
      operation: bp.EditorOperation.update,
      existingRow: loan,
      values: {
        'returned_on': LibraryRules.formatIsoDate(today),
        'status': 'lost',
      },
    );
    if (copy != null) {
      await mutate(
        site,
        'books.book_copy',
        operation: bp.EditorOperation.update,
        existingRow: copy,
        values: {'condition': 'lost', 'status': 'retired'},
      );
    }
    if (replacementPrice > 0) {
      await mutate(
        site,
        'circulation.fine',
        operation: bp.EditorOperation.create,
        values: {
          'loan_id': loan['id'].toString(),
          'member_id': loan['member_id'].toString(),
          'reason': 'lost',
          'amount': replacementPrice,
          'paid_amount': 0,
          'waived_amount': 0,
          'status': 'unpaid',
          'assessed_on': LibraryRules.formatIsoDate(today),
          'settlement_note': 'Lost book replacement charge',
        },
      );
    }
    return replacementPrice;
  }

  static Future<String> settleFine(
    HostUIBindingContext site, {
    required Map<String, Object?> fine,
    required int addPaid,
    required int addWaived,
    required String note,
    required DateTime today,
    String? paymentMode,
    String? screenshot,
  }) async {
    final total = LibraryRules.asInt(fine['amount']);
    final newPaid = LibraryRules.asInt(fine['paid_amount']) + addPaid;
    final newWaived = LibraryRules.asInt(fine['waived_amount']) + addWaived;
    final effectiveMode = paymentMode ?? fine['payment_mode']?.toString();
    final effectiveScreenshot =
        screenshot ?? fine['transaction_screenshot']?.toString();
    final evaluated = LibraryRules.checkFineSettlement(
      totalAmount: total,
      newPaidTotal: newPaid,
      newWaivedTotal: newWaived,
      newlyWaivedDelta: addWaived,
      newlyPaidDelta: addPaid,
      paymentMode: effectiveMode,
      screenshot: effectiveScreenshot,
      note: note,
    );
    if (!evaluated.check.allowed) {
      throw StateError(evaluated.check.reason!);
    }
    await mutate(
      site,
      'circulation.fine',
      operation: bp.EditorOperation.update,
      existingRow: fine,
      values: {
        'paid_amount': newPaid,
        'waived_amount': newWaived,
        'payment_mode': ?paymentMode,
        'status': evaluated.nextStatus,
        if (evaluated.nextStatus == 'paid' || evaluated.nextStatus == 'waived')
          'settled_on': LibraryRules.formatIsoDate(today),
        if (note.trim().isNotEmpty) 'settlement_note': note.trim(),
        if (paymentMode == 'online' &&
            effectiveScreenshot != null &&
            effectiveScreenshot.isNotEmpty)
          'transaction_screenshot': effectiveScreenshot,
      },
    );
    return evaluated.nextStatus;
  }

  /// Shared modal for recording an Offline (mandatory textbox) or Online
  /// (mandatory transaction screenshot upload) payment, or waiving with note.
  static Future<({int entered, String note, String? mode, String? shot})?>
  showFineSettleDialog(
    BuildContext context,
    Map<String, Object?> fine,
    int balance, {
    required bool isWaive,
  }) async {
    final amountCtrl = TextEditingController(text: '$balance');
    final noteCtrl = TextEditingController();
    String? paymentMode;
    String? screenshotDataUrl;
    String? screenshotName;
    String? dialogError;

    final result =
        await showDialog<({int entered, String note, String? mode, String? shot})?>(
          context: context,
          builder: (ctx) => StatefulBuilder(
            builder: (ctx, setDialogState) => AlertDialog(
              title: Text(isWaive ? 'Waive Fine' : 'Collect Fine Payment'),
              content: SizedBox(
                width: 440,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: amountCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(digitsOnlyPattern),
                        ],
                        decoration: InputDecoration(
                          labelText: isWaive
                              ? 'Waive Amount (Rs) *'
                              : 'Payment Amount (Rs) *',
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (!isWaive) ...[
                        DropdownButtonFormField<String>(
                          isExpanded: true,
                          initialValue: paymentMode,
                          decoration: const InputDecoration(
                            labelText: 'Record Pay *',
                            hintText: 'Select Offline or Online',
                            border: OutlineInputBorder(),
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'offline',
                              child: Text('Offline'),
                            ),
                            DropdownMenuItem(
                              value: 'online',
                              child: Text('Online'),
                            ),
                          ],
                          onChanged: (v) => setDialogState(() {
                            paymentMode = v;
                            dialogError = null;
                          }),
                        ),
                        const SizedBox(height: 12),
                        if (paymentMode == 'offline')
                          TextField(
                            controller: noteCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Offline Payment Record *',
                              hintText: 'Cash receipt / desk voucher / reference',
                              border: OutlineInputBorder(),
                            ),
                            onChanged: (_) =>
                                setDialogState(() => dialogError = null),
                          ),
                        if (paymentMode == 'online')
                          TransactionScreenshotField(
                            value: screenshotDataUrl,
                            fileName: screenshotName,
                            onChanged: (picked) => setDialogState(() {
                              screenshotDataUrl = picked.dataUrl;
                              screenshotName = picked.fileName;
                              dialogError = null;
                            }),
                          ),
                      ] else
                        TextField(
                          controller: noteCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Waiver Reason *',
                            hintText: 'Required reason for waiving fine',
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (_) =>
                              setDialogState(() => dialogError = null),
                        ),
                      if (dialogError != null) ...[
                        const SizedBox(height: 10),
                        Text(
                          dialogError!,
                          style: TextStyle(
                            color: Theme.of(ctx).colorScheme.error,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(null),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    final entered = int.tryParse(amountCtrl.text.trim()) ?? 0;
                    if (entered <= 0 || entered > balance) {
                      setDialogState(
                        () => dialogError =
                            'Amount must be between 1 and Rs $balance.',
                      );
                      return;
                    }
                    final total = LibraryRules.asInt(fine['amount']);
                    final newPaid =
                        LibraryRules.asInt(fine['paid_amount']) +
                        (isWaive ? 0 : entered);
                    final newWaived =
                        LibraryRules.asInt(fine['waived_amount']) +
                        (isWaive ? entered : 0);
                    final evaluated = LibraryRules.checkFineSettlement(
                      totalAmount: total,
                      newPaidTotal: newPaid,
                      newWaivedTotal: newWaived,
                      newlyWaivedDelta: isWaive ? entered : 0,
                      newlyPaidDelta: isWaive ? 0 : entered,
                      paymentMode: isWaive ? null : paymentMode,
                      screenshot: screenshotDataUrl,
                      note: noteCtrl.text,
                    );
                    if (!evaluated.check.allowed) {
                      setDialogState(
                        () => dialogError = evaluated.check.reason,
                      );
                      return;
                    }
                    Navigator.of(ctx).pop((
                      entered: entered,
                      note: noteCtrl.text,
                      mode: isWaive ? null : paymentMode,
                      shot: screenshotDataUrl,
                    ));
                  },
                  child: Text(isWaive ? 'Confirm Waiver' : 'Record Payment'),
                ),
              ],
            ),
          ),
        );
    amountCtrl.dispose();
    noteCtrl.dispose();
    return result;
  }

  static Future<void> promptAndSettleFine(
    BuildContext context,
    HostUIBindingContext site,
    Map<String, Object?> fine, {
    required bool isWaive,
    required DateTime today,
    VoidCallback? onDone,
  }) async {
    final balance = LibraryRules.fineBalanceOf(fine);
    if (balance <= 0) {
      await _showInfo(context, 'This fine is already settled.');
      return;
    }
    final result = await showFineSettleDialog(
      context,
      fine,
      balance,
      isWaive: isWaive,
    );
    if (result != null && context.mounted) {
      await _runWithToast(context, () async {
        final nextStatus = await settleFine(
          site,
          fine: fine,
          addPaid: isWaive ? 0 : result.entered,
          addWaived: isWaive ? result.entered : 0,
          note: result.note,
          paymentMode: result.mode,
          screenshot: result.shot,
          today: today,
        );
        site.refresh?.call();
        onDone?.call();
        return 'Fine updated ($nextStatus)';
      });
    }
  }

  static Future<bool> confirmAndDelete(
    BuildContext context,
    HostUIBindingContext site,
    String entityType,
    Map<String, Object?> row, {
    String? displayLabel,
    VoidCallback? onDone,
  }) async {
    final label =
        displayLabel ??
        row['member_name']?.toString() ??
        row['book_name']?.toString() ??
        row['category_name']?.toString() ??
        row['section_name']?.toString() ??
        row['rack_name']?.toString() ??
        row['copy_code']?.toString() ??
        row['loan_code']?.toString() ??
        row['reservation_code']?.toString() ??
        row['fine_code']?.toString() ??
        'this record';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Record'),
        content: Text('Delete "$label"? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
              foregroundColor: Theme.of(ctx).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return false;
    await _runWithToast(context, () async {
      await deleteRecord(site, entityType, row);
      site.refresh?.call();
      onDone?.call();
      return 'Deleted "$label"';
    });
    return true;
  }

  /// Opens an inline record editor dialog tailored to [entityType] with full
  /// validation parity across both Workflow and individual entity screens.
  static Future<bool> showQuickEditDialog(
    BuildContext context,
    HostUIBindingContext site,
    String entityType,
    Map<String, Object?> row, {
    required DateTime today,
    VoidCallback? onDone,
  }) async {
    final fresh = await fetchFreshRow(site, entityType, row);
    if (!context.mounted) return false;

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => _QuickEditDialog(
        site: site,
        entityType: entityType,
        initialRow: fresh,
        today: today,
      ),
    );
    if (saved == true) {
      site.refresh?.call();
      onDone?.call();
    }
    return saved == true;
  }

  static Future<Map<String, Object?>?> pickRowDialog(
    BuildContext context, {
    required String title,
    required List<Map<String, Object?>> rows,
    required String Function(Map<String, Object?> row) labelOf,
    String Function(Map<String, Object?> row)? subtitleOf,
  }) async {
    if (rows.isEmpty) {
      await _showInfo(context, 'No eligible records available.');
      return null;
    }
    return showDialog<Map<String, Object?>>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: 480,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 380),
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: rows.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (itemCtx, idx) {
                final r = rows[idx];
                final sub = subtitleOf?.call(r);
                return ListTile(
                  title: Text(labelOf(r)),
                  subtitle: sub == null || sub.isEmpty ? null : Text(sub),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(ctx).pop(r),
                );
              },
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(null),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  /// Header toolbar buttons shown beside `+ New` on every individual entity
  /// collection route (`HostUIBindings.listActions`).
  static Map<String, HostUIListActionsBuilder> buildListActions(
    DateTime Function() getToday,
  ) => {
    'members.member': (site, rows) => [
      HostUIListAction(
        key: 'member.edit',
        label: 'Edit',
        icon: Icons.edit_outlined,
        onPressed: (ctx) async {
          final picked = await pickRowDialog(
            ctx,
            title: 'Select Member to Edit',
            rows: rows,
            labelOf: (r) => '${r['member_code'] ?? ''} • ${r['member_name'] ?? ''}',
            subtitleOf: (r) =>
                '${r['email'] ?? ''} • Valid till: ${formatDdMmYyyy(r['validate_till'])}',
          );
          if (picked == null || !ctx.mounted) return;
          await showQuickEditDialog(
            ctx,
            site,
            'members.member',
            picked,
            today: getToday(),
          );
        },
      ),
      HostUIListAction(
        key: 'member.renew',
        label: 'Renew +1 Yr',
        icon: Icons.autorenew,
        onPressed: (ctx) async {
          final picked = await pickRowDialog(
            ctx,
            title: 'Select Member to Renew (+1 Year)',
            rows: rows,
            labelOf: (r) => '${r['member_code'] ?? ''} • ${r['member_name'] ?? ''}',
            subtitleOf: (r) =>
                'Current valid till: ${formatDdMmYyyy(r['validate_till'])} • ${r['is_active'] == true ? 'Active' : 'Inactive'}',
          );
          if (picked == null || !ctx.mounted) return;
          await _runWithToast(ctx, () async {
            await renewMembership(site, picked, today: getToday());
            return 'Membership renewed for ${picked['member_name']}';
          });
        },
      ),
      HostUIListAction(
        key: 'member.toggle',
        label: 'Toggle Active',
        icon: Icons.toggle_on_outlined,
        onPressed: (ctx) async {
          final picked = await pickRowDialog(
            ctx,
            title: 'Activate / Deactivate Member',
            rows: rows,
            labelOf: (r) => '${r['member_code'] ?? ''} • ${r['member_name'] ?? ''}',
            subtitleOf: (r) =>
                'Status: ${r['is_active'] == true ? 'Active' : 'Inactive'}',
          );
          if (picked == null || !ctx.mounted) return;
          await _runWithToast(ctx, () async {
            final next = !(picked['is_active'] == true);
            await toggleActive(site, 'members.member', picked);
            return next ? 'Member activated' : 'Member deactivated';
          });
        },
      ),
      HostUIListAction(
        key: 'member.delete',
        label: 'Delete',
        icon: Icons.delete_outline,
        onPressed: (ctx) async {
          final picked = await pickRowDialog(
            ctx,
            title: 'Select Member to Delete',
            rows: rows,
            labelOf: (r) => '${r['member_code'] ?? ''} • ${r['member_name'] ?? ''}',
          );
          if (picked == null || !ctx.mounted) return;
          await confirmAndDelete(ctx, site, 'members.member', picked);
        },
      ),
    ],
    'circulation.loan': (site, rows) => [
      HostUIListAction(
        key: 'loan.renew',
        label: 'Renew Loan',
        icon: Icons.update,
        onPressed: (ctx) async {
          final active = rows
              .where(
                (r) =>
                    r['status']?.toString() == 'issued' ||
                    r['status']?.toString() == 'overdue',
              )
              .toList();
          final picked = await pickRowDialog(
            ctx,
            title: 'Select Active Loan to Renew',
            rows: active,
            labelOf: (r) => '${r['loan_code'] ?? ''} • Due ${formatDdMmYyyy(r['due_date'])}',
            subtitleOf: (r) => 'Renewals used: ${r['renewal_count'] ?? 0}',
          );
          if (picked == null || !ctx.mounted) return;
          await _runWithToast(ctx, () async {
            final members = await queryAll(site, 'members.member');
            final copies = await queryAll(site, 'books.book_copy');
            final fines = await queryAll(site, 'circulation.fine');
            final reservations = await queryAll(site, 'circulation.reservation');
            final member = members
                .where((m) => m['id']?.toString() == picked['member_id']?.toString())
                .firstOrNull;
            final copy = copies
                .where((c) => c['id']?.toString() == picked['copy_id']?.toString())
                .firstOrNull;
            if (member == null || copy == null) {
              throw StateError('Member or book copy not found for this loan.');
            }
            await renewLoan(
              site,
              loan: picked,
              member: member,
              copy: copy,
              fines: fines,
              reservations: reservations,
              today: getToday(),
            );
            return 'Loan ${picked['loan_code']} renewed';
          });
        },
      ),
      HostUIListAction(
        key: 'loan.return',
        label: 'Return Book',
        icon: Icons.assignment_return_outlined,
        onPressed: (ctx) async {
          final active = rows
              .where(
                (r) =>
                    r['status']?.toString() == 'issued' ||
                    r['status']?.toString() == 'overdue',
              )
              .toList();
          final picked = await pickRowDialog(
            ctx,
            title: 'Select Loan to Return',
            rows: active,
            labelOf: (r) => '${r['loan_code'] ?? ''} • Due ${formatDdMmYyyy(r['due_date'])}',
          );
          if (picked == null || !ctx.mounted) return;
          await _runWithToast(ctx, () async {
            final copies = await queryAll(site, 'books.book_copy');
            final reservations = await queryAll(site, 'circulation.reservation');
            final copy = copies
                .where((c) => c['id']?.toString() == picked['copy_id']?.toString())
                .firstOrNull;
            final fineRs = await returnLoan(
              site,
              loan: picked,
              copy: copy,
              allLoans: rows,
              reservations: reservations,
              today: getToday(),
            );
            return fineRs > 0
                ? 'Book returned — Rs $fineRs overdue fine created'
                : 'Book returned on time';
          });
        },
      ),
      HostUIListAction(
        key: 'loan.lost',
        label: 'Mark Lost',
        icon: Icons.report_problem_outlined,
        onPressed: (ctx) async {
          final active = rows
              .where(
                (r) =>
                    r['status']?.toString() == 'issued' ||
                    r['status']?.toString() == 'overdue',
              )
              .toList();
          final picked = await pickRowDialog(
            ctx,
            title: 'Mark Active Loan as Lost',
            rows: active,
            labelOf: (r) => '${r['loan_code'] ?? ''} • Due ${formatDdMmYyyy(r['due_date'])}',
          );
          if (picked == null || !ctx.mounted) return;
          await _runWithToast(ctx, () async {
            final copies = await queryAll(site, 'books.book_copy');
            final copy = copies
                .where((c) => c['id']?.toString() == picked['copy_id']?.toString())
                .firstOrNull;
            final fineRs = await markLoanLost(
              site,
              loan: picked,
              copy: copy,
              today: getToday(),
            );
            return 'Copy marked lost — Rs $fineRs fine created';
          });
        },
      ),
      HostUIListAction(
        key: 'loan.edit',
        label: 'Edit',
        icon: Icons.edit_outlined,
        onPressed: (ctx) async {
          final picked = await pickRowDialog(
            ctx,
            title: 'Select Loan to Edit',
            rows: rows,
            labelOf: (r) => '${r['loan_code'] ?? ''} (${r['status'] ?? ''})',
            subtitleOf: (r) =>
                'Issued: ${formatDdMmYyyy(r['issued_on'])} • Due: ${formatDdMmYyyy(r['due_date'])}',
          );
          if (picked == null || !ctx.mounted) return;
          await showQuickEditDialog(
            ctx,
            site,
            'circulation.loan',
            picked,
            today: getToday(),
          );
        },
      ),
      HostUIListAction(
        key: 'loan.delete',
        label: 'Delete',
        icon: Icons.delete_outline,
        onPressed: (ctx) async {
          final picked = await pickRowDialog(
            ctx,
            title: 'Select Loan to Delete',
            rows: rows,
            labelOf: (r) => '${r['loan_code'] ?? ''} (${r['status'] ?? ''})',
          );
          if (picked == null || !ctx.mounted) return;
          await confirmAndDelete(ctx, site, 'circulation.loan', picked);
        },
      ),
    ],
    'circulation.fine': (site, rows) => [
      HostUIListAction(
        key: 'fine.pay',
        label: 'Pay Fine',
        icon: Icons.payments_outlined,
        onPressed: (ctx) async {
          final open = rows.where((r) => LibraryRules.fineBalanceOf(r) > 0).toList();
          final picked = await pickRowDialog(
            ctx,
            title: 'Select Unpaid Fine to Pay',
            rows: open,
            labelOf: (r) =>
                '${r['fine_code'] ?? ''} • Balance Rs ${LibraryRules.fineBalanceOf(r)}',
            subtitleOf: (r) =>
                'Reason: ${r['reason']} • Status: ${r['status']}',
          );
          if (picked == null || !ctx.mounted) return;
          await promptAndSettleFine(
            ctx,
            site,
            picked,
            isWaive: false,
            today: getToday(),
          );
        },
      ),
      HostUIListAction(
        key: 'fine.waive',
        label: 'Waive Fine',
        icon: Icons.money_off_csred_outlined,
        onPressed: (ctx) async {
          final open = rows.where((r) => LibraryRules.fineBalanceOf(r) > 0).toList();
          final picked = await pickRowDialog(
            ctx,
            title: 'Select Fine to Waive',
            rows: open,
            labelOf: (r) =>
                '${r['fine_code'] ?? ''} • Balance Rs ${LibraryRules.fineBalanceOf(r)}',
          );
          if (picked == null || !ctx.mounted) return;
          await promptAndSettleFine(
            ctx,
            site,
            picked,
            isWaive: true,
            today: getToday(),
          );
        },
      ),
      HostUIListAction(
        key: 'fine.edit',
        label: 'Edit',
        icon: Icons.edit_outlined,
        onPressed: (ctx) async {
          final picked = await pickRowDialog(
            ctx,
            title: 'Select Fine to Edit',
            rows: rows,
            labelOf: (r) =>
                '${r['fine_code'] ?? ''} • Rs ${r['amount'] ?? 0} (${r['status'] ?? ''})',
          );
          if (picked == null || !ctx.mounted) return;
          await showQuickEditDialog(
            ctx,
            site,
            'circulation.fine',
            picked,
            today: getToday(),
          );
        },
      ),
      HostUIListAction(
        key: 'fine.delete',
        label: 'Delete',
        icon: Icons.delete_outline,
        onPressed: (ctx) async {
          final picked = await pickRowDialog(
            ctx,
            title: 'Select Fine to Delete',
            rows: rows,
            labelOf: (r) => '${r['fine_code'] ?? ''}',
          );
          if (picked == null || !ctx.mounted) return;
          await confirmAndDelete(ctx, site, 'circulation.fine', picked);
        },
      ),
    ],
    'circulation.reservation': (site, rows) => [
      HostUIListAction(
        key: 'res.ready',
        label: 'Mark Ready',
        icon: Icons.mark_email_read_outlined,
        onPressed: (ctx) async {
          final queued = rows
              .where((r) => r['status']?.toString() == 'queued')
              .toList();
          final picked = await pickRowDialog(
            ctx,
            title: 'Mark Reservation Ready for Pickup',
            rows: queued,
            labelOf: (r) => '${r['reservation_code'] ?? ''}',
            subtitleOf: (r) => 'Reserved: ${formatDdMmYyyy(r['reserved_on'])}',
          );
          if (picked == null || !ctx.mounted) return;
          await _runWithToast(ctx, () async {
            final deadline = getToday().add(
              const Duration(days: LibraryRules.reservationPickupHoldDays),
            );
            await mutate(
              site,
              'circulation.reservation',
              operation: bp.EditorOperation.update,
              existingRow: picked,
              values: {
                'status': 'ready_for_pickup',
                'pickup_deadline': LibraryRules.formatIsoDate(deadline),
              },
            );
            return 'Reservation marked Ready for Pickup';
          });
        },
      ),
      HostUIListAction(
        key: 'res.cancel',
        label: 'Cancel Hold',
        icon: Icons.cancel_outlined,
        onPressed: (ctx) async {
          final open = rows
              .where(
                (r) =>
                    r['status']?.toString() == 'queued' ||
                    r['status']?.toString() == 'ready_for_pickup',
              )
              .toList();
          final picked = await pickRowDialog(
            ctx,
            title: 'Cancel Reservation Hold',
            rows: open,
            labelOf: (r) => '${r['reservation_code'] ?? ''} (${r['status'] ?? ''})',
          );
          if (picked == null || !ctx.mounted) return;
          await _runWithToast(ctx, () async {
            await mutate(
              site,
              'circulation.reservation',
              operation: bp.EditorOperation.update,
              existingRow: picked,
              values: {'status': 'cancelled'},
            );
            return 'Reservation cancelled';
          });
        },
      ),
      HostUIListAction(
        key: 'res.edit',
        label: 'Edit',
        icon: Icons.edit_outlined,
        onPressed: (ctx) async {
          final picked = await pickRowDialog(
            ctx,
            title: 'Select Reservation to Edit',
            rows: rows,
            labelOf: (r) => '${r['reservation_code'] ?? ''} (${r['status'] ?? ''})',
          );
          if (picked == null || !ctx.mounted) return;
          await showQuickEditDialog(
            ctx,
            site,
            'circulation.reservation',
            picked,
            today: getToday(),
          );
        },
      ),
      HostUIListAction(
        key: 'res.delete',
        label: 'Delete',
        icon: Icons.delete_outline,
        onPressed: (ctx) async {
          final picked = await pickRowDialog(
            ctx,
            title: 'Select Reservation to Delete',
            rows: rows,
            labelOf: (r) => '${r['reservation_code'] ?? ''}',
          );
          if (picked == null || !ctx.mounted) return;
          await confirmAndDelete(ctx, site, 'circulation.reservation', picked);
        },
      ),
    ],
    'category.category': (site, rows) => [
      HostUIListAction(
        key: 'cat.toggle',
        label: 'Toggle Active',
        icon: Icons.toggle_on_outlined,
        onPressed: (ctx) async {
          final picked = await pickRowDialog(
            ctx,
            title: 'Activate / Deactivate Category',
            rows: rows,
            labelOf: (r) => '${r['category_code'] ?? ''} • ${r['category_name'] ?? ''}',
            subtitleOf: (r) =>
                'Status: ${r['is_active'] == true ? 'Active' : 'Inactive'}',
          );
          if (picked == null || !ctx.mounted) return;
          await _runWithToast(ctx, () async {
            final next = !(picked['is_active'] == true);
            await toggleActive(site, 'category.category', picked);
            return next ? 'Category activated' : 'Category deactivated';
          });
        },
      ),
      ..._standardEditDeleteActions(
        entityType: 'category.category',
        titlePrefix: 'Category',
        labelOf: (r) => '${r['category_code'] ?? ''} • ${r['category_name'] ?? ''}',
        site: site,
        rows: rows,
        getToday: getToday,
      ),
    ],
    'books.book': (site, rows) => _standardEditDeleteActions(
      entityType: 'books.book',
      titlePrefix: 'Book',
      labelOf: (r) => '${r['book_code'] ?? ''} • ${r['book_name'] ?? ''}',
      site: site,
      rows: rows,
      getToday: getToday,
    ),
    'books.book_copy': (site, rows) => _standardEditDeleteActions(
      entityType: 'books.book_copy',
      titlePrefix: 'Book Copy',
      labelOf: (r) =>
          '${r['copy_code'] ?? ''} • ${r['barcode'] ?? '-'} (${r['status'] ?? ''})',
      site: site,
      rows: rows,
      getToday: getToday,
    ),
    'locations.section': (site, rows) => _standardEditDeleteActions(
      entityType: 'locations.section',
      titlePrefix: 'Section',
      labelOf: (r) => '${r['section_code'] ?? ''} • ${r['section_name'] ?? ''}',
      site: site,
      rows: rows,
      getToday: getToday,
    ),
    'locations.rack': (site, rows) => _standardEditDeleteActions(
      entityType: 'locations.rack',
      titlePrefix: 'Rack',
      labelOf: (r) =>
          '${r['rack_code'] ?? ''} • ${r['rack_name'] ?? ''} (Cap: ${r['capacity'] ?? 0})',
      site: site,
      rows: rows,
      getToday: getToday,
    ),
  };

  static List<HostUIListAction> _standardEditDeleteActions({
    required String entityType,
    required String titlePrefix,
    required String Function(Map<String, Object?>) labelOf,
    required HostUIBindingContext site,
    required List<Map<String, Object?>> rows,
    required DateTime Function() getToday,
  }) => [
    HostUIListAction(
      key: '$entityType.edit',
      label: 'Edit',
      icon: Icons.edit_outlined,
      onPressed: (ctx) async {
        final picked = await pickRowDialog(
          ctx,
          title: 'Select $titlePrefix to Edit',
          rows: rows,
          labelOf: labelOf,
        );
        if (picked == null || !ctx.mounted) return;
        await showQuickEditDialog(
          ctx,
          site,
          entityType,
          picked,
          today: getToday(),
        );
      },
    ),
    HostUIListAction(
      key: '$entityType.delete',
      label: 'Delete',
      icon: Icons.delete_outline,
      onPressed: (ctx) async {
        final picked = await pickRowDialog(
          ctx,
          title: 'Select $titlePrefix to Delete',
          rows: rows,
          labelOf: labelOf,
        );
        if (picked == null || !ctx.mounted) return;
        await confirmAndDelete(ctx, site, entityType, picked);
      },
    ),
  ];

  /// Quick-action strip shown at the top of every opened record's Summary dock
  /// or detail page so Edit, Delete, Renew, Return, Pay, Waive, etc. act directly
  /// on that record in one click.
  static HostUIRecordSummaryLineBuilder buildRecordQuickActionsBar(
    DateTime Function() getToday,
  ) => (HostUIBindingContext site) {
    final row = site.row;
    final entityType = site.collection?.entityType;
    if (row == null || entityType == null) return null;

    return _RecordQuickActionsBar(
      site: site,
      entityType: entityType,
      row: row,
      today: getToday(),
    );
  };

  static Future<void> _runWithToast(
    BuildContext context,
    Future<String> Function() fn,
  ) async {
    try {
      final msg = await fn();
      if (!context.mounted) return;
      await showBlueprintToast(context, msg, kind: cdx.CdxToastKind.success);
    } catch (error) {
      if (!context.mounted) return;
      await showBlueprintToast(
        context,
        humanizeError(error),
        kind: cdx.CdxToastKind.critical,
      );
    }
  }

  static Future<void> _showInfo(BuildContext context, String message) =>
      showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
}

class _RecordQuickActionsBar extends StatefulWidget {
  const _RecordQuickActionsBar({
    required this.site,
    required this.entityType,
    required this.row,
    required this.today,
  });

  final HostUIBindingContext site;
  final String entityType;
  final Map<String, Object?> row;
  final DateTime today;

  @override
  State<_RecordQuickActionsBar> createState() => _RecordQuickActionsBarState();
}

class _RecordQuickActionsBarState extends State<_RecordQuickActionsBar> {
  bool _busy = false;

  Future<void> _exec(Future<String> Function() fn) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final msg = await fn();
      widget.site.refresh?.call();
      if (!mounted) return;
      await showBlueprintToast(context, msg, kind: cdx.CdxToastKind.success);
    } catch (error) {
      if (!mounted) return;
      await showBlueprintToast(
        context,
        LibraryActions.humanizeError(error),
        kind: cdx.CdxToastKind.critical,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final type = widget.entityType;
    final row = widget.row;
    final status = row['status']?.toString() ?? '';
    final isActive = row['is_active'] == true;
    final fineBalance = LibraryRules.fineBalanceOf(row);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (type == 'members.member') ...[
            FilledButton.tonalIcon(
              onPressed: _busy
                  ? null
                  : () => _exec(() async {
                      await LibraryActions.renewMembership(
                        widget.site,
                        row,
                        today: widget.today,
                      );
                      return 'Membership renewed +1 year';
                    }),
              icon: const Icon(Icons.autorenew, size: 16),
              label: const Text('Renew +1 Yr'),
            ),
            OutlinedButton.icon(
              onPressed: _busy
                  ? null
                  : () => _exec(() async {
                      await LibraryActions.toggleActive(
                        widget.site,
                        'members.member',
                        row,
                      );
                      return isActive ? 'Member deactivated' : 'Member activated';
                    }),
              icon: const Icon(Icons.toggle_on_outlined, size: 16),
              label: Text(isActive ? 'Deactivate' : 'Activate'),
            ),
          ],
          if (type == 'circulation.loan' &&
              (status == 'issued' || status == 'overdue')) ...[
            FilledButton.tonalIcon(
              onPressed: _busy
                  ? null
                  : () => _exec(() async {
                      final members = await LibraryActions.queryAll(
                        widget.site,
                        'members.member',
                      );
                      final copies = await LibraryActions.queryAll(
                        widget.site,
                        'books.book_copy',
                      );
                      final fines = await LibraryActions.queryAll(
                        widget.site,
                        'circulation.fine',
                      );
                      final reservations = await LibraryActions.queryAll(
                        widget.site,
                        'circulation.reservation',
                      );
                      final member = members
                          .where(
                            (m) =>
                                m['id']?.toString() ==
                                row['member_id']?.toString(),
                          )
                          .firstOrNull;
                      final copy = copies
                          .where(
                            (c) =>
                                c['id']?.toString() ==
                                row['copy_id']?.toString(),
                          )
                          .firstOrNull;
                      if (member == null || copy == null) {
                        throw StateError('Member or copy missing');
                      }
                      await LibraryActions.renewLoan(
                        widget.site,
                        loan: row,
                        member: member,
                        copy: copy,
                        fines: fines,
                        reservations: reservations,
                        today: widget.today,
                      );
                      return 'Loan renewed';
                    }),
              icon: const Icon(Icons.update, size: 16),
              label: const Text('Renew Loan'),
            ),
            FilledButton.icon(
              onPressed: _busy
                  ? null
                  : () => _exec(() async {
                      final loans = await LibraryActions.queryAll(
                        widget.site,
                        'circulation.loan',
                      );
                      final copies = await LibraryActions.queryAll(
                        widget.site,
                        'books.book_copy',
                      );
                      final reservations = await LibraryActions.queryAll(
                        widget.site,
                        'circulation.reservation',
                      );
                      final copy = copies
                          .where(
                            (c) =>
                                c['id']?.toString() ==
                                row['copy_id']?.toString(),
                          )
                          .firstOrNull;
                      final fineRs = await LibraryActions.returnLoan(
                        widget.site,
                        loan: row,
                        copy: copy,
                        allLoans: loans,
                        reservations: reservations,
                        today: widget.today,
                      );
                      return fineRs > 0
                          ? 'Returned — Rs $fineRs overdue fine created'
                          : 'Book returned';
                    }),
              icon: const Icon(Icons.assignment_return_outlined, size: 16),
              label: const Text('Return Book'),
            ),
            OutlinedButton.icon(
              onPressed: _busy
                  ? null
                  : () => _exec(() async {
                      final copies = await LibraryActions.queryAll(
                        widget.site,
                        'books.book_copy',
                      );
                      final copy = copies
                          .where(
                            (c) =>
                                c['id']?.toString() ==
                                row['copy_id']?.toString(),
                          )
                          .firstOrNull;
                      final fineRs = await LibraryActions.markLoanLost(
                        widget.site,
                        loan: row,
                        copy: copy,
                        today: widget.today,
                      );
                      return 'Marked lost — Rs $fineRs fine created';
                    }),
              icon: const Icon(Icons.report_problem_outlined, size: 16),
              label: const Text('Mark Lost'),
            ),
          ],
          if (type == 'circulation.fine' && fineBalance > 0) ...[
            FilledButton.icon(
              onPressed: _busy
                  ? null
                  : () => LibraryActions.promptAndSettleFine(
                      context,
                      widget.site,
                      row,
                      isWaive: false,
                      today: widget.today,
                    ),
              icon: const Icon(Icons.payments_outlined, size: 16),
              label: Text('Pay Rs $fineBalance'),
            ),
            OutlinedButton.icon(
              onPressed: _busy
                  ? null
                  : () => LibraryActions.promptAndSettleFine(
                      context,
                      widget.site,
                      row,
                      isWaive: true,
                      today: widget.today,
                    ),
              icon: const Icon(Icons.money_off_csred_outlined, size: 16),
              label: const Text('Waive'),
            ),
          ],
          if (type == 'circulation.fine' &&
              (row['transaction_screenshot']?.toString().isNotEmpty ?? false))
            OutlinedButton.icon(
              onPressed: () => showScreenshotPreviewDialog(
                context,
                row['transaction_screenshot']!.toString(),
              ),
              icon: const Icon(Icons.image_outlined, size: 16),
              label: const Text('View Screenshot'),
            ),
          if (type == 'circulation.reservation') ...[
            if (status == 'queued')
              FilledButton.tonalIcon(
                onPressed: _busy
                    ? null
                    : () => _exec(() async {
                        final deadline = widget.today.add(
                          const Duration(
                            days: LibraryRules.reservationPickupHoldDays,
                          ),
                        );
                        await LibraryActions.mutate(
                          widget.site,
                          'circulation.reservation',
                          operation: bp.EditorOperation.update,
                          existingRow: row,
                          values: {
                            'status': 'ready_for_pickup',
                            'pickup_deadline': LibraryRules.formatIsoDate(
                              deadline,
                            ),
                          },
                        );
                        return 'Marked Ready for Pickup';
                      }),
                icon: const Icon(Icons.mark_email_read_outlined, size: 16),
                label: const Text('Mark Ready'),
              ),
            if (status == 'queued' || status == 'ready_for_pickup')
              OutlinedButton.icon(
                onPressed: _busy
                    ? null
                    : () => _exec(() async {
                        await LibraryActions.mutate(
                          widget.site,
                          'circulation.reservation',
                          operation: bp.EditorOperation.update,
                          existingRow: row,
                          values: {'status': 'cancelled'},
                        );
                        return 'Reservation cancelled';
                      }),
                icon: const Icon(Icons.cancel_outlined, size: 16),
                label: const Text('Cancel Hold'),
              ),
          ],
          if (type == 'category.category')
            OutlinedButton.icon(
              onPressed: _busy
                  ? null
                  : () => _exec(() async {
                      await LibraryActions.toggleActive(
                        widget.site,
                        'category.category',
                        row,
                      );
                      return isActive
                          ? 'Category deactivated'
                          : 'Category activated';
                    }),
              icon: const Icon(Icons.toggle_on_outlined, size: 16),
              label: Text(isActive ? 'Deactivate' : 'Activate'),
            ),
          OutlinedButton.icon(
            onPressed: _busy
                ? null
                : () => LibraryActions.showQuickEditDialog(
                    context,
                    widget.site,
                    type,
                    row,
                    today: widget.today,
                  ),
            icon: const Icon(Icons.edit_outlined, size: 16),
            label: const Text('Edit'),
          ),
          TextButton.icon(
            onPressed: _busy
                ? null
                : () async {
                    final deleted = await LibraryActions.confirmAndDelete(
                      context,
                      widget.site,
                      type,
                      row,
                    );
                    if (deleted) {
                      widget.site.closeRecord?.call();
                    }
                  },
            icon: Icon(
              Icons.delete_outline,
              size: 16,
              color: Theme.of(context).colorScheme.error,
            ),
            label: Text(
              'Delete',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickEditDialog extends StatefulWidget {
  const _QuickEditDialog({
    required this.site,
    required this.entityType,
    required this.initialRow,
    required this.today,
  });

  final HostUIBindingContext site;
  final String entityType;
  final Map<String, Object?> initialRow;
  final DateTime today;

  @override
  State<_QuickEditDialog> createState() => _QuickEditDialogState();
}

class _QuickEditDialogState extends State<_QuickEditDialog> {
  final _c1 = TextEditingController();
  final _c2 = TextEditingController();
  final _c3 = TextEditingController();
  final _c4 = TextEditingController();
  final _c5 = TextEditingController();
  String? _choice1;
  String? _choice2;
  bool _flag = true;
  DateTime? _date1;
  DateTime? _date2;
  String? _screenshotDataUrl;
  String? _screenshotName;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final r = widget.initialRow;
    switch (widget.entityType) {
      case 'locations.section':
        _c1.text = r['section_name']?.toString() ?? '';
        _c2.text = '${r['floor_no'] ?? 0}';
      case 'locations.rack':
        _c1.text = r['rack_name']?.toString() ?? '';
        _c2.text = '${r['capacity'] ?? 10}';
      case 'category.category':
        _c1.text = r['category_name']?.toString() ?? '';
        _c2.text = r['description']?.toString() ?? '';
        _flag = r['is_active'] == true;
      case 'books.book':
        _c1.text = r['book_name']?.toString() ?? '';
        _c2.text = r['author']?.toString() ?? '';
        _c3.text = r['isbn']?.toString() ?? '';
        _c4.text = r['publisher']?.toString() ?? '';
        _c5.text = r['publication_year']?.toString() ?? '';
      case 'books.book_copy':
        _c1.text = r['barcode']?.toString() ?? '';
        _c2.text = '${r['replacement_price'] ?? 500}';
        _choice1 = r['condition']?.toString() ?? 'good';
        _choice2 = r['status']?.toString() ?? 'available';
      case 'members.member':
        _c1.text = r['member_name']?.toString() ?? '';
        _c2.text = r['email']?.toString() ?? '';
        _c3.text = r['phone']?.toString() ?? '';
        _choice1 = r['membership_type']?.toString() ?? 'student';
        _date1 = LibraryRules.parseDateOnly(r['joined_on']);
        _date2 = LibraryRules.parseDateOnly(r['validate_till']);
        _flag = r['is_active'] == true;
      case 'circulation.loan':
        _date1 = LibraryRules.parseDateOnly(r['issued_on']);
        _date2 = LibraryRules.parseDateOnly(r['due_date']);
        _choice1 = r['status']?.toString() ?? 'issued';
        _c1.text = r['notes']?.toString() ?? '';
      case 'circulation.reservation':
        _choice1 = r['status']?.toString() ?? 'queued';
        _date1 = LibraryRules.parseDateOnly(r['pickup_deadline']);
      case 'circulation.fine':
        _choice1 = r['status']?.toString() ?? 'unpaid';
        _choice2 = r['payment_mode']?.toString();
        _c1.text = '${r['paid_amount'] ?? 0}';
        _c2.text = '${r['waived_amount'] ?? 0}';
        _c3.text = r['settlement_note']?.toString() ?? '';
        _screenshotDataUrl = r['transaction_screenshot']?.toString();
    }
  }

  @override
  void dispose() {
    _c1.dispose();
    _c2.dispose();
    _c3.dispose();
    _c4.dispose();
    _c5.dispose();
    super.dispose();
  }

  Map<String, Object?>? _buildValidatedPatch() {
    switch (widget.entityType) {
      case 'locations.section':
        if (_c1.text.trim().length < 2) {
          _error = 'Section name must be at least 2 characters.';
          return null;
        }
        final floor = int.tryParse(_c2.text.trim());
        if (floor == null || floor < -2 || floor > 20) {
          _error = 'Floor No must be between -2 and 20.';
          return null;
        }
        return {'section_name': _c1.text.trim(), 'floor_no': floor};

      case 'locations.rack':
        if (_c1.text.trim().isEmpty) {
          _error = 'Rack name is required.';
          return null;
        }
        final cap = int.tryParse(_c2.text.trim());
        if (cap == null || cap < 1 || cap > 500) {
          _error = 'Capacity must be between 1 and 500.';
          return null;
        }
        return {'rack_name': _c1.text.trim(), 'capacity': cap};

      case 'category.category':
        if (_c1.text.trim().length < 2) {
          _error = 'Category name must be at least 2 characters.';
          return null;
        }
        return {
          'category_name': _c1.text.trim(),
          'description': _c2.text.trim(),
          'is_active': _flag,
        };

      case 'books.book':
        if (_c1.text.trim().isEmpty) {
          _error = 'Book name is required.';
          return null;
        }
        if (!LibraryActions.validNamePattern.hasMatch(_c2.text.trim())) {
          _error = 'Author name must contain letters only (min 2 characters).';
          return null;
        }
        final isbn = _c3.text.trim();
        if (isbn.isNotEmpty && !LibraryActions.validIsbnPattern.hasMatch(isbn)) {
          _error = 'Enter a valid 10 or 13 digit ISBN.';
          return null;
        }
        final yrRaw = _c5.text.trim();
        final yr = yrRaw.isEmpty ? null : int.tryParse(yrRaw);
        if (yrRaw.isNotEmpty && (yr == null || yr < 1450 || yr > 2030)) {
          _error = 'Publication year must be between 1450 and 2030.';
          return null;
        }
        return {
          'book_name': _c1.text.trim(),
          'author': _c2.text.trim(),
          if (isbn.isNotEmpty) 'isbn': isbn,
          if (_c4.text.trim().isNotEmpty) 'publisher': _c4.text.trim(),
          'publication_year': ?yr,
        };

      case 'books.book_copy':
        final bc = _c1.text.trim();
        if (bc.isNotEmpty &&
            (bc.length < 3 || !LibraryActions.validBarcodePattern.hasMatch(bc))) {
          _error = 'Barcode must be 3+ letters, numbers, or hyphens.';
          return null;
        }
        final price = int.tryParse(_c2.text.trim());
        if (price == null || price < 0 || price > 100000) {
          _error = 'Replacement price must be between 0 and 100000.';
          return null;
        }
        return {
          if (bc.isNotEmpty) 'barcode': bc,
          'condition': _choice1 ?? 'good',
          'status': _choice2 ?? 'available',
          'replacement_price': price,
        };

      case 'members.member':
        if (!LibraryActions.validNamePattern.hasMatch(_c1.text.trim())) {
          _error = 'Member name must contain letters only (min 2 chars).';
          return null;
        }
        if (!_c2.text.contains('@') || !_c2.text.contains('.')) {
          _error = 'Enter a valid email address.';
          return null;
        }
        if (!LibraryActions.validPhonePattern.hasMatch(_c3.text.trim())) {
          _error = 'Enter a 10-digit phone number.';
          return null;
        }
        final dateCheck = LibraryRules.checkMemberDates(
          joinedOn: _date1,
          validateTill: _date2,
          today: widget.today,
        );
        if (!dateCheck.allowed) {
          _error = dateCheck.reason;
          return null;
        }
        return {
          'member_name': _c1.text.trim(),
          'email': _c2.text.trim().toLowerCase(),
          'phone': _c3.text.trim(),
          'membership_type': _choice1 ?? 'student',
          'joined_on': LibraryRules.formatIsoDate(_date1!),
          'validate_till': LibraryRules.formatIsoDate(_date2!),
          'is_active': _flag,
        };

      case 'circulation.loan':
        if (_date1 == null || _date2 == null) {
          _error = 'Issued On and Due Date are required.';
          return null;
        }
        if (_date1!.isAfter(widget.today)) {
          _error = 'Issued On cannot be in the future.';
          return null;
        }
        if (!_date2!.isAfter(_date1!)) {
          _error = 'Due Date must be after Issued On.';
          return null;
        }
        return {
          'issued_on': LibraryRules.formatIsoDate(_date1!),
          'due_date': LibraryRules.formatIsoDate(_date2!),
          'status': _choice1 ?? 'issued',
          'notes': _c1.text.trim(),
        };

      case 'circulation.reservation':
        return {
          'status': _choice1 ?? 'queued',
          if (_date1 != null)
            'pickup_deadline': LibraryRules.formatIsoDate(_date1!),
        };

      case 'circulation.fine':
        final total = LibraryRules.asInt(widget.initialRow['amount']);
        final oldPaid = LibraryRules.asInt(widget.initialRow['paid_amount']);
        final oldWaived = LibraryRules.asInt(widget.initialRow['waived_amount']);
        final newPaid = int.tryParse(_c1.text.trim()) ?? -1;
        final newWaived = int.tryParse(_c2.text.trim()) ?? -1;
        final deltaPaid = newPaid > oldPaid ? newPaid - oldPaid : 0;
        final deltaWaived = newWaived > oldWaived ? newWaived - oldWaived : 0;
        final evaluated = LibraryRules.checkFineSettlement(
          totalAmount: total,
          newPaidTotal: newPaid,
          newWaivedTotal: newWaived,
          newlyWaivedDelta: deltaWaived,
          newlyPaidDelta: deltaPaid,
          paymentMode: _choice2,
          screenshot: _screenshotDataUrl,
          note: _c3.text,
        );
        if (!evaluated.check.allowed) {
          _error = evaluated.check.reason;
          return null;
        }
        return {
          'paid_amount': newPaid,
          'waived_amount': newWaived,
          if (_choice2 != null) 'payment_mode': _choice2,
          'status': evaluated.nextStatus,
          if (evaluated.nextStatus == 'paid' ||
              evaluated.nextStatus == 'waived')
            'settled_on': LibraryRules.formatIsoDate(widget.today),
          if (_c3.text.trim().isNotEmpty) 'settlement_note': _c3.text.trim(),
          if (_choice2 == 'online' &&
              _screenshotDataUrl != null &&
              _screenshotDataUrl!.isNotEmpty)
            'transaction_screenshot': _screenshotDataUrl,
        };
    }
    return const {};
  }

  Future<void> _save() async {
    setState(() => _error = null);
    final patch = _buildValidatedPatch();
    if (patch == null) {
      setState(() {});
      return;
    }
    setState(() => _saving = true);
    try {
      await LibraryActions.mutate(
        widget.site,
        widget.entityType,
        operation: bp.EditorOperation.update,
        existingRow: widget.initialRow,
        values: patch,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = LibraryActions.humanizeError(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final title =
        widget.site.blueprint.entityUIFor(widget.entityType)?.recordTitle ??
        'Record';
    return AlertDialog(
      title: Text('Edit $title'),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ..._buildFields(),
              if (_error != null) ...[
                const SizedBox(height: 10),
                Text(
                  _error!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(_saving ? 'Saving...' : 'Save Changes'),
        ),
      ],
    );
  }

  List<Widget> _buildFields() {
    switch (widget.entityType) {
      case 'locations.section':
        return [
          TextField(
            controller: _c1,
            decoration: const InputDecoration(labelText: 'Section Name'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _c2,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Floor No (-2 to 20)'),
          ),
        ];

      case 'locations.rack':
        return [
          TextField(
            controller: _c1,
            decoration: const InputDecoration(labelText: 'Rack Name'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _c2,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.allow(LibraryActions.digitsOnlyPattern),
            ],
            decoration: const InputDecoration(labelText: 'Capacity (1..500)'),
          ),
        ];

      case 'category.category':
        return [
          TextField(
            controller: _c1,
            decoration: const InputDecoration(labelText: 'Category Name'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _c2,
            maxLines: 2,
            decoration: const InputDecoration(labelText: 'Description'),
          ),
          const SizedBox(height: 10),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Active'),
            value: _flag,
            onChanged: (v) => setState(() => _flag = v),
          ),
        ];

      case 'books.book':
        return [
          TextField(
            controller: _c1,
            decoration: const InputDecoration(labelText: 'Book Name'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _c2,
            inputFormatters: [
              FilteringTextInputFormatter.allow(
                LibraryActions.lettersOnlyPattern,
              ),
            ],
            decoration: const InputDecoration(labelText: 'Author (letters only)'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _c3,
            decoration: const InputDecoration(labelText: 'ISBN (10 or 13 digits)'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _c4,
            decoration: const InputDecoration(labelText: 'Publisher'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _c5,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.allow(LibraryActions.digitsOnlyPattern),
            ],
            decoration: const InputDecoration(
              labelText: 'Publication Year (1450..2030)',
            ),
          ),
        ];

      case 'books.book_copy':
        return [
          TextField(
            controller: _c1,
            decoration: const InputDecoration(labelText: 'Barcode'),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            isExpanded: true,
            initialValue: _choice1,
            decoration: const InputDecoration(labelText: 'Condition'),
            items: const [
              DropdownMenuItem(value: 'new_copy', child: Text('New')),
              DropdownMenuItem(value: 'good', child: Text('Good')),
              DropdownMenuItem(value: 'worn', child: Text('Worn')),
              DropdownMenuItem(value: 'damaged', child: Text('Damaged')),
              DropdownMenuItem(value: 'lost', child: Text('Lost')),
            ],
            onChanged: (v) => setState(() => _choice1 = v),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            isExpanded: true,
            initialValue: _choice2,
            decoration: const InputDecoration(labelText: 'Status'),
            items: const [
              DropdownMenuItem(value: 'available', child: Text('Available')),
              DropdownMenuItem(value: 'issued', child: Text('Issued')),
              DropdownMenuItem(value: 'reserved', child: Text('Reserved')),
              DropdownMenuItem(value: 'maintenance', child: Text('Maintenance')),
              DropdownMenuItem(value: 'retired', child: Text('Retired')),
            ],
            onChanged: (v) => setState(() => _choice2 = v),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _c2,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.allow(LibraryActions.digitsOnlyPattern),
            ],
            decoration: const InputDecoration(
              labelText: 'Replacement Price (Rs)',
            ),
          ),
        ];

      case 'members.member':
        final dateError = (_date1 != null &&
                _date2 != null &&
                _date2!.isBefore(_date1!))
            ? 'Validate Till must be on or after Joined On'
            : null;
        return [
          TextField(
            controller: _c1,
            inputFormatters: [
              FilteringTextInputFormatter.allow(
                LibraryActions.lettersOnlyPattern,
              ),
            ],
            decoration: const InputDecoration(labelText: 'Member Name'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _c2,
            decoration: const InputDecoration(labelText: 'Email'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _c3,
            maxLength: 10,
            keyboardType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.allow(LibraryActions.digitsOnlyPattern),
            ],
            decoration: const InputDecoration(labelText: 'Phone (10 digits)'),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            isExpanded: true,
            initialValue: _choice1,
            decoration: const InputDecoration(labelText: 'Membership Tier'),
            items: const [
              DropdownMenuItem(value: 'student', child: Text('Student')),
              DropdownMenuItem(value: 'staff', child: Text('Staff')),
              DropdownMenuItem(value: 'public', child: Text('Public')),
            ],
            onChanged: (v) => setState(() => _choice1 = v),
          ),
          const SizedBox(height: 10),
          cdx.DateTimePicker(
            mode: cdx.DateTimePickerMode.date,
            datePattern: 'DD-MM-YYYY',
            label: 'Joined On',
            value: _date1,
            firstDate: DateTime(1900),
            lastDate: widget.today,
            onChanged: (d) => setState(
              () => _date1 = d == null ? null : LibraryRules.dateOnly(d),
            ),
          ),
          const SizedBox(height: 10),
          cdx.DateTimePicker(
            mode: cdx.DateTimePickerMode.date,
            datePattern: 'DD-MM-YYYY',
            label: 'Validate Till',
            enabled: _date1 != null,
            value: _date2,
            firstDate: _date1 ?? DateTime(1900),
            lastDate: DateTime(2200),
            helperText: _date1 == null ? 'Select Joined On first' : null,
            errorText: dateError,
            onChanged: (d) => setState(
              () => _date2 = d == null ? null : LibraryRules.dateOnly(d),
            ),
          ),
          const SizedBox(height: 10),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Active'),
            value: _flag,
            onChanged: (v) => setState(() => _flag = v),
          ),
        ];

      case 'circulation.loan':
        return [
          cdx.DateTimePicker(
            mode: cdx.DateTimePickerMode.date,
            datePattern: 'DD-MM-YYYY',
            label: 'Issued On',
            value: _date1,
            firstDate: DateTime(1900),
            lastDate: widget.today,
            onChanged: (d) => setState(
              () => _date1 = d == null ? null : LibraryRules.dateOnly(d),
            ),
          ),
          const SizedBox(height: 10),
          cdx.DateTimePicker(
            mode: cdx.DateTimePickerMode.date,
            datePattern: 'DD-MM-YYYY',
            label: 'Due Date',
            value: _date2,
            firstDate: _date1 ?? DateTime(1900),
            lastDate: DateTime(2200),
            onChanged: (d) => setState(
              () => _date2 = d == null ? null : LibraryRules.dateOnly(d),
            ),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            isExpanded: true,
            initialValue: _choice1,
            decoration: const InputDecoration(labelText: 'Status'),
            items: const [
              DropdownMenuItem(value: 'issued', child: Text('Issued')),
              DropdownMenuItem(value: 'returned', child: Text('Returned')),
              DropdownMenuItem(value: 'overdue', child: Text('Overdue')),
              DropdownMenuItem(value: 'lost', child: Text('Lost')),
            ],
            onChanged: (v) => setState(() => _choice1 = v),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _c1,
            maxLines: 2,
            decoration: const InputDecoration(labelText: 'Notes'),
          ),
        ];

      case 'circulation.reservation':
        return [
          DropdownButtonFormField<String>(
            isExpanded: true,
            initialValue: _choice1,
            decoration: const InputDecoration(labelText: 'Status'),
            items: const [
              DropdownMenuItem(value: 'queued', child: Text('Queued')),
              DropdownMenuItem(
                value: 'ready_for_pickup',
                child: Text('Ready for Pickup'),
              ),
              DropdownMenuItem(value: 'fulfilled', child: Text('Fulfilled')),
              DropdownMenuItem(value: 'expired', child: Text('Expired')),
              DropdownMenuItem(value: 'cancelled', child: Text('Cancelled')),
            ],
            onChanged: (v) => setState(() => _choice1 = v),
          ),
          const SizedBox(height: 10),
          cdx.DateTimePicker(
            mode: cdx.DateTimePickerMode.date,
            datePattern: 'DD-MM-YYYY',
            label: 'Pickup Deadline',
            value: _date1,
            firstDate: DateTime(2000),
            lastDate: DateTime(2200),
            onChanged: (d) => setState(
              () => _date1 = d == null ? null : LibraryRules.dateOnly(d),
            ),
          ),
        ];

      case 'circulation.fine':
        return [
          Text(
            'Total Fine: Rs ${widget.initialRow['amount'] ?? 0}',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            isExpanded: true,
            initialValue: _choice2,
            decoration: const InputDecoration(
              labelText: 'Record Pay *',
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(value: 'offline', child: Text('Offline')),
              DropdownMenuItem(value: 'online', child: Text('Online')),
            ],
            onChanged: (v) => setState(() => _choice2 = v),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _c1,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.allow(LibraryActions.digitsOnlyPattern),
            ],
            decoration: const InputDecoration(labelText: 'Paid Amount (Rs)'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _c2,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.allow(LibraryActions.digitsOnlyPattern),
            ],
            decoration: const InputDecoration(labelText: 'Waived Amount (Rs)'),
          ),
          const SizedBox(height: 10),
          if (_choice2 == 'online')
            TransactionScreenshotField(
              value: _screenshotDataUrl,
              fileName: _screenshotName,
              onChanged: (picked) => setState(() {
                _screenshotDataUrl = picked.dataUrl;
                _screenshotName = picked.fileName;
              }),
            )
          else
            TextField(
              controller: _c3,
              decoration: const InputDecoration(
                labelText: 'Offline Payment Record / Waiver Note',
                border: OutlineInputBorder(),
              ),
            ),
        ];
    }
    return const [];
  }
}
