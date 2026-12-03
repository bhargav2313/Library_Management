import 'dart:async';

import 'package:flutter/services.dart';
import 'package:library_model/library_model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vyuh_blueprint/vyuh_blueprint.dart' as bp;
import 'package:vyuh_blueprint_ui/vyuh_blueprint_ui.dart';
import 'package:vyuh_cdx_ui/vyuh_cdx_ui.dart' as cdx;
import 'package:vyuh_property_ui/vyuh_property_ui.dart' show RegionScope;
import 'package:vyuh_query/vyuh_query.dart' as q;

import 'library_actions.dart';
import 'screenshot_picker.dart';

/// Guided 7-step Library Workflow workbench matching the structured
/// stepper + 2-column summary/readiness layout while keeping every
/// standalone entity route available in the navigation rail.
class LibraryWorkflowWorkspace extends StatefulWidget {
  const LibraryWorkflowWorkspace({super.key, required this.bindingContext});

  final HostUIBindingContext bindingContext;

  @override
  State<LibraryWorkflowWorkspace> createState() =>
      _LibraryWorkflowWorkspaceState();
}

enum _WorkflowStep {
  locations('Locations', 'Sections & Racks', Icons.shelves),
  categories('Categories', 'Book Genres', Icons.category_outlined),
  catalog('Books & Copies', 'Catalog & Shelf', Icons.menu_book_outlined),
  members('Members', 'Directory & Renew', Icons.people_outline),
  circulation('Issue / Return', 'Circulation Desk', Icons.swap_horiz),
  reservations('Reservations', 'Hold Queue', Icons.bookmark_added_outlined),
  fines('Fines & Review', 'Payments & Summary', Icons.payments_outlined);

  const _WorkflowStep(this.title, this.subtitle, this.icon);
  final String title;
  final String subtitle;
  final IconData icon;
}

class _LibraryWorkflowWorkspaceState extends State<LibraryWorkflowWorkspace> {
  static const _entityTypes = [
    'category.category',
    'books.book',
    'books.book_copy',
    'locations.section',
    'locations.rack',
    'members.member',
    'circulation.loan',
    'circulation.reservation',
    'circulation.fine',
  ];

  final Map<String, List<Map<String, Object?>>> _rows = {
    for (final t in _entityTypes) t: const [],
  };
  final List<StreamSubscription<q.FetchResponse<ProjectionObject>>> _subs = [];
  final Set<String> _loaded = {};
  int _stepIndex = 0;
  bool _busy = false;
  String? _errorBanner;

  _WorkflowStep get _step => _WorkflowStep.values[_stepIndex];

  @override
  void initState() {
    super.initState();
    _subscribeAll();
  }

  void _subscribeAll() {
    for (final entityType in _entityTypes) {
      final request = q.CollectionRequest(
        source: q.EntitySource(entityType: entityType, projectionRef: 'list'),
        query: const q.Query(),
        arrangement: const q.Arrangement(),
        fetch: const q.OffsetFetchRequest(limit: 500, offset: 0),
      );
      final sub = widget.bindingContext.queries
          .subscribe(request)
          .listen(
            (response) {
              if (!mounted) return;
              final list = switch (response) {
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
              setState(() {
                _rows[entityType] = list;
                _loaded.add(entityType);
              });
            },
            onError: (Object err) {
              if (!mounted) return;
              setState(() => _errorBanner = err.toString());
            },
          );
      _subs.add(sub);
    }
  }

  @override
  void dispose() {
    for (final sub in _subs) {
      sub.cancel();
    }
    super.dispose();
  }

  List<Map<String, Object?>> _of(String entityType) =>
      _rows[entityType] ?? const [];

  Map<String, Map<String, Object?>> _indexById(String entityType) => {
    for (final r in _of(entityType))
      if (r['id'] != null) r['id'].toString(): r,
  };

  DateTime get _today =>
      LibraryRules.dateOnly(bp.siteToday(RegionScope.of(context)));

  String _formatDdMmYyyy(Object? raw) {
    final parsed = LibraryRules.parseDateOnly(raw);
    if (parsed == null) return '-';
    final d = parsed.day.toString().padLeft(2, '0');
    final m = parsed.month.toString().padLeft(2, '0');
    final y = parsed.year.toString().padLeft(4, '0');
    return '$d-$m-$y';
  }

  Future<void> _runMutation(
    String entityType, {
    required bp.EditorOperation operation,
    required Map<String, Object?> values,
    Map<String, Object?>? existingRow,
  }) async {
    await LibraryActions.mutate(
      widget.bindingContext,
      entityType,
      operation: operation,
      values: values,
      existingRow: existingRow,
    );
  }

  Future<void> _editRecord(
    String entityType,
    Map<String, Object?> row,
  ) => LibraryActions.showQuickEditDialog(
    context,
    widget.bindingContext,
    entityType,
    row,
    today: _today,
  );

  Future<void> _deleteRecord(
    String entityType,
    Map<String, Object?> row,
  ) => LibraryActions.confirmAndDelete(
    context,
    widget.bindingContext,
    entityType,
    row,
  );

  Future<void> _guarded(String successMessage, Future<void> Function() fn) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _errorBanner = null;
    });
    try {
      await fn();
      if (!mounted) return;
      _toast(successMessage);
    } catch (error) {
      if (!mounted) return;
      final msg = LibraryActions.humanizeError(error);
      setState(() => _errorBanner = msg);
      _toast(msg, isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _toast(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Theme.of(context).colorScheme.error : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categories = _of('category.category');
    final books = _of('books.book');
    final copies = _of('books.book_copy');
    final sections = _of('locations.section');
    final racks = _of('locations.rack');
    final members = _of('members.member');
    final loans = _of('circulation.loan');
    final reservations = _of('circulation.reservation');
    final fines = _of('circulation.fine');

    final availableCopies = copies
        .where((c) => c['status']?.toString() == 'available')
        .length;
    final activeLoans = loans
        .where(
          (l) =>
              l['status']?.toString() == 'issued' ||
              l['status']?.toString() == 'overdue',
        )
        .length;
    final overdueLoans = loans.where((l) {
      final status = l['status']?.toString();
      if (status != 'issued' && status != 'overdue') return false;
      final due = LibraryRules.parseDateOnly(l['due_date']);
      return due != null && _today.isAfter(due);
    }).length;
    final openReservations = reservations
        .where(
          (r) =>
              r['status']?.toString() == 'queued' ||
              r['status']?.toString() == 'ready_for_pickup',
        )
        .length;
    final totalUnpaidRs = fines.fold<int>(
      0,
      (sum, f) => sum + LibraryRules.fineBalanceOf(f),
    );

    final hasCompletedCirculation =
        fines.isNotEmpty ||
        loans.any(
          (l) =>
              l['status']?.toString() == 'returned' ||
              l['status']?.toString() == 'lost',
        );

    final checklist = [
      (
        step: 0,
        label: 'Locations configured (${sections.length} sec, ${racks.length} racks)',
        done: sections.isNotEmpty && racks.isNotEmpty,
      ),
      (
        step: 1,
        label: 'Categories added (${categories.length})',
        done: categories.isNotEmpty,
      ),
      (
        step: 2,
        label: 'Books & physical copies stocked (${books.length}/${copies.length})',
        done: books.isNotEmpty && copies.isNotEmpty,
      ),
      (
        step: 3,
        label: 'Members registered (${members.length})',
        done: members.isNotEmpty,
      ),
      (
        step: 4,
        label: 'Circulation active (${loans.length} loans)',
        done: loans.isNotEmpty,
      ),
      (
        step: 5,
        label: 'Reservations tracked (${reservations.length})',
        done: reservations.isNotEmpty,
      ),
      (
        step: 6,
        label: totalUnpaidRs > 0
            ? 'Unpaid fines pending (Rs $totalUnpaidRs)'
            : hasCompletedCirculation
            ? 'All fines settled (Rs 0 unpaid)'
            : 'Awaiting return / fine settlement review',
        done: hasCompletedCirculation && totalUnpaidRs == 0,
      ),
    ];

    final theme = Theme.of(context);
    final loadingAll = _loaded.length < _entityTypes.length;
    final nextStep = _stepIndex < _WorkflowStep.values.length - 1
        ? _WorkflowStep.values[_stepIndex + 1]
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _WizardHeader(
          step: _step,
          stepIndex: _stepIndex,
          totalSteps: _WorkflowStep.values.length,
          busy: _busy || loadingAll,
          onJumpToCirculation: _stepIndex == _WorkflowStep.circulation.index
              ? null
              : () => setState(
                  () => _stepIndex = _WorkflowStep.circulation.index,
                ),
        ),
        const SizedBox(height: 12),
        _HorizontalStepperBar(
          currentStep: _stepIndex,
          completedSteps: {
            for (final item in checklist)
              if (item.done) item.step,
          },
          onStepTap: (idx) => setState(() => _stepIndex = idx),
        ),
        if (_errorBanner != null) ...[
          const SizedBox(height: 12),
          MaterialBanner(
            backgroundColor: theme.colorScheme.errorContainer,
            content: Text(
              _errorBanner!,
              style: TextStyle(color: theme.colorScheme.onErrorContainer),
            ),
            actions: [
              TextButton(
                onPressed: () => setState(() => _errorBanner = null),
                child: const Text('Dismiss'),
              ),
            ],
          ),
        ],
        const SizedBox(height: 14),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 980;
              final mainBody = _buildStepBody(
                categories: categories,
                books: books,
                copies: copies,
                sections: sections,
                racks: racks,
                members: members,
                loans: loans,
                reservations: reservations,
                fines: fines,
              );
              final rightRail = _SummaryAndReadinessRail(
                stepIndex: _stepIndex,
                currentStepTitle: _step.title,
                sectionsCount: sections.length,
                racksCount: racks.length,
                categoriesCount: categories.length,
                booksCount: books.length,
                copiesCount: copies.length,
                availableCopies: availableCopies,
                membersCount: members.length,
                activeLoans: activeLoans,
                overdueLoans: overdueLoans,
                openHolds: openReservations,
                unpaidFinesRs: totalUnpaidRs,
                checklist: checklist,
                onSelectStep: (idx) => setState(() => _stepIndex = idx),
              );

              if (wide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: mainBody,
                      ),
                    ),
                    const SizedBox(width: 16),
                    SizedBox(
                      width: 320,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: rightRail,
                      ),
                    ),
                  ],
                );
              }
              return SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    mainBody,
                    const SizedBox(height: 16),
                    rightRail,
                  ],
                ),
              );
            },
          ),
        ),
        _WizardFooterBar(
          stepIndex: _stepIndex,
          totalSteps: _WorkflowStep.values.length,
          nextLabel: nextStep == null
              ? 'Restart at Step 1'
              : 'Next: ${nextStep.title}',
          onBack: _stepIndex == 0
              ? null
              : () => setState(() => _stepIndex--),
          onNext: () => setState(() {
            _stepIndex = nextStep == null ? 0 : _stepIndex + 1;
          }),
        ),
      ],
    );
  }

  Widget _buildStepBody({
    required List<Map<String, Object?>> categories,
    required List<Map<String, Object?>> books,
    required List<Map<String, Object?>> copies,
    required List<Map<String, Object?>> sections,
    required List<Map<String, Object?>> racks,
    required List<Map<String, Object?>> members,
    required List<Map<String, Object?>> loans,
    required List<Map<String, Object?>> reservations,
    required List<Map<String, Object?>> fines,
  }) => switch (_step) {
    _WorkflowStep.locations => _LocationsStep(
      busy: _busy,
      sections: sections,
      racks: racks,
      copies: copies,
      onCreateSection: (v) => _guarded(
        'Section added',
        () => _runMutation(
          'locations.section',
          operation: bp.EditorOperation.create,
          values: v,
        ),
      ),
      onCreateRack: (v) => _guarded(
        'Rack added',
        () => _runMutation(
          'locations.rack',
          operation: bp.EditorOperation.create,
          values: v,
        ),
      ),
      onEditSection: (s) => _editRecord('locations.section', s),
      onDeleteSection: (s) => _deleteRecord('locations.section', s),
      onEditRack: (r) => _editRecord('locations.rack', r),
      onDeleteRack: (r) => _deleteRecord('locations.rack', r),
    ),
    _WorkflowStep.categories => _CategoriesStep(
      busy: _busy,
      categories: categories,
      onCreateCategory: (v) => _guarded(
        'Category added',
        () => _runMutation(
          'category.category',
          operation: bp.EditorOperation.create,
          values: v,
        ),
      ),
      onToggleCategory: (cat) {
        final next = !(cat['is_active'] == true);
        return _guarded(
          next ? 'Category activated' : 'Category deactivated',
          () => _runMutation(
            'category.category',
            operation: bp.EditorOperation.update,
            existingRow: cat,
            values: {'is_active': next},
          ),
        );
      },
      onEditCategory: (c) => _editRecord('category.category', c),
      onDeleteCategory: (c) => _deleteRecord('category.category', c),
    ),
    _WorkflowStep.catalog => _CatalogStep(
      today: _today,
      busy: _busy,
      categories: categories,
      books: books,
      copies: copies,
      racks: racks,
      formatDate: _formatDdMmYyyy,
      onCreateBook: (v) => _guarded(
        'Book added',
        () => _runMutation(
          'books.book',
          operation: bp.EditorOperation.create,
          values: v,
        ),
      ),
      onCreateCopy: (v) => _guarded(
        'Book copy added',
        () => _runMutation(
          'books.book_copy',
          operation: bp.EditorOperation.create,
          values: v,
        ),
      ),
      onEditBook: (b) => _editRecord('books.book', b),
      onDeleteBook: (b) => _deleteRecord('books.book', b),
      onEditCopy: (c) => _editRecord('books.book_copy', c),
      onDeleteCopy: (c) => _deleteRecord('books.book_copy', c),
    ),
    _WorkflowStep.members => _MembersStep(
      today: _today,
      busy: _busy,
      members: members,
      loans: loans,
      fines: fines,
      formatDate: _formatDdMmYyyy,
      onCreateMember: (v) => _guarded(
        'Member registered',
        () => _runMutation(
          'members.member',
          operation: bp.EditorOperation.create,
          values: v,
        ),
      ),
      onRenewMembership: (member) {
        final currentEnd =
            LibraryRules.parseDateOnly(member['validate_till']) ?? _today;
        final base = currentEnd.isAfter(_today) ? currentEnd : _today;
        final nextEnd = DateTime.utc(base.year + 1, base.month, base.day);
        return _guarded(
          'Membership renewed to ${_formatDdMmYyyy(nextEnd)}',
          () => _runMutation(
            'members.member',
            operation: bp.EditorOperation.update,
            existingRow: member,
            values: {
              'validate_till': LibraryRules.formatIsoDate(nextEnd),
              'is_active': true,
            },
          ),
        );
      },
      onToggleActive: (member) {
        final next = !(member['is_active'] == true);
        return _guarded(
          next ? 'Member activated' : 'Member deactivated',
          () => _runMutation(
            'members.member',
            operation: bp.EditorOperation.update,
            existingRow: member,
            values: {'is_active': next},
          ),
        );
      },
      onEditMember: (m) => _editRecord('members.member', m),
      onDeleteMember: (m) => _deleteRecord('members.member', m),
    ),
    _WorkflowStep.circulation => _CirculationStep(
      today: _today,
      busy: _busy,
      booksById: _indexById('books.book'),
      copies: copies,
      racksById: _indexById('locations.rack'),
      members: members,
      loans: loans,
      reservations: reservations,
      fines: fines,
      formatDate: _formatDdMmYyyy,
      onIssue: _handleIssueBook,
      onReturn: _handleReturnBook,
      onRenew: _handleRenewLoan,
      onMarkLost: _handleMarkLost,
      onEditLoan: (l) => _editRecord('circulation.loan', l),
      onDeleteLoan: (l) => _deleteRecord('circulation.loan', l),
    ),
    _WorkflowStep.reservations => _ReservationsStep(
      today: _today,
      busy: _busy,
      books: books,
      members: members,
      reservations: reservations,
      formatDate: _formatDdMmYyyy,
      onCreateReservation: (v) => _guarded(
        'Reservation placed',
        () => _runMutation(
          'circulation.reservation',
          operation: bp.EditorOperation.create,
          values: v,
        ),
      ),
      onUpdateReservation: (res, status, {DateTime? deadline}) => _guarded(
        'Reservation updated',
        () => _runMutation(
          'circulation.reservation',
          operation: bp.EditorOperation.update,
          existingRow: res,
          values: {
            'status': status,
            if (deadline != null)
              'pickup_deadline': LibraryRules.formatIsoDate(deadline),
          },
        ),
      ),
      onEditReservation: (r) => _editRecord('circulation.reservation', r),
      onDeleteReservation: (r) => _deleteRecord('circulation.reservation', r),
    ),
    _WorkflowStep.fines => _FinesStep(
      today: _today,
      busy: _busy,
      fines: fines,
      membersById: _indexById('members.member'),
      loansById: _indexById('circulation.loan'),
      formatDate: _formatDdMmYyyy,
      onSettleFine: _handleSettleFine,
      onEditFine: (f) => _editRecord('circulation.fine', f),
    ),
  };

  Future<void> _handleIssueBook({
    required Map<String, Object?> member,
    required Map<String, Object?> copy,
    required DateTime issuedOn,
    required DateTime dueDate,
    String notes = '',
  }) async {
    final loans = _of('circulation.loan');
    final fines = _of('circulation.fine');
    final reservations = _of('circulation.reservation');

    final check = LibraryRules.checkIssueEligibility(
      member: member,
      copy: copy,
      allLoans: loans,
      allFines: fines,
      allReservations: reservations,
      issuedOn: issuedOn,
      dueDate: dueDate,
    );
    if (!check.allowed) {
      setState(() => _errorBanner = check.reason);
      _toast(check.reason!, isError: true);
      return;
    }

    await _guarded('Book issued', () async {
      final copyId = copy['id']!.toString();
      final memberId = member['id']!.toString();
      final bookId = copy['book_id']?.toString();

      await _runMutation(
        'circulation.loan',
        operation: bp.EditorOperation.create,
        values: {
          'copy_id': copyId,
          'member_id': memberId,
          'issued_on': LibraryRules.formatIsoDate(issuedOn),
          'due_date': LibraryRules.formatIsoDate(dueDate),
          'renewal_count': 0,
          'status': 'issued',
          if (notes.trim().isNotEmpty) 'notes': notes.trim(),
        },
      );

      await _runMutation(
        'books.book_copy',
        operation: bp.EditorOperation.update,
        existingRow: copy,
        values: {'status': 'issued'},
      );

      for (final res in reservations) {
        if (res['book_id']?.toString() == bookId &&
            res['member_id']?.toString() == memberId &&
            res['status']?.toString() == 'ready_for_pickup') {
          await _runMutation(
            'circulation.reservation',
            operation: bp.EditorOperation.update,
            existingRow: res,
            values: {'status': 'fulfilled'},
          );
          break;
        }
      }
    });
  }

  Future<void> _handleReturnBook(Map<String, Object?> loan) async {
    final copiesById = _indexById('books.book_copy');
    final reservations = _of('circulation.reservation');
    final copyId = loan['copy_id']?.toString();
    final loans = _of('circulation.loan');
    final copy = copyId == null ? null : copiesById[copyId];
    final due = LibraryRules.parseDateOnly(loan['due_date']) ?? _today;
    final replacementPrice = copy == null
        ? LibraryRules.defaultReplacementPriceRs
        : LibraryRules.asInt(
            copy['replacement_price'],
            fallback: LibraryRules.defaultReplacementPriceRs,
          );
    final fineAmount = LibraryRules.calculateOverdueFine(
      dueDate: due,
      returnedOn: _today,
      replacementPriceRs: replacementPrice,
    );

    final msg = fineAmount > 0
        ? 'Book returned — Rs $fineAmount overdue fine assessed'
        : 'Book returned on time';

    await _guarded(msg, () async {
      await _runMutation(
        'circulation.loan',
        operation: bp.EditorOperation.update,
        existingRow: loan,
        values: {
          'returned_on': LibraryRules.formatIsoDate(_today),
          'status': 'returned',
        },
      );

      final loanId = loan['id']?.toString();
      final hasOtherActiveLoan = loans.any(
        (other) =>
            other['id']?.toString() != loanId &&
            other['copy_id']?.toString() == copyId &&
            (other['status']?.toString() == 'issued' ||
                other['status']?.toString() == 'overdue'),
      );

      var nextCopyStatus = 'available';
      if (copy != null && !hasOtherActiveLoan) {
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
          final pickupDeadline = _today.add(
            const Duration(days: LibraryRules.reservationPickupHoldDays),
          );
          await _runMutation(
            'circulation.reservation',
            operation: bp.EditorOperation.update,
            existingRow: nextQueued,
            values: {
              'status': 'ready_for_pickup',
              'pickup_deadline': LibraryRules.formatIsoDate(pickupDeadline),
            },
          );
        }
        await _runMutation(
          'books.book_copy',
          operation: bp.EditorOperation.update,
          existingRow: copy,
          values: {'status': nextCopyStatus},
        );
      }

      if (fineAmount > 0) {
        await _runMutation(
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
            'assessed_on': LibraryRules.formatIsoDate(_today),
          },
        );
      }
    });
  }

  Future<void> _handleRenewLoan(Map<String, Object?> loan) async {
    final membersById = _indexById('members.member');
    final copiesById = _indexById('books.book_copy');
    final member = membersById[loan['member_id']?.toString()];
    final copy = copiesById[loan['copy_id']?.toString()];
    if (member == null || copy == null) {
      _toast('Member or copy record missing', isError: true);
      return;
    }

    final policy = LibraryRules.policyFor(
      member['membership_type']?.toString(),
    );
    final currentDue = LibraryRules.parseDateOnly(loan['due_date']) ?? _today;
    final base = currentDue.isAfter(_today) ? currentDue : _today;
    final newDue = base.add(Duration(days: policy.loanDays));

    final check = LibraryRules.checkRenewEligibility(
      loan: loan,
      member: member,
      copy: copy,
      allFines: _of('circulation.fine'),
      allReservations: _of('circulation.reservation'),
      asOfDate: _today,
      newDueDate: newDue,
    );
    if (!check.allowed) {
      setState(() => _errorBanner = check.reason);
      _toast(check.reason!, isError: true);
      return;
    }

    final renewals = LibraryRules.asInt(loan['renewal_count']) + 1;

    await _guarded(
      'Loan renewed until ${_formatDdMmYyyy(newDue)}',
      () => _runMutation(
        'circulation.loan',
        operation: bp.EditorOperation.update,
        existingRow: loan,
        values: {
          'due_date': LibraryRules.formatIsoDate(newDue),
          'renewal_count': renewals,
          'status': 'issued',
        },
      ),
    );
  }

  Future<void> _handleMarkLost(Map<String, Object?> loan) async {
    final copiesById = _indexById('books.book_copy');
    final copy = copiesById[loan['copy_id']?.toString()];
    final replacementPrice = copy == null
        ? LibraryRules.defaultReplacementPriceRs
        : LibraryRules.asInt(
            copy['replacement_price'],
            fallback: LibraryRules.defaultReplacementPriceRs,
          );

    await _guarded('Copy marked lost — Rs $replacementPrice fine created', () async {
      await _runMutation(
        'circulation.loan',
        operation: bp.EditorOperation.update,
        existingRow: loan,
        values: {
          'returned_on': LibraryRules.formatIsoDate(_today),
          'status': 'lost',
        },
      );
      if (copy != null) {
        await _runMutation(
          'books.book_copy',
          operation: bp.EditorOperation.update,
          existingRow: copy,
          values: {'condition': 'lost', 'status': 'retired'},
        );
      }
      if (replacementPrice > 0) {
        await _runMutation(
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
            'assessed_on': LibraryRules.formatIsoDate(_today),
            'settlement_note': 'Lost book replacement charge',
          },
        );
      }
    });
  }

  Future<void> _handleSettleFine({
    required Map<String, Object?> fine,
    required int addPaid,
    required int addWaived,
    required String note,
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
      setState(() => _errorBanner = evaluated.check.reason);
      _toast(evaluated.check.reason!, isError: true);
      return;
    }

    await _guarded('Fine updated (${evaluated.nextStatus})', () async {
      await _runMutation(
        'circulation.fine',
        operation: bp.EditorOperation.update,
        existingRow: fine,
        values: {
          'paid_amount': newPaid,
          'waived_amount': newWaived,
          'payment_mode': ?paymentMode,
          'status': evaluated.nextStatus,
          if (evaluated.nextStatus == 'paid' ||
              evaluated.nextStatus == 'waived')
            'settled_on': LibraryRules.formatIsoDate(_today),
          if (note.trim().isNotEmpty) 'settlement_note': note.trim(),
          if (paymentMode == 'online' &&
              effectiveScreenshot != null &&
              effectiveScreenshot.isNotEmpty)
            'transaction_screenshot': effectiveScreenshot,
        },
      );
    });
  }
}

class _WizardHeader extends StatelessWidget {
  const _WizardHeader({
    required this.step,
    required this.stepIndex,
    required this.totalSteps,
    required this.busy,
    this.onJumpToCirculation,
  });

  final _WorkflowStep step;
  final int stepIndex;
  final int totalSteps;
  final bool busy;
  final VoidCallback? onJumpToCirculation;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Library  ›  Library Workflow  ›  ${step.title}',
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: Wrap(
                spacing: 10,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'Library Workflow',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Step ${stepIndex + 1} of $totalSteps',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onPrimaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (busy)
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                ],
              ),
            ),
            if (onJumpToCirculation != null)
              OutlinedButton.icon(
                onPressed: onJumpToCirculation,
                icon: const Icon(Icons.swap_horiz, size: 18),
                label: const Text('Go to Issue / Return'),
              ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          '${step.title} — ${step.subtitle}. Standalone masters also remain available in the sidebar.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _HorizontalStepperBar extends StatelessWidget {
  const _HorizontalStepperBar({
    required this.currentStep,
    required this.completedSteps,
    required this.onStepTap,
  });

  final int currentStep;
  final Set<int> completedSteps;
  final ValueChanged<int> onStepTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (var i = 0; i < _WorkflowStep.values.length; i++) ...[
              _StepperItem(
                index: i,
                step: _WorkflowStep.values[i],
                active: i == currentStep,
                completed: completedSteps.contains(i),
                onTap: () => onStepTap(i),
              ),
              if (i < _WorkflowStep.values.length - 1)
                Container(
                  width: 24,
                  height: 1.5,
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  color: i < currentStep
                      ? scheme.primary
                      : scheme.outlineVariant,
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StepperItem extends StatelessWidget {
  const _StepperItem({
    required this.index,
    required this.step,
    required this.active,
    required this.completed,
    required this.onTap,
  });

  final int index;
  final _WorkflowStep step;
  final bool active;
  final bool completed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final circleColor = active
        ? scheme.primary
        : completed
        ? Colors.green.shade600
        : scheme.surfaceContainerHighest;
    final textColor = active
        ? scheme.onPrimary
        : completed
        ? Colors.white
        : scheme.onSurfaceVariant;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: active ? scheme.primaryContainer.withValues(alpha: 0.45) : null,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: circleColor,
                shape: BoxShape.circle,
              ),
              child: completed && !active
                  ? const Icon(Icons.check, size: 14, color: Colors.white)
                  : Text(
                      '${index + 1}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: textColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  active ? 'Current' : 'Step ${index + 1}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: active ? scheme.primary : scheme.onSurfaceVariant,
                    fontSize: 10,
                  ),
                ),
                Text(
                  step.title,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                    color: active ? scheme.primary : scheme.onSurface,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryAndReadinessRail extends StatelessWidget {
  const _SummaryAndReadinessRail({
    required this.stepIndex,
    required this.currentStepTitle,
    required this.sectionsCount,
    required this.racksCount,
    required this.categoriesCount,
    required this.booksCount,
    required this.copiesCount,
    required this.availableCopies,
    required this.membersCount,
    required this.activeLoans,
    required this.overdueLoans,
    required this.openHolds,
    required this.unpaidFinesRs,
    required this.checklist,
    required this.onSelectStep,
  });

  final int stepIndex;
  final String currentStepTitle;
  final int sectionsCount;
  final int racksCount;
  final int categoriesCount;
  final int booksCount;
  final int copiesCount;
  final int availableCopies;
  final int membersCount;
  final int activeLoans;
  final int overdueLoans;
  final int openHolds;
  final int unpaidFinesRs;
  final List<({int step, String label, bool done})> checklist;
  final ValueChanged<int> onSelectStep;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final doneCount = checklist.where((c) => c.done).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionBox(
          title: 'WORKFLOW SUMMARY',
          child: Column(
            children: [
              _SummaryRow('Active Stage', 'Step ${stepIndex + 1} ($currentStepTitle)'),
              _SummaryRow('Sections / Racks', '$sectionsCount / $racksCount'),
              _SummaryRow('Categories', '$categoriesCount'),
              _SummaryRow('Books / Copies', '$booksCount / $copiesCount'),
              _SummaryRow('Available Copies', '$availableCopies'),
              _SummaryRow('Members', '$membersCount'),
              _SummaryRow('Active Loans', '$activeLoans'),
              _SummaryRow(
                'Overdue Loans',
                '$overdueLoans',
                highlight: overdueLoans > 0,
              ),
              _SummaryRow('Open Holds', '$openHolds'),
              _SummaryRow(
                'Unpaid Fines',
                'Rs $unpaidFinesRs',
                highlight: unpaidFinesRs > 0,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _SectionBox(
          title: 'WORKFLOW READINESS',
          trailing: Text(
            '$doneCount of ${checklist.length}',
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: doneCount / checklist.length,
                  minHeight: 6,
                ),
              ),
              const SizedBox(height: 12),
              for (final item in checklist)
                InkWell(
                  onTap: () => onSelectStep(item.step),
                  borderRadius: BorderRadius.circular(6),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      children: [
                        Icon(
                          item.done
                              ? Icons.check_circle
                              : Icons.radio_button_unchecked,
                          size: 16,
                          color: item.done
                              ? Colors.green.shade600
                              : scheme.outline,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            item.label,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: item.done
                                  ? scheme.onSurface
                                  : scheme.onSurfaceVariant,
                              fontWeight: item.step == stepIndex
                                  ? FontWeight.w600
                                  : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow(this.label, this.value, {this.highlight = false});

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          Text(
            value,
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: highlight ? scheme.error : scheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

class _WizardFooterBar extends StatelessWidget {
  const _WizardFooterBar({
    required this.stepIndex,
    required this.totalSteps,
    required this.nextLabel,
    required this.onBack,
    required this.onNext,
  });

  final int stepIndex;
  final int totalSteps;
  final String nextLabel;
  final VoidCallback? onBack;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Row(
        children: [
          OutlinedButton.icon(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back, size: 16),
            label: const Text('Back'),
          ),
          const Spacer(),
          Text(
            'Step ${stepIndex + 1} of $totalSteps',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 12),
          FilledButton(
            onPressed: onNext,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(nextLabel),
                const SizedBox(width: 6),
                const Icon(Icons.arrow_forward, size: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionBox extends StatelessWidget {
  const _SectionBox({
    required this.title,
    this.subtitle,
    this.trailing,
    required this.child,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Step 1: Locations (Sections & Racks)
// ---------------------------------------------------------------------------

class _LocationsStep extends StatefulWidget {
  const _LocationsStep({
    required this.busy,
    required this.sections,
    required this.racks,
    required this.copies,
    required this.onCreateSection,
    required this.onCreateRack,
    required this.onEditSection,
    required this.onDeleteSection,
    required this.onEditRack,
    required this.onDeleteRack,
  });

  final bool busy;
  final List<Map<String, Object?>> sections;
  final List<Map<String, Object?>> racks;
  final List<Map<String, Object?>> copies;
  final Future<void> Function(Map<String, Object?>) onCreateSection;
  final Future<void> Function(Map<String, Object?>) onCreateRack;
  final Future<void> Function(Map<String, Object?>) onEditSection;
  final Future<void> Function(Map<String, Object?>) onDeleteSection;
  final Future<void> Function(Map<String, Object?>) onEditRack;
  final Future<void> Function(Map<String, Object?>) onDeleteRack;

  @override
  State<_LocationsStep> createState() => _LocationsStepState();
}

class _LocationsStepState extends State<_LocationsStep> {
  final _sectionName = TextEditingController();
  final _floorNo = TextEditingController(text: '1');
  final _rackName = TextEditingController();
  final _capacity = TextEditingController(text: '40');
  String? _sectionId;

  @override
  void dispose() {
    _sectionName.dispose();
    _floorNo.dispose();
    _rackName.dispose();
    _capacity.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sectionsById = {
      for (final s in widget.sections)
        if (s['id'] != null) s['id'].toString(): s,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionBox(
          title: 'Create Section',
          subtitle: 'Define library wings or rooms and their floor number.',
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 280,
                child: cdx.CdxTextField(
                  controller: _sectionName,
                  placeholder: 'Section name (e.g. Science Wing)',
                  onChanged: (_) => setState(() {}),
                ),
              ),
              SizedBox(
                width: 180,
                child: cdx.CdxTextField(
                  controller: _floorNo,
                  placeholder: 'Floor No (-2 to 20)',
                ),
              ),
              FilledButton(
                onPressed: widget.busy || _sectionName.text.trim().length < 2
                    ? null
                    : () async {
                        final floor = int.tryParse(_floorNo.text.trim()) ?? 0;
                        await widget.onCreateSection({
                          'section_name': _sectionName.text.trim(),
                          'floor_no': floor,
                        });
                        if (mounted) {
                          _sectionName.clear();
                          setState(() {});
                        }
                      },
                child: const Text('Save Section'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _SectionBox(
          title: 'Create Rack',
          subtitle: 'Add shelves inside a section and set their maximum book capacity.',
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 260,
                child: DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: sectionsById.containsKey(_sectionId)
                      ? _sectionId
                      : null,
                  decoration: const InputDecoration(
                    labelText: 'Section',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    for (final s in widget.sections)
                      DropdownMenuItem(
                        value: s['id'].toString(),
                        child: Text(
                          '${s['section_name'] ?? ''} (Floor ${s['floor_no'] ?? 0})',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (v) => setState(() => _sectionId = v),
                ),
              ),
              SizedBox(
                width: 220,
                child: cdx.CdxTextField(
                  controller: _rackName,
                  placeholder: 'Rack name (e.g. Rack CS-A1)',
                  onChanged: (_) => setState(() {}),
                ),
              ),
              SizedBox(
                width: 150,
                child: cdx.CdxTextField(
                  controller: _capacity,
                  placeholder: 'Capacity (1..500)',
                ),
              ),
              FilledButton(
                onPressed:
                    widget.busy ||
                        _sectionId == null ||
                        _rackName.text.trim().isEmpty
                    ? null
                    : () async {
                        final cap = int.tryParse(_capacity.text.trim()) ?? 20;
                        await widget.onCreateRack({
                          'rack_name': _rackName.text.trim(),
                          'section_id': _sectionId,
                          'capacity': cap,
                        });
                        if (mounted) {
                          _rackName.clear();
                          setState(() {});
                        }
                      },
                child: const Text('Save Rack'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _SectionBox(
          title: 'Rack Occupancy (${widget.racks.length})',
          subtitle: 'Live copy utilization across every rack.',
          child: widget.racks.isEmpty
              ? const Text('No racks configured yet.')
              : Column(
                  children: [
                    for (final rack in widget.racks)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Builder(
                          builder: (context) {
                            final cap = LibraryRules.asInt(
                              rack['capacity'],
                              fallback: 1,
                            );
                            final used = LibraryRules.occupiedCopiesOnRack(
                              rack['id'].toString(),
                              widget.copies,
                            );
                            final ratio = cap > 0
                                ? (used / cap).clamp(0.0, 1.0)
                                : 0.0;
                            final sec =
                                sectionsById[rack['section_id']?.toString()];
                            final over = used > cap;
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${rack['rack_code'] ?? ''} • ${rack['rack_name'] ?? ''} (${sec?['section_name'] ?? 'Section'})',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                    ),
                                    Text(
                                      '$used / $cap copies',
                                      style: TextStyle(
                                        color: over
                                            ? Theme.of(context)
                                                  .colorScheme
                                                  .error
                                            : null,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    IconButton(
                                      tooltip: 'Edit Rack',
                                      onPressed: widget.busy
                                          ? null
                                          : () => widget.onEditRack(rack),
                                      icon: const Icon(
                                        Icons.edit_outlined,
                                        size: 18,
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: 'Delete Rack',
                                      onPressed: widget.busy
                                          ? null
                                          : () => widget.onDeleteRack(rack),
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        size: 18,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                LinearProgressIndicator(
                                  value: ratio,
                                  color: over
                                      ? Theme.of(context).colorScheme.error
                                      : null,
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                  ],
                ),
        ),
        if (widget.sections.isNotEmpty) ...[
          const SizedBox(height: 14),
          _SectionBox(
            title: 'Sections (${widget.sections.length})',
            child: Column(
              children: [
                for (final sec in widget.sections)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      '${sec['section_code'] ?? ''} • ${sec['section_name'] ?? ''}',
                    ),
                    subtitle: Text('Floor ${sec['floor_no'] ?? 0}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Edit Section',
                          onPressed: widget.busy
                              ? null
                              : () => widget.onEditSection(sec),
                          icon: const Icon(Icons.edit_outlined, size: 18),
                        ),
                        IconButton(
                          tooltip: 'Delete Section',
                          onPressed: widget.busy
                              ? null
                              : () => widget.onDeleteSection(sec),
                          icon: const Icon(Icons.delete_outline, size: 18),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Step 2: Categories
// ---------------------------------------------------------------------------

class _CategoriesStep extends StatefulWidget {
  const _CategoriesStep({
    required this.busy,
    required this.categories,
    required this.onCreateCategory,
    required this.onToggleCategory,
    required this.onEditCategory,
    required this.onDeleteCategory,
  });

  final bool busy;
  final List<Map<String, Object?>> categories;
  final Future<void> Function(Map<String, Object?>) onCreateCategory;
  final Future<void> Function(Map<String, Object?>) onToggleCategory;
  final Future<void> Function(Map<String, Object?>) onEditCategory;
  final Future<void> Function(Map<String, Object?>) onDeleteCategory;

  @override
  State<_CategoriesStep> createState() => _CategoriesStepState();
}

class _CategoriesStepState extends State<_CategoriesStep> {
  final _name = TextEditingController();
  final _desc = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _desc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final duplicate = widget.categories.any(
      (c) =>
          c['category_name']?.toString().trim().toLowerCase() ==
          _name.text.trim().toLowerCase(),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionBox(
          title: 'Category Details',
          subtitle: 'Group books into subjects or genres.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              cdx.CdxTextField(
                controller: _name,
                placeholder: 'Category name (e.g. Software Engineering)',
                onChanged: (_) => setState(() {}),
              ),
              if (_name.text.trim().length >= 2) ...[
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(
                      duplicate ? Icons.error_outline : Icons.check_circle,
                      size: 16,
                      color: duplicate
                          ? Theme.of(context).colorScheme.error
                          : Colors.green.shade600,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      duplicate
                          ? 'This category name already exists.'
                          : 'This category name is available.',
                      style: TextStyle(
                        fontSize: 12,
                        color: duplicate
                            ? Theme.of(context).colorScheme.error
                            : Colors.green.shade700,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 10),
              cdx.CdxTextField(
                controller: _desc,
                placeholder: 'Description (optional)',
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed:
                    widget.busy || _name.text.trim().length < 2 || duplicate
                    ? null
                    : () async {
                        await widget.onCreateCategory({
                          'category_name': _name.text.trim(),
                          'description': _desc.text.trim(),
                          'is_active': true,
                        });
                        if (mounted) {
                          _name.clear();
                          _desc.clear();
                          setState(() {});
                        }
                      },
                child: const Text('Save Category'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _SectionBox(
          title: 'Configured Categories (${widget.categories.length})',
          child: widget.categories.isEmpty
              ? const Text('No categories yet.')
              : Column(
                  children: [
                    for (final c in widget.categories)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          '${c['category_code'] ?? ''} • ${c['category_name'] ?? ''}',
                        ),
                        subtitle: Text(
                          (c['description']?.toString().isNotEmpty ?? false)
                              ? c['description'].toString()
                              : 'No description',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            OutlinedButton(
                              onPressed: widget.busy
                                  ? null
                                  : () => widget.onToggleCategory(c),
                              child: Text(
                                c['is_active'] == true ? 'Active' : 'Inactive',
                              ),
                            ),
                            IconButton(
                              tooltip: 'Edit Category',
                              onPressed: widget.busy
                                  ? null
                                  : () => widget.onEditCategory(c),
                              icon: const Icon(Icons.edit_outlined, size: 18),
                            ),
                            IconButton(
                              tooltip: 'Delete Category',
                              onPressed: widget.busy
                                  ? null
                                  : () => widget.onDeleteCategory(c),
                              icon: const Icon(Icons.delete_outline, size: 18),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Step 3: Books & Physical Copies
// ---------------------------------------------------------------------------

class _CatalogStep extends StatefulWidget {
  const _CatalogStep({
    required this.today,
    required this.busy,
    required this.categories,
    required this.books,
    required this.copies,
    required this.racks,
    required this.formatDate,
    required this.onCreateBook,
    required this.onCreateCopy,
    required this.onEditBook,
    required this.onDeleteBook,
    required this.onEditCopy,
    required this.onDeleteCopy,
  });

  final DateTime today;
  final bool busy;
  final List<Map<String, Object?>> categories;
  final List<Map<String, Object?>> books;
  final List<Map<String, Object?>> copies;
  final List<Map<String, Object?>> racks;
  final String Function(Object?) formatDate;
  final Future<void> Function(Map<String, Object?>) onCreateBook;
  final Future<void> Function(Map<String, Object?>) onCreateCopy;
  final Future<void> Function(Map<String, Object?>) onEditBook;
  final Future<void> Function(Map<String, Object?>) onDeleteBook;
  final Future<void> Function(Map<String, Object?>) onEditCopy;
  final Future<void> Function(Map<String, Object?>) onDeleteCopy;

  @override
  State<_CatalogStep> createState() => _CatalogStepState();
}

class _CatalogStepState extends State<_CatalogStep> {
  final _bookTitle = TextEditingController();
  final _bookAuthor = TextEditingController();
  final _bookIsbn = TextEditingController();
  final _bookPublisher = TextEditingController();
  final _bookYear = TextEditingController();
  String? _bookCategoryId;

  String? _copyBookId;
  String? _copyRackId;
  final _copyBarcode = TextEditingController();
  final _copyPrice = TextEditingController(text: '500');

  @override
  void dispose() {
    _bookTitle.dispose();
    _bookAuthor.dispose();
    _bookIsbn.dispose();
    _bookPublisher.dispose();
    _bookYear.dispose();
    _copyBarcode.dispose();
    _copyPrice.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final catsById = {
      for (final c in widget.categories)
        if (c['id'] != null) c['id'].toString(): c,
    };
    final booksById = {
      for (final b in widget.books)
        if (b['id'] != null) b['id'].toString(): b,
    };
    final racksById = {
      for (final r in widget.racks)
        if (r['id'] != null) r['id'].toString(): r,
    };
    final selectedRack = _copyRackId == null ? null : racksById[_copyRackId];
    final rackCheck = selectedRack == null
        ? null
        : LibraryRules.checkRackCapacity(
            rack: selectedRack,
            allCopies: widget.copies,
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionBox(
          title: 'Add Book Title',
          subtitle: 'Create bibliographic titles classified under a Category.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  SizedBox(
                    width: 260,
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: catsById.containsKey(_bookCategoryId)
                          ? _bookCategoryId
                          : null,
                      decoration: const InputDecoration(
                        labelText: 'Category',
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        for (final c in widget.categories)
                          DropdownMenuItem(
                            value: c['id'].toString(),
                            child: Text(
                              '${c['category_name'] ?? ''}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (v) => setState(() => _bookCategoryId = v),
                    ),
                  ),
                  SizedBox(
                    width: 260,
                    child: cdx.CdxTextField(
                      controller: _bookTitle,
                      placeholder: 'Book name (e.g. Clean Code)',
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  SizedBox(
                    width: 260,
                    child: cdx.CdxTextField(
                      controller: _bookAuthor,
                      placeholder: 'Author (letters only)',
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          LibraryActions.lettersOnlyPattern,
                        ),
                      ],
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  SizedBox(
                    width: 200,
                    child: cdx.CdxTextField(
                      controller: _bookIsbn,
                      placeholder: 'ISBN (10 or 13 digits)',
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  SizedBox(
                    width: 200,
                    child: cdx.CdxTextField(
                      controller: _bookPublisher,
                      placeholder: 'Publisher (optional)',
                    ),
                  ),
                  SizedBox(
                    width: 120,
                    child: cdx.CdxTextField(
                      controller: _bookYear,
                      placeholder: 'Year',
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          LibraryActions.digitsOnlyPattern,
                        ),
                      ],
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ],
              ),
              Builder(
                builder: (context) {
                  final isbn = _bookIsbn.text.trim();
                  final badIsbn =
                      isbn.isNotEmpty &&
                      !LibraryActions.validIsbnPattern.hasMatch(isbn);
                  final duplicateIsbn =
                      isbn.isNotEmpty &&
                      widget.books.any(
                        (b) =>
                            (b['isbn']?.toString().trim().toLowerCase() ?? '') ==
                            isbn.toLowerCase(),
                      );
                  final yearRaw = _bookYear.text.trim();
                  final y = int.tryParse(yearRaw);
                  final badYear =
                      yearRaw.isNotEmpty && (y == null || y < 1450 || y > 2030);
                  final badAuthor =
                      _bookAuthor.text.trim().isNotEmpty &&
                      !LibraryActions.validNamePattern.hasMatch(
                        _bookAuthor.text.trim(),
                      );
                  final errMsg = badAuthor
                      ? 'Author must be at least 2 letters.'
                      : badIsbn
                      ? 'ISBN must be a valid 10 or 13 digit number.'
                      : duplicateIsbn
                      ? 'ISBN "$isbn" already belongs to another book.'
                      : badYear
                      ? 'Publication year must be between 1450 and 2030.'
                      : null;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (errMsg != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          errMsg,
                          style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed:
                            widget.busy ||
                                _bookCategoryId == null ||
                                _bookTitle.text.trim().isEmpty ||
                                !LibraryActions.validNamePattern.hasMatch(
                                  _bookAuthor.text.trim(),
                                ) ||
                                badIsbn ||
                                duplicateIsbn ||
                                badYear
                            ? null
                            : () async {
                                await widget.onCreateBook({
                                  'book_name': _bookTitle.text.trim(),
                                  'category_id': _bookCategoryId,
                                  'author': _bookAuthor.text.trim(),
                                  if (isbn.isNotEmpty) 'isbn': isbn,
                                  if (_bookPublisher.text.trim().isNotEmpty)
                                    'publisher': _bookPublisher.text.trim(),
                                  'publication_year': ?y,
                                });
                                if (mounted) {
                                  _bookTitle.clear();
                                  _bookAuthor.clear();
                                  _bookIsbn.clear();
                                  _bookPublisher.clear();
                                  _bookYear.clear();
                                  setState(() {});
                                }
                              },
                        child: const Text('Save Book Title'),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _SectionBox(
          title: 'Add Physical Book Copy',
          subtitle:
              'Assign physical copies to a Rack (enforces rack capacity in real time).',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  SizedBox(
                    width: 260,
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: booksById.containsKey(_copyBookId)
                          ? _copyBookId
                          : null,
                      decoration: const InputDecoration(
                        labelText: 'Book Title',
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        for (final b in widget.books)
                          DropdownMenuItem(
                            value: b['id'].toString(),
                            child: Text(
                              '${b['book_name'] ?? ''}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (v) => setState(() => _copyBookId = v),
                    ),
                  ),
                  SizedBox(
                    width: 280,
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: racksById.containsKey(_copyRackId)
                          ? _copyRackId
                          : null,
                      decoration: const InputDecoration(
                        labelText: 'Rack',
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        for (final r in widget.racks)
                          DropdownMenuItem(
                            value: r['id'].toString(),
                            child: Text(
                              '${r['rack_name'] ?? ''} (${LibraryRules.occupiedCopiesOnRack(r['id'].toString(), widget.copies)}/${r['capacity'] ?? 0})',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (v) => setState(() => _copyRackId = v),
                    ),
                  ),
                  SizedBox(
                    width: 180,
                    child: cdx.CdxTextField(
                      controller: _copyBarcode,
                      placeholder: 'Barcode (e.g. LIB-1001)',
                    ),
                  ),
                  SizedBox(
                    width: 140,
                    child: cdx.CdxTextField(
                      controller: _copyPrice,
                      placeholder: 'Price Rs',
                    ),
                  ),
                ],
              ),
              if (rackCheck != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      rackCheck.allowed
                          ? Icons.check_circle
                          : Icons.error_outline,
                      size: 16,
                      color: rackCheck.allowed
                          ? Colors.green.shade600
                          : Theme.of(context).colorScheme.error,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      rackCheck.allowed
                          ? 'Rack has available shelf capacity.'
                          : rackCheck.reason!,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: rackCheck.allowed
                            ? Colors.green.shade700
                            : Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              FilledButton(
                onPressed:
                    widget.busy ||
                        _copyBookId == null ||
                        _copyRackId == null ||
                        (rackCheck != null && !rackCheck.allowed)
                    ? null
                    : () async {
                        final price =
                            int.tryParse(_copyPrice.text.trim()) ?? 500;
                        await widget.onCreateCopy({
                          'book_id': _copyBookId,
                          'rack_id': _copyRackId,
                          if (_copyBarcode.text.trim().isNotEmpty)
                            'barcode': _copyBarcode.text.trim(),
                          'condition': 'good',
                          'status': 'available',
                          'acquired_on': LibraryRules.formatIsoDate(
                            widget.today,
                          ),
                          'replacement_price': price,
                        });
                        if (mounted) {
                          _copyBarcode.clear();
                          setState(() {});
                        }
                      },
                child: const Text('Add Copy to Rack'),
              ),
            ],
          ),
        ),
        if (widget.books.isNotEmpty) ...[
          const SizedBox(height: 14),
          _SectionBox(
            title: 'Book Titles (${widget.books.length})',
            child: Column(
              children: [
                for (final b in widget.books)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      '${b['book_code'] ?? ''} • ${b['book_name'] ?? ''}',
                    ),
                    subtitle: Text(
                      'Author: ${b['author'] ?? '-'}  •  Category: ${catsById[b['category_id']?.toString()]?['category_name'] ?? '-'}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Edit Book',
                          onPressed: widget.busy
                              ? null
                              : () => widget.onEditBook(b),
                          icon: const Icon(Icons.edit_outlined, size: 18),
                        ),
                        IconButton(
                          tooltip: 'Delete Book',
                          onPressed: widget.busy
                              ? null
                              : () => widget.onDeleteBook(b),
                          icon: const Icon(Icons.delete_outline, size: 18),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 14),
        _SectionBox(
          title: 'Physical Copy Inventory (${widget.copies.length})',
          child: widget.copies.isEmpty
              ? const Text('No physical copies yet.')
              : Column(
                  children: [
                    for (final copy in widget.copies)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          '${copy['copy_code'] ?? ''} • ${booksById[copy['book_id']?.toString()]?['book_name'] ?? 'Book'}',
                        ),
                        subtitle: Text(
                          'Barcode: ${copy['barcode'] ?? '-'}  •  Rack: ${racksById[copy['rack_id']?.toString()]?['rack_name'] ?? '-'}  •  Condition: ${copy['condition'] ?? '-'}  •  Price: Rs ${copy['replacement_price'] ?? 500}  •  Acquired: ${widget.formatDate(copy['acquired_on'])}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Chip(
                              label: Text(
                                (copy['status']?.toString() ?? '').toUpperCase(),
                              ),
                            ),
                            const SizedBox(width: 4),
                            IconButton(
                              tooltip: 'Edit Copy',
                              onPressed: widget.busy
                                  ? null
                                  : () => widget.onEditCopy(copy),
                              icon: const Icon(Icons.edit_outlined, size: 18),
                            ),
                            IconButton(
                              tooltip: 'Delete Copy',
                              onPressed: widget.busy
                                  ? null
                                  : () => widget.onDeleteCopy(copy),
                              icon: const Icon(Icons.delete_outline, size: 18),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Step 4: Members (Register, Renew +1 Yr, Activate / Deactivate)
// ---------------------------------------------------------------------------

class _MembersStep extends StatefulWidget {
  const _MembersStep({
    required this.today,
    required this.busy,
    required this.members,
    required this.loans,
    required this.fines,
    required this.formatDate,
    required this.onCreateMember,
    required this.onRenewMembership,
    required this.onToggleActive,
    required this.onEditMember,
    required this.onDeleteMember,
  });

  final DateTime today;
  final bool busy;
  final List<Map<String, Object?>> members;
  final List<Map<String, Object?>> loans;
  final List<Map<String, Object?>> fines;
  final String Function(Object?) formatDate;
  final Future<void> Function(Map<String, Object?>) onCreateMember;
  final Future<void> Function(Map<String, Object?>) onRenewMembership;
  final Future<void> Function(Map<String, Object?>) onToggleActive;
  final Future<void> Function(Map<String, Object?>) onEditMember;
  final Future<void> Function(Map<String, Object?>) onDeleteMember;

  @override
  State<_MembersStep> createState() => _MembersStepState();
}

class _MembersStepState extends State<_MembersStep> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _search = TextEditingController();
  String _type = 'student';
  DateTime? _joinedOn;
  DateTime? _validTill;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = _search.text.trim().toLowerCase();
    final filtered = widget.members.where((m) {
      if (q.isEmpty) return true;
      return '${m['member_code']} ${m['member_name']} ${m['email']} ${m['phone']}'
          .toLowerCase()
          .contains(q);
    }).toList();

    final validPhone = LibraryActions.validPhonePattern.hasMatch(
      _phone.text.trim(),
    );
    final validName = LibraryActions.validNamePattern.hasMatch(
      _name.text.trim(),
    );
    final validEmail =
        _email.text.trim().contains('@') && _email.text.trim().contains('.');
    final waitingForJoin = _joinedOn == null;
    final joinedFuture =
        _joinedOn != null && _joinedOn!.isAfter(widget.today);
    final beforeJoin =
        _joinedOn != null && _validTill != null && _validTill!.isBefore(_joinedOn!);
    final dateCheck = LibraryRules.checkMemberDates(
      joinedOn: _joinedOn,
      validateTill: _validTill,
      today: widget.today,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionBox(
          title: 'Register Member',
          subtitle:
              'Matches individual Member validation: letters-only name, 10-digit phone, Joined On <= today, Validate Till >= Joined On.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 10,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(
                    width: 240,
                    child: cdx.CdxTextField(
                      controller: _name,
                      placeholder: 'Full name (letters only)',
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          LibraryActions.lettersOnlyPattern,
                        ),
                      ],
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  SizedBox(
                    width: 240,
                    child: cdx.CdxTextField(
                      controller: _email,
                      placeholder: 'Email address',
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  SizedBox(
                    width: 180,
                    child: cdx.CdxTextField(
                      controller: _phone,
                      maxLength: 10,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          LibraryActions.digitsOnlyPattern,
                        ),
                      ],
                      placeholder: '10-digit phone',
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  SizedBox(
                    width: 230,
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: _type,
                      decoration: const InputDecoration(
                        labelText: 'Membership Tier',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'student',
                          child: Text(
                            'Student (5 books / 14d)',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'staff',
                          child: Text(
                            'Staff (10 books / 30d)',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'public',
                          child: Text(
                            'Public (2 books / 7d)',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _type = v);
                      },
                    ),
                  ),
                  SizedBox(
                    width: 210,
                    child: cdx.DateTimePicker(
                      mode: cdx.DateTimePickerMode.date,
                      datePattern: 'DD-MM-YYYY',
                      label: 'Joined On',
                      value: _joinedOn,
                      firstDate: DateTime(1900),
                      lastDate: widget.today,
                      errorText: joinedFuture
                          ? 'Cannot be in the future'
                          : null,
                      onChanged: (picked) {
                        setState(() {
                          _joinedOn = picked == null
                              ? null
                              : LibraryRules.dateOnly(picked);
                        });
                      },
                    ),
                  ),
                  SizedBox(
                    width: 220,
                    child: cdx.DateTimePicker(
                      mode: cdx.DateTimePickerMode.date,
                      datePattern: 'DD-MM-YYYY',
                      label: 'Validate Till',
                      enabled: !waitingForJoin,
                      value: (waitingForJoin || beforeJoin) ? null : _validTill,
                      firstDate: _joinedOn ?? DateTime(1900),
                      lastDate: DateTime(2200),
                      helperText: waitingForJoin
                          ? 'Select Joined On first'
                          : null,
                      errorText: beforeJoin
                          ? 'Must be on or after Joined On'
                          : null,
                      onChanged: (picked) {
                        setState(() {
                          _validTill = picked == null
                              ? null
                              : LibraryRules.dateOnly(picked);
                        });
                      },
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      setState(() {
                        _joinedOn = widget.today;
                        _validTill = DateTime.utc(
                          widget.today.year + 1,
                          widget.today.month,
                          widget.today.day,
                        );
                      });
                    },
                    icon: const Icon(Icons.auto_fix_high, size: 16),
                    label: const Text('Today -> +1 Yr'),
                  ),
                ],
              ),
              if (!dateCheck.allowed && _joinedOn != null) ...[
                const SizedBox(height: 8),
                Text(
                  dateCheck.reason!,
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              FilledButton(
                onPressed:
                    widget.busy ||
                        !validName ||
                        !validPhone ||
                        !validEmail ||
                        !dateCheck.allowed
                    ? null
                    : () async {
                        await widget.onCreateMember({
                          'member_name': _name.text.trim(),
                          'email': _email.text.trim().toLowerCase(),
                          'phone': _phone.text.trim(),
                          'membership_type': _type,
                          'joined_on': LibraryRules.formatIsoDate(_joinedOn!),
                          'validate_till': LibraryRules.formatIsoDate(
                            _validTill!,
                          ),
                          'is_active': true,
                        });
                        if (mounted) {
                          _name.clear();
                          _email.clear();
                          _phone.clear();
                          setState(() {
                            _joinedOn = null;
                            _validTill = null;
                          });
                        }
                      },
                child: const Text('Save Member'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _SectionBox(
          title: 'Member Directory & Renewals (${widget.members.length})',
          subtitle:
              'Renew expired memberships or toggle account status in one click.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              cdx.CdxTextField(
                controller: _search,
                placeholder: 'Search members by code, name, email, or phone...',
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
              for (final m in filtered)
                Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: Theme.of(context).colorScheme.outlineVariant,
                    ),
                  ),
                  child: Builder(
                    builder: (context) {
                      final id = m['id']?.toString() ?? '';
                      final policy = LibraryRules.policyFor(
                        m['membership_type']?.toString(),
                      );
                      final openLoans = LibraryRules.activeLoansCountForMember(
                        id,
                        widget.loans,
                      );
                      final unpaid = LibraryRules.unpaidFinesForMember(
                        id,
                        widget.fines,
                      );
                      final active = m['is_active'] == true;
                      final validTill = LibraryRules.parseDateOnly(
                        m['validate_till'],
                      );
                      final expired =
                          validTill == null || validTill.isBefore(widget.today);
                      return Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: 8,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      '${m['member_code'] ?? ''} • ${m['member_name'] ?? ''} (${policy.label})',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.titleSmall,
                                    ),
                                    if (expired)
                                      Text(
                                        'EXPIRED',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.error,
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${m['email'] ?? ''}  •  ${m['phone'] ?? ''}  •  Joined: ${widget.formatDate(m['joined_on'])}  •  Valid till: ${widget.formatDate(m['validate_till'])}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Loans: $openLoans/${policy.maxActiveLoans}  •  Unpaid fines: Rs $unpaid  •  Account: ${active ? 'Active' : 'Inactive'}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          FilledButton.tonal(
                            onPressed: widget.busy
                                ? null
                                : () => widget.onRenewMembership(m),
                            child: const Text('Renew +1 Yr'),
                          ),
                          const SizedBox(width: 6),
                          TextButton(
                            onPressed: widget.busy
                                ? null
                                : () => widget.onToggleActive(m),
                            child: Text(active ? 'Deactivate' : 'Activate'),
                          ),
                          IconButton(
                            tooltip: 'Edit Member',
                            onPressed: widget.busy
                                ? null
                                : () => widget.onEditMember(m),
                            icon: const Icon(Icons.edit_outlined, size: 18),
                          ),
                          IconButton(
                            tooltip: 'Delete Member',
                            onPressed: widget.busy
                                ? null
                                : () => widget.onDeleteMember(m),
                            icon: const Icon(Icons.delete_outline, size: 18),
                          ),
                        ],
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Step 5: Circulation Desk (Issue, Return, Renew, Mark Lost)
// ---------------------------------------------------------------------------

class _CirculationStep extends StatefulWidget {
  const _CirculationStep({
    required this.today,
    required this.busy,
    required this.booksById,
    required this.copies,
    required this.racksById,
    required this.members,
    required this.loans,
    required this.reservations,
    required this.fines,
    required this.formatDate,
    required this.onIssue,
    required this.onReturn,
    required this.onRenew,
    required this.onMarkLost,
    required this.onEditLoan,
    required this.onDeleteLoan,
  });

  final DateTime today;
  final bool busy;
  final Map<String, Map<String, Object?>> booksById;
  final List<Map<String, Object?>> copies;
  final Map<String, Map<String, Object?>> racksById;
  final List<Map<String, Object?>> members;
  final List<Map<String, Object?>> loans;
  final List<Map<String, Object?>> reservations;
  final List<Map<String, Object?>> fines;
  final String Function(Object?) formatDate;
  final Future<void> Function({
    required Map<String, Object?> member,
    required Map<String, Object?> copy,
    required DateTime issuedOn,
    required DateTime dueDate,
    String notes,
  })
  onIssue;
  final Future<void> Function(Map<String, Object?> loan) onReturn;
  final Future<void> Function(Map<String, Object?> loan) onRenew;
  final Future<void> Function(Map<String, Object?> loan) onMarkLost;
  final Future<void> Function(Map<String, Object?> loan) onEditLoan;
  final Future<void> Function(Map<String, Object?> loan) onDeleteLoan;

  @override
  State<_CirculationStep> createState() => _CirculationStepState();
}

class _CirculationStepState extends State<_CirculationStep> {
  String? _selectedMemberId;
  String? _selectedCopyId;
  DateTime? _issuedOn;
  DateTime? _dueDate;
  final _notesController = TextEditingController();
  final _searchController = TextEditingController();
  String _loanFilter = 'active';

  @override
  void dispose() {
    _notesController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final membersById = {
      for (final m in widget.members)
        if (m['id'] != null) m['id'].toString(): m,
    };
    final copiesById = {
      for (final c in widget.copies)
        if (c['id'] != null) c['id'].toString(): c,
    };
    final activelyLoanedCopyIds = {
      for (final l in widget.loans)
        if ((l['status']?.toString() == 'issued' ||
                l['status']?.toString() == 'overdue') &&
            l['copy_id'] != null)
          l['copy_id'].toString(),
    };

    final issuableCopies = widget.copies
        .where(
          (c) =>
              (c['status']?.toString() == 'available' ||
                  c['status']?.toString() == 'reserved') &&
              !activelyLoanedCopyIds.contains(c['id']?.toString()),
        )
        .toList();

    final selectedMember = _selectedMemberId == null
        ? null
        : membersById[_selectedMemberId];
    final selectedCopy = _selectedCopyId == null
        ? null
        : copiesById[_selectedCopyId];

    final effectiveIssueDate = _issuedOn ?? widget.today;
    final defaultDue = selectedMember == null
        ? null
        : LibraryRules.defaultDueDate(
            effectiveIssueDate,
            selectedMember['membership_type']?.toString(),
          );
    final effectiveDueDate = _dueDate ?? defaultDue;
    final memberValidTill = selectedMember == null
        ? null
        : LibraryRules.parseDateOnly(selectedMember['validate_till']);
    final exceedsValidTill =
        effectiveDueDate != null &&
        memberValidTill != null &&
        effectiveDueDate.isAfter(memberValidTill);

    final eligibility = (selectedMember != null && selectedCopy != null)
        ? LibraryRules.checkIssueEligibility(
            member: selectedMember,
            copy: selectedCopy,
            allLoans: widget.loans,
            allFines: widget.fines,
            allReservations: widget.reservations,
            issuedOn: effectiveIssueDate,
            dueDate: effectiveDueDate,
          )
        : null;

    final badIssueDates =
        effectiveIssueDate.isAfter(widget.today) ||
        exceedsValidTill ||
        (effectiveDueDate != null &&
            !effectiveDueDate.isAfter(effectiveIssueDate));

    final duePreview = effectiveDueDate;

    final query = _searchController.text.trim().toLowerCase();
    final filteredLoans = widget.loans.where((loan) {
      final status = loan['status']?.toString() ?? '';
      final due = LibraryRules.parseDateOnly(loan['due_date']);
      final isOverdue =
          (status == 'issued' || status == 'overdue') &&
          due != null &&
          widget.today.isAfter(due);
      final matchesFilter = switch (_loanFilter) {
        'active' => status == 'issued' || status == 'overdue',
        'overdue' => isOverdue,
        _ => true,
      };
      if (!matchesFilter) return false;
      if (query.isEmpty) return true;
      final copy = copiesById[loan['copy_id']?.toString()];
      final book = widget.booksById[copy?['book_id']?.toString()];
      final member = membersById[loan['member_id']?.toString()];
      final haystack = [
        loan['loan_code'],
        copy?['copy_code'],
        book?['book_name'],
        member?['member_name'],
        member?['member_code'],
      ].whereType<Object>().join(' ').toLowerCase();
      return haystack.contains(query);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionBox(
          title: 'Quick Issue Book',
          subtitle:
              'Checks active status, expiry date, unpaid fines, tier quotas, and holds.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  SizedBox(
                    width: 320,
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: membersById.containsKey(_selectedMemberId)
                          ? _selectedMemberId
                          : null,
                      decoration: const InputDecoration(
                        labelText: 'Select Member',
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        for (final m in widget.members)
                          DropdownMenuItem(
                            value: m['id'].toString(),
                            child: Text(
                              '${m['member_code'] ?? ''} ${m['member_name'] ?? ''} (${LibraryRules.policyFor(m['membership_type']?.toString()).label})',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (v) => setState(() {
                        _selectedMemberId = v;
                        final m = v == null ? null : membersById[v];
                        _issuedOn ??= widget.today;
                        _dueDate = m == null
                            ? null
                            : LibraryRules.defaultDueDate(
                                _issuedOn!,
                                m['membership_type']?.toString(),
                              );
                      }),
                    ),
                  ),
                  SizedBox(
                    width: 340,
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: issuableCopies.any(
                            (c) => c['id']?.toString() == _selectedCopyId,
                          )
                          ? _selectedCopyId
                          : null,
                      decoration: const InputDecoration(
                        labelText: 'Select Available Book Copy',
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        for (final c in issuableCopies)
                          DropdownMenuItem(
                            value: c['id'].toString(),
                            child: Text(
                              '${c['copy_code'] ?? ''} • ${widget.booksById[c['book_id']?.toString()]?['book_name'] ?? 'Book'} @ ${widget.racksById[c['rack_id']?.toString()]?['rack_name'] ?? 'Rack'}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (v) => setState(() => _selectedCopyId = v),
                    ),
                  ),
                  SizedBox(
                    width: 240,
                    child: cdx.CdxTextField(
                      controller: _notesController,
                      placeholder: 'Optional checkout notes',
                    ),
                  ),
                  SizedBox(
                    width: 190,
                    child: cdx.DateTimePicker(
                      mode: cdx.DateTimePickerMode.date,
                      datePattern: 'DD-MM-YYYY',
                      label: 'Issued On',
                      value: effectiveIssueDate,
                      firstDate: DateTime(1900),
                      lastDate: widget.today,
                      onChanged: (picked) {
                        if (picked == null) return;
                        setState(() {
                          _issuedOn = LibraryRules.dateOnly(picked);
                          if (selectedMember != null && _dueDate == null) {
                            _dueDate = LibraryRules.defaultDueDate(
                              _issuedOn!,
                              selectedMember['membership_type']?.toString(),
                            );
                          }
                        });
                      },
                    ),
                  ),
                  SizedBox(
                    width: 190,
                    child: cdx.DateTimePicker(
                      mode: cdx.DateTimePickerMode.date,
                      datePattern: 'DD-MM-YYYY',
                      label: 'Due Date',
                      value: effectiveDueDate,
                      firstDate: effectiveIssueDate.add(const Duration(days: 1)),
                      lastDate: DateTime(2200),
                      errorText:
                          effectiveDueDate != null &&
                              !effectiveDueDate.isAfter(effectiveIssueDate)
                          ? 'Must be after Issued On'
                          : exceedsValidTill
                          ? 'Exceeds Valid Till (${widget.formatDate(memberValidTill)})'
                          : null,
                      onChanged: (picked) => setState(
                        () => _dueDate = picked == null
                            ? null
                            : LibraryRules.dateOnly(picked),
                      ),
                    ),
                  ),
                ],
              ),
              if (selectedMember != null) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    Chip(
                      label: Text(
                        '${LibraryRules.policyFor(selectedMember['membership_type']?.toString()).label}: ${LibraryRules.activeLoansCountForMember(selectedMember['id'].toString(), widget.loans)}/${LibraryRules.policyFor(selectedMember['membership_type']?.toString()).maxActiveLoans} loans',
                      ),
                    ),
                    Chip(
                      label: Text(
                        'Valid till ${widget.formatDate(selectedMember['validate_till'])}',
                      ),
                    ),
                    Chip(
                      label: Text(
                        'Unpaid fines: Rs ${LibraryRules.unpaidFinesForMember(selectedMember['id'].toString(), widget.fines)}',
                      ),
                    ),
                    if (duePreview != null)
                      Chip(
                        label: Text(
                          'Due preview: ${widget.formatDate(duePreview)}',
                        ),
                      ),
                  ],
                ),
              ],
              if (eligibility != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      eligibility.allowed
                          ? Icons.check_circle
                          : Icons.error_outline,
                      size: 16,
                      color: eligibility.allowed
                          ? Colors.green.shade600
                          : Theme.of(context).colorScheme.error,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      eligibility.allowed
                          ? 'Member is eligible to borrow this copy.'
                          : 'Blocked: ${eligibility.reason}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: eligibility.allowed
                            ? Colors.green.shade700
                            : Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed:
                    widget.busy ||
                        selectedMember == null ||
                        selectedCopy == null ||
                        duePreview == null ||
                        badIssueDates ||
                        (eligibility != null && !eligibility.allowed)
                    ? null
                    : () async {
                        await widget.onIssue(
                          member: selectedMember,
                          copy: selectedCopy,
                          issuedOn: effectiveIssueDate,
                          dueDate: duePreview,
                          notes: _notesController.text,
                        );
                        if (mounted) {
                          setState(() {
                            _selectedCopyId = null;
                            _issuedOn = null;
                            _dueDate = null;
                            _notesController.clear();
                          });
                        }
                      },
                icon: const Icon(Icons.assignment_turned_in_outlined),
                label: Text(
                  duePreview == null
                      ? 'Issue Book'
                      : 'Issue Book (Due ${widget.formatDate(duePreview)})',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _SectionBox(
          title: 'Active & Historical Loans (${filteredLoans.length})',
          trailing: SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'active', label: Text('Active')),
              ButtonSegment(value: 'overdue', label: Text('Overdue')),
              ButtonSegment(value: 'all', label: Text('All')),
            ],
            selected: {_loanFilter},
            onSelectionChanged: (s) => setState(() => _loanFilter = s.first),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              cdx.CdxTextField(
                controller: _searchController,
                placeholder: 'Search loans by code, book, copy, or member...',
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
              if (filteredLoans.isEmpty)
                const Text('No matching loan records.')
              else
                for (final loan in filteredLoans)
                  _LoanRow(
                    loan: loan,
                    copy: copiesById[loan['copy_id']?.toString()],
                    book:
                        widget.booksById[copiesById[loan['copy_id']?.toString()]
                            ?['book_id']
                            ?.toString()],
                    member: membersById[loan['member_id']?.toString()],
                    today: widget.today,
                    busy: widget.busy,
                    formatDate: widget.formatDate,
                    onReturn: () => widget.onReturn(loan),
                    onRenew: () => widget.onRenew(loan),
                    onMarkLost: () => widget.onMarkLost(loan),
                    onEdit: () => widget.onEditLoan(loan),
                    onDelete: () => widget.onDeleteLoan(loan),
                  ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LoanRow extends StatelessWidget {
  const _LoanRow({
    required this.loan,
    required this.copy,
    required this.book,
    required this.member,
    required this.today,
    required this.busy,
    required this.formatDate,
    required this.onReturn,
    required this.onRenew,
    required this.onMarkLost,
    required this.onEdit,
    required this.onDelete,
  });

  final Map<String, Object?> loan;
  final Map<String, Object?>? copy;
  final Map<String, Object?>? book;
  final Map<String, Object?>? member;
  final DateTime today;
  final bool busy;
  final String Function(Object?) formatDate;
  final VoidCallback onReturn;
  final VoidCallback onRenew;
  final VoidCallback onMarkLost;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final status = loan['status']?.toString() ?? 'issued';
    final isOpen = status == 'issued' || status == 'overdue';
    final due = LibraryRules.parseDateOnly(loan['due_date']) ?? today;
    final lateDays = isOpen
        ? LibraryRules.overdueDays(dueDate: due, asOf: today)
        : 0;
    final estFine = isOpen
        ? LibraryRules.calculateOverdueFine(
            dueDate: due,
            returnedOn: today,
            replacementPriceRs: LibraryRules.asInt(
              copy?['replacement_price'],
              fallback: LibraryRules.defaultReplacementPriceRs,
            ),
          )
        : 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${loan['loan_code'] ?? ''} • ${book?['book_name'] ?? 'Book'} (${copy?['copy_code'] ?? ''})',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  'Member: ${member?['member_name'] ?? ''} (${member?['member_code'] ?? ''})  •  Issued: ${formatDate(loan['issued_on'])}  •  Due: ${formatDate(loan['due_date'])}  •  Renewals: ${loan['renewal_count'] ?? 0}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                if (lateDays > 0) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Overdue by $lateDays day(s) — Estimated fine: Rs $estFine',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Chip(label: Text(status.toUpperCase())),
          if (isOpen) ...[
            const SizedBox(width: 8),
            OutlinedButton(
              onPressed: busy ? null : onRenew,
              child: const Text('Renew'),
            ),
            const SizedBox(width: 6),
            FilledButton(
              onPressed: busy ? null : onReturn,
              child: const Text('Return'),
            ),
            const SizedBox(width: 6),
            TextButton(
              onPressed: busy ? null : onMarkLost,
              child: const Text('Lost'),
            ),
          ],
          IconButton(
            tooltip: 'Edit Loan',
            onPressed: busy ? null : onEdit,
            icon: const Icon(Icons.edit_outlined, size: 18),
          ),
          IconButton(
            tooltip: 'Delete Loan',
            onPressed: busy ? null : onDelete,
            icon: const Icon(Icons.delete_outline, size: 18),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Step 6: Reservations
// ---------------------------------------------------------------------------

class _ReservationsStep extends StatefulWidget {
  const _ReservationsStep({
    required this.today,
    required this.busy,
    required this.books,
    required this.members,
    required this.reservations,
    required this.formatDate,
    required this.onCreateReservation,
    required this.onUpdateReservation,
    required this.onEditReservation,
    required this.onDeleteReservation,
  });

  final DateTime today;
  final bool busy;
  final List<Map<String, Object?>> books;
  final List<Map<String, Object?>> members;
  final List<Map<String, Object?>> reservations;
  final String Function(Object?) formatDate;
  final Future<void> Function(Map<String, Object?>) onCreateReservation;
  final Future<void> Function(
    Map<String, Object?> res,
    String status, {
    DateTime? deadline,
  })
  onUpdateReservation;
  final Future<void> Function(Map<String, Object?> res) onEditReservation;
  final Future<void> Function(Map<String, Object?> res) onDeleteReservation;

  @override
  State<_ReservationsStep> createState() => _ReservationsStepState();
}

class _ReservationsStepState extends State<_ReservationsStep> {
  String? _bookId;
  String? _memberId;

  @override
  Widget build(BuildContext context) {
    final booksById = {
      for (final b in widget.books)
        if (b['id'] != null) b['id'].toString(): b,
    };
    final membersById = {
      for (final m in widget.members)
        if (m['id'] != null) m['id'].toString(): m,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionBox(
          title: 'Place Book Reservation',
          subtitle: 'Queue holds on titles so returned copies promote automatically.',
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 280,
                child: DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: booksById.containsKey(_bookId) ? _bookId : null,
                  decoration: const InputDecoration(
                    labelText: 'Book Title',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    for (final b in widget.books)
                      DropdownMenuItem(
                        value: b['id'].toString(),
                        child: Text(
                          '${b['book_name'] ?? ''}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (v) => setState(() => _bookId = v),
                ),
              ),
              SizedBox(
                width: 280,
                child: DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: membersById.containsKey(_memberId)
                      ? _memberId
                      : null,
                  decoration: const InputDecoration(
                    labelText: 'Member',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    for (final m in widget.members)
                      DropdownMenuItem(
                        value: m['id'].toString(),
                        child: Text(
                          '${m['member_code'] ?? ''} ${m['member_name'] ?? ''}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (v) => setState(() => _memberId = v),
                ),
              ),
              FilledButton(
                onPressed: widget.busy || _bookId == null || _memberId == null
                    ? null
                    : () => widget.onCreateReservation({
                        'book_id': _bookId,
                        'member_id': _memberId,
                        'reserved_on': LibraryRules.formatIsoDate(widget.today),
                        'status': 'queued',
                      }),
                child: const Text('Place Reservation'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _SectionBox(
          title: 'Reservation Queue (${widget.reservations.length})',
          child: widget.reservations.isEmpty
              ? const Text('No reservations placed yet.')
              : Column(
                  children: [
                    for (final res in widget.reservations)
                      Builder(
                        builder: (context) {
                          final status = res['status']?.toString() ?? '';
                          final book = booksById[res['book_id']?.toString()];
                          final member =
                              membersById[res['member_id']?.toString()];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: Theme.of(
                                  context,
                                ).colorScheme.outlineVariant,
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${res['reservation_code'] ?? ''} • ${book?['book_name'] ?? 'Book'}',
                                        style: Theme.of(
                                          context,
                                        ).textTheme.titleSmall,
                                      ),
                                      Text(
                                        'Member: ${member?['member_name'] ?? ''}  •  Reserved: ${widget.formatDate(res['reserved_on'])}  •  Pickup Deadline: ${widget.formatDate(res['pickup_deadline'])}',
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                Chip(
                                  label: Text(
                                    status.replaceAll('_', ' ').toUpperCase(),
                                  ),
                                ),
                                if (status == 'queued') ...[
                                  const SizedBox(width: 8),
                                  FilledButton(
                                    onPressed: widget.busy
                                        ? null
                                        : () => widget.onUpdateReservation(
                                            res,
                                            'ready_for_pickup',
                                            deadline: widget.today.add(
                                              const Duration(
                                                days: LibraryRules
                                                    .reservationPickupHoldDays,
                                              ),
                                            ),
                                          ),
                                    child: const Text('Mark Ready'),
                                  ),
                                ],
                                if (status == 'queued' ||
                                    status == 'ready_for_pickup') ...[
                                  const SizedBox(width: 6),
                                  TextButton(
                                    onPressed: widget.busy
                                        ? null
                                        : () => widget.onUpdateReservation(
                                            res,
                                            'cancelled',
                                          ),
                                    child: const Text('Cancel'),
                                  ),
                                ],
                                IconButton(
                                  tooltip: 'Edit Reservation',
                                  onPressed: widget.busy
                                      ? null
                                      : () => widget.onEditReservation(res),
                                  icon: const Icon(Icons.edit_outlined, size: 18),
                                ),
                                IconButton(
                                  tooltip: 'Delete Reservation',
                                  onPressed: widget.busy
                                      ? null
                                      : () => widget.onDeleteReservation(res),
                                  icon: const Icon(Icons.delete_outline, size: 18),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Step 7: Fines & Review
// ---------------------------------------------------------------------------

class _FinesStep extends StatefulWidget {
  const _FinesStep({
    required this.today,
    required this.busy,
    required this.fines,
    required this.membersById,
    required this.loansById,
    required this.formatDate,
    required this.onSettleFine,
    required this.onEditFine,
  });

  final DateTime today;
  final bool busy;
  final List<Map<String, Object?>> fines;
  final Map<String, Map<String, Object?>> membersById;
  final Map<String, Map<String, Object?>> loansById;
  final String Function(Object?) formatDate;
  final Future<void> Function({
    required Map<String, Object?> fine,
    required int addPaid,
    required int addWaived,
    required String note,
    String? paymentMode,
    String? screenshot,
  })
  onSettleFine;
  final Future<void> Function(Map<String, Object?> fine) onEditFine;

  @override
  State<_FinesStep> createState() => _FinesStepState();
}

class _FinesStepState extends State<_FinesStep> {
  String _filter = 'open';

  @override
  Widget build(BuildContext context) {
    final visible = widget.fines.where((f) {
      if (_filter == 'all') return true;
      return LibraryRules.fineBalanceOf(f) > 0;
    }).toList();

    return _SectionBox(
      title: 'Overdue & Lost Book Fines (${visible.length})',
      subtitle:
          'Record Pay is required (Offline textbox or Online transaction screenshot upload) or waive with a mandatory reason note.',
      trailing: SegmentedButton<String>(
        segments: const [
          ButtonSegment(value: 'open', label: Text('Unpaid / Partial')),
          ButtonSegment(value: 'all', label: Text('All Fines')),
        ],
        selected: {_filter},
        onSelectionChanged: (s) => setState(() => _filter = s.first),
      ),
      child: visible.isEmpty
          ? const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text('No fines in this view.'),
            )
          : Column(
              children: [
                for (final fine in visible)
                  Builder(
                    builder: (context) {
                      final member =
                          widget.membersById[fine['member_id']?.toString()];
                      final loan =
                          widget.loansById[fine['loan_id']?.toString()];
                      final balance = LibraryRules.fineBalanceOf(fine);
                      final status = fine['status']?.toString() ?? 'unpaid';
                      final mode = fine['payment_mode']?.toString();
                      final screenshot = fine['transaction_screenshot']
                          ?.toString();
                      final hasShot =
                          screenshot != null && screenshot.isNotEmpty;
                      final note = fine['settlement_note']?.toString() ?? '';
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: Theme.of(context).colorScheme.outlineVariant,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${fine['fine_code'] ?? ''} • ${member?['member_name'] ?? 'Member'} (Loan ${loan?['loan_code'] ?? ''})',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleSmall,
                                  ),
                                  Text(
                                    'Reason: ${fine['reason']}  •  Amount: Rs ${fine['amount'] ?? 0}  •  Paid: Rs ${fine['paid_amount'] ?? 0}  •  Waived: Rs ${fine['waived_amount'] ?? 0}  •  Balance: Rs $balance  •  Assessed: ${widget.formatDate(fine['assessed_on'])}',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall,
                                  ),
                                  if (note.isNotEmpty)
                                    Text(
                                      'Record: $note',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodySmall,
                                    ),
                                ],
                              ),
                            ),
                            if (LibraryRules.asInt(fine['paid_amount']) > 0 &&
                                mode != null) ...[
                              Chip(label: Text(mode.toUpperCase())),
                              const SizedBox(width: 6),
                            ],
                            Chip(label: Text(status.toUpperCase())),
                            if (hasShot) ...[
                              const SizedBox(width: 6),
                              OutlinedButton.icon(
                                onPressed: () => showScreenshotPreviewDialog(
                                  context,
                                  screenshot,
                                ),
                                icon: const Icon(
                                  Icons.image_outlined,
                                  size: 16,
                                ),
                                label: const Text('Screenshot'),
                              ),
                            ],
                            if (balance > 0) ...[
                              const SizedBox(width: 8),
                              FilledButton(
                                onPressed: widget.busy
                                    ? null
                                    : () => _promptSettle(
                                        fine,
                                        balance,
                                        isWaive: false,
                                      ),
                                child: Text('Pay Rs $balance'),
                              ),
                              const SizedBox(width: 6),
                              OutlinedButton(
                                onPressed: widget.busy
                                    ? null
                                    : () => _promptSettle(
                                        fine,
                                        balance,
                                        isWaive: true,
                                      ),
                                child: const Text('Waive'),
                              ),
                            ],
                            IconButton(
                              tooltip: 'Edit Fine',
                              onPressed: widget.busy
                                  ? null
                                  : () => widget.onEditFine(fine),
                              icon: const Icon(Icons.edit_outlined, size: 18),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
              ],
            ),
    );
  }

  Future<void> _promptSettle(
    Map<String, Object?> fine,
    int balance, {
    required bool isWaive,
  }) async {
    final result = await LibraryActions.showFineSettleDialog(
      context,
      fine,
      balance,
      isWaive: isWaive,
    );
    if (result != null && mounted) {
      await widget.onSettleFine(
        fine: fine,
        addPaid: isWaive ? 0 : result.entered,
        addWaived: isWaive ? result.entered : 0,
        note: result.note,
        paymentMode: result.mode,
        screenshot: result.shot,
      );
    }
  }
}
