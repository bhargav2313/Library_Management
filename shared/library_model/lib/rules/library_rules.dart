// Shared real-time business rules for library circulation, quotas, shelf
// capacity, reservations, and overdue fines. Pure Dart so both UI and unit
// tests execute identical policy checks.
import 'package:vyuh_blueprint/vyuh_blueprint.dart'
    show
        BlueprintErrorKind,
        ErrorContextField,
        ErrorContextValueType,
        ErrorDefinition;

/// Tiered borrowing rules keyed by `members.member.membership_type`.
final class MembershipPolicy {
  const MembershipPolicy({
    required this.label,
    required this.maxActiveLoans,
    required this.loanDays,
    required this.maxRenewals,
  });

  final String label;
  final int maxActiveLoans;
  final int loanDays;
  final int maxRenewals;
}

/// Result of evaluating a circulation guard (issue, renew, rack placement, fine).
final class PolicyCheckResult {
  const PolicyCheckResult.ok() : allowed = true, reason = null;
  const PolicyCheckResult.blocked(this.reason) : allowed = false;

  final bool allowed;
  final String? reason;
}

abstract final class LibraryRules {
  static const int dailyFineRateRs = 10;
  static const int graceDays = 1;
  static const int defaultReplacementPriceRs = 500;
  static const int reservationPickupHoldDays = 2;

  static const policyBlockedError = ErrorDefinition(
    name: 'policy_blocked',
    title: 'Rule check failed',
    code: 'library.policy.blocked',
    description: '{reason}',
    kind: BlueprintErrorKind.validation,
    httpStatus: 422,
    context: [
      ErrorContextField(
        name: 'reason',
        title: 'Reason',
        description: 'Why the operation was blocked.',
        valueType: ErrorContextValueType.text,
        required: true,
      ),
    ],
  );

  static const Map<String, MembershipPolicy> membershipPolicies = {
    'student': MembershipPolicy(
      label: 'Student',
      maxActiveLoans: 5,
      loanDays: 14,
      maxRenewals: 2,
    ),
    'staff': MembershipPolicy(
      label: 'Staff',
      maxActiveLoans: 10,
      loanDays: 30,
      maxRenewals: 3,
    ),
    'public': MembershipPolicy(
      label: 'Public',
      maxActiveLoans: 2,
      loanDays: 7,
      maxRenewals: 1,
    ),
  };

  static MembershipPolicy policyFor(String? membershipType) =>
      membershipPolicies[membershipType] ??
      const MembershipPolicy(
        label: 'Public',
        maxActiveLoans: 2,
        loanDays: 7,
        maxRenewals: 1,
      );

  static DateTime dateOnly(DateTime d) => DateTime.utc(d.year, d.month, d.day);

  static DateTime? parseDateOnly(Object? raw) {
    final parsed = switch (raw) {
      final DateTime d => d,
      final String s when s.isNotEmpty => DateTime.tryParse(s),
      _ => null,
    };
    return parsed == null ? null : dateOnly(parsed);
  }

  static String formatIsoDate(DateTime d) {
    final u = dateOnly(d);
    final m = u.month.toString().padLeft(2, '0');
    final day = u.day.toString().padLeft(2, '0');
    return '${u.year.toString().padLeft(4, '0')}-$m-$day';
  }

  static int asInt(Object? raw, {int fallback = 0}) => switch (raw) {
    final int v => v,
    final num v => v.toInt(),
    final String s => int.tryParse(s) ?? fallback,
    _ => fallback,
  };

  /// Computes the default due date for [issuedOn] based on [membershipType].
  static DateTime defaultDueDate(DateTime issuedOn, String? membershipType) =>
      dateOnly(issuedOn).add(Duration(days: policyFor(membershipType).loanDays));

  /// Outstanding unpaid balance on a single fine row.
  static int fineBalanceOf(Map<String, Object?> fine) {
    final status = fine['status']?.toString();
    if (status == 'paid' || status == 'waived') return 0;
    final amount = asInt(fine['amount']);
    final paid = asInt(fine['paid_amount']);
    final waived = asInt(fine['waived_amount']);
    final remaining = amount - paid - waived;
    return remaining > 0 ? remaining : 0;
  }

  /// Total unpaid fine balance for [memberId].
  static int unpaidFinesForMember(
    String memberId,
    Iterable<Map<String, Object?>> fines,
  ) {
    var total = 0;
    for (final fine in fines) {
      if (fine['member_id']?.toString() != memberId) continue;
      total += fineBalanceOf(fine);
    }
    return total;
  }

  /// Count of currently open loans (`issued` or `overdue`) for [memberId].
  static int activeLoansCountForMember(
    String memberId,
    Iterable<Map<String, Object?>> loans,
  ) {
    var count = 0;
    for (final loan in loans) {
      if (loan['member_id']?.toString() != memberId) continue;
      final status = loan['status']?.toString();
      if (status == 'issued' || status == 'overdue') {
        count++;
      }
    }
    return count;
  }

  /// Active physical copies currently occupying [rackId] (excludes `retired`
  /// and `lost` copies; optionally excludes [ignoreCopyId] during an edit).
  static int occupiedCopiesOnRack(
    String rackId,
    Iterable<Map<String, Object?>> copies, {
    String? ignoreCopyId,
  }) {
    var count = 0;
    for (final copy in copies) {
      if (ignoreCopyId != null && copy['id']?.toString() == ignoreCopyId) {
        continue;
      }
      if (copy['rack_id']?.toString() != rackId) continue;
      final status = copy['status']?.toString();
      final condition = copy['condition']?.toString();
      if (status == 'retired' || condition == 'lost') continue;
      count++;
    }
    return count;
  }

  /// Ensures placing a physical copy on [rack] does not exceed [capacity].
  static PolicyCheckResult checkRackCapacity({
    required Map<String, Object?> rack,
    required Iterable<Map<String, Object?>> allCopies,
    String? ignoreCopyId,
  }) {
    final rackId = rack['id']?.toString() ?? '';
    final capacity = asInt(rack['capacity']);
    final used = occupiedCopiesOnRack(
      rackId,
      allCopies,
      ignoreCopyId: ignoreCopyId,
    );
    if (used >= capacity) {
      final rackName = rack['rack_name'] ?? rack['rack_code'] ?? 'Rack';
      return PolicyCheckResult.blocked(
        '$rackName is full ($used / $capacity copies)',
      );
    }
    return const PolicyCheckResult.ok();
  }

  /// Validates `joined_on` and `validate_till` dates consistently across
  /// workflow forms, individual Member screens, and server guards.
  static PolicyCheckResult checkMemberDates({
    required DateTime? joinedOn,
    required DateTime? validateTill,
    required DateTime today,
  }) {
    if (joinedOn == null) {
      return const PolicyCheckResult.blocked('Joined On date is required');
    }
    final joinDay = dateOnly(joinedOn);
    if (joinDay.isAfter(dateOnly(today))) {
      return const PolicyCheckResult.blocked(
        'Joined On cannot be in the future',
      );
    }
    if (validateTill == null) {
      return const PolicyCheckResult.blocked('Validate Till date is required');
    }
    if (dateOnly(validateTill).isBefore(joinDay)) {
      return const PolicyCheckResult.blocked(
        'Validate Till must be on or after Joined On',
      );
    }
    return const PolicyCheckResult.ok();
  }

  /// Validates whether [member] can borrow [copy] on [issuedOn] with an
  /// optional proposed [dueDate].
  static PolicyCheckResult checkIssueEligibility({
    required Map<String, Object?> member,
    required Map<String, Object?> copy,
    required Iterable<Map<String, Object?>> allLoans,
    required Iterable<Map<String, Object?>> allFines,
    required Iterable<Map<String, Object?>> allReservations,
    required DateTime issuedOn,
    DateTime? dueDate,
  }) {
    final memberId = member['id']?.toString() ?? '';
    final copyId = copy['id']?.toString() ?? '';
    if (member['is_active'] != true) {
      return const PolicyCheckResult.blocked('Member account is inactive');
    }
    final validTill = parseDateOnly(member['validate_till']);
    final issueDay = dateOnly(issuedOn);
    if (validTill == null || validTill.isBefore(issueDay)) {
      return const PolicyCheckResult.blocked('Membership has expired');
    }
    if (dueDate != null) {
      final dueDay = dateOnly(dueDate);
      if (!dueDay.isAfter(issueDay)) {
        return const PolicyCheckResult.blocked(
          'Due Date must be after Issued On',
        );
      }
      if (dueDay.isAfter(validTill)) {
        return PolicyCheckResult.blocked(
          'Due Date (${formatIsoDate(dueDay)}) cannot exceed member Valid Till (${formatIsoDate(validTill)})',
        );
      }
    }

    final unpaid = unpaidFinesForMember(memberId, allFines);
    if (unpaid > 0) {
      return PolicyCheckResult.blocked(
        'Member has Rs $unpaid in unpaid fines',
      );
    }

    final policy = policyFor(member['membership_type']?.toString());
    final activeLoans = activeLoansCountForMember(memberId, allLoans);
    if (activeLoans >= policy.maxActiveLoans) {
      return PolicyCheckResult.blocked(
        '${policy.label} borrowing limit reached ($activeLoans/${policy.maxActiveLoans})',
      );
    }

    final copyAlreadyLoaned = allLoans.any(
      (l) =>
          l['copy_id']?.toString() == copyId &&
          (l['status']?.toString() == 'issued' ||
              l['status']?.toString() == 'overdue'),
    );
    if (copyAlreadyLoaned) {
      return const PolicyCheckResult.blocked(
        'This copy already has an active loan',
      );
    }

    final copyStatus = copy['status']?.toString();
    final copyCondition = copy['condition']?.toString();
    if (copyCondition == 'lost') {
      return const PolicyCheckResult.blocked('Copy is marked as lost');
    }
    if (copyStatus == 'available') {
      return const PolicyCheckResult.ok();
    }
    if (copyStatus == 'reserved') {
      final bookId = copy['book_id']?.toString();
      final heldForMember = allReservations.any(
        (r) =>
            r['book_id']?.toString() == bookId &&
            r['member_id']?.toString() == memberId &&
            r['status']?.toString() == 'ready_for_pickup',
      );
      if (heldForMember) return const PolicyCheckResult.ok();
      return const PolicyCheckResult.blocked(
        'Copy is reserved for another member',
      );
    }
    return PolicyCheckResult.blocked(
      'Copy is currently ${copyStatus ?? 'unavailable'}',
    );
  }

  /// Validates whether [loan] can be renewed on [asOfDate] (and ensures
  /// proposed/extended due date does not exceed member Valid Till).
  static PolicyCheckResult checkRenewEligibility({
    required Map<String, Object?> loan,
    required Map<String, Object?> member,
    required Map<String, Object?> copy,
    required Iterable<Map<String, Object?>> allFines,
    required Iterable<Map<String, Object?>> allReservations,
    required DateTime asOfDate,
    DateTime? newDueDate,
  }) {
    final status = loan['status']?.toString();
    if (status != 'issued' && status != 'overdue') {
      return const PolicyCheckResult.blocked('Only active loans can be renewed');
    }
    final memberId = member['id']?.toString() ?? '';
    if (member['is_active'] != true) {
      return const PolicyCheckResult.blocked('Member account is inactive');
    }
    final validTill = parseDateOnly(member['validate_till']);
    final asOf = dateOnly(asOfDate);
    if (validTill == null || validTill.isBefore(asOf)) {
      return const PolicyCheckResult.blocked('Membership has expired');
    }
    final unpaid = unpaidFinesForMember(memberId, allFines);
    if (unpaid > 0) {
      return PolicyCheckResult.blocked(
        'Clear Rs $unpaid in unpaid fines before renewing',
      );
    }

    final policy = policyFor(member['membership_type']?.toString());
    final renewals = asInt(loan['renewal_count']);
    if (renewals >= policy.maxRenewals) {
      return PolicyCheckResult.blocked(
        'Maximum renewals (${policy.maxRenewals}) reached for ${policy.label}',
      );
    }

    final currentDue = parseDateOnly(loan['due_date']) ?? asOf;
    final baseDue = currentDue.isAfter(asOf) ? currentDue : asOf;
    final proposedDue = newDueDate != null
        ? dateOnly(newDueDate)
        : baseDue.add(Duration(days: policy.loanDays));
    if (proposedDue.isAfter(validTill)) {
      return PolicyCheckResult.blocked(
        'Renewed Due Date (${formatIsoDate(proposedDue)}) cannot exceed member Valid Till (${formatIsoDate(validTill)})',
      );
    }

    final bookId = copy['book_id']?.toString();
    final hasOtherHold = allReservations.any(
      (r) =>
          r['book_id']?.toString() == bookId &&
          r['member_id']?.toString() != memberId &&
          (r['status']?.toString() == 'queued' ||
              r['status']?.toString() == 'ready_for_pickup'),
    );
    if (hasOtherHold) {
      return const PolicyCheckResult.blocked(
        'Cannot renew: another member has an active reservation',
      );
    }
    return const PolicyCheckResult.ok();
  }

  /// Overdue days beyond [dueDate] (0 if on/before due date).
  static int overdueDays({required DateTime dueDate, required DateTime asOf}) {
    final diff = dateOnly(asOf).difference(dateOnly(dueDate)).inDays;
    return diff > 0 ? diff : 0;
  }

  /// Overdue fine: Rs 10/day after 1 grace day, capped at [replacementPriceRs].
  static int calculateOverdueFine({
    required DateTime dueDate,
    required DateTime returnedOn,
    int replacementPriceRs = defaultReplacementPriceRs,
  }) {
    final lateDays = overdueDays(dueDate: dueDate, asOf: returnedOn) - graceDays;
    if (lateDays <= 0) return 0;
    final raw = lateDays * dailyFineRateRs;
    if (replacementPriceRs <= 0) return raw;
    return raw > replacementPriceRs ? replacementPriceRs : raw;
  }

  /// Validates fine payment/waiver inputs (including required Record Pay
  /// `offline` textbox vs `online` screenshot) and returns updated status
  /// (`unpaid`, `partial`, `paid`, or `waived`).
  static ({PolicyCheckResult check, String nextStatus}) checkFineSettlement({
    required int totalAmount,
    required int newPaidTotal,
    required int newWaivedTotal,
    required int newlyWaivedDelta,
    required String? note,
    int newlyPaidDelta = 0,
    String? paymentMode,
    String? screenshot,
  }) {
    if (newPaidTotal < 0 || newWaivedTotal < 0) {
      return (
        check: const PolicyCheckResult.blocked('Amounts cannot be negative'),
        nextStatus: 'unpaid',
      );
    }
    if (newPaidTotal + newWaivedTotal > totalAmount) {
      return (
        check: PolicyCheckResult.blocked(
          'Paid + Waived cannot exceed Rs $totalAmount',
        ),
        nextStatus: 'unpaid',
      );
    }
    if (newlyPaidDelta > 0 || (newPaidTotal > 0 && paymentMode != null)) {
      if (paymentMode != 'offline' && paymentMode != 'online') {
        return (
          check: const PolicyCheckResult.blocked(
            'Record Pay is required (choose Offline or Online)',
          ),
          nextStatus: 'unpaid',
        );
      }
      if (paymentMode == 'offline' && (note == null || note.trim().isEmpty)) {
        return (
          check: const PolicyCheckResult.blocked(
            'Offline payment details are required',
          ),
          nextStatus: 'unpaid',
        );
      }
      if (paymentMode == 'online' &&
          (screenshot == null || screenshot.trim().isEmpty)) {
        return (
          check: const PolicyCheckResult.blocked(
            'Upload transaction screenshot is required for online payment',
          ),
          nextStatus: 'unpaid',
        );
      }
    }
    if (newlyWaivedDelta > 0 && (note == null || note.trim().isEmpty)) {
      return (
        check: const PolicyCheckResult.blocked(
          'A reason note is required when waiving a fine',
        ),
        nextStatus: 'unpaid',
      );
    }
    final remaining = totalAmount - newPaidTotal - newWaivedTotal;
    if (remaining == 0) {
      return (
        check: const PolicyCheckResult.ok(),
        nextStatus: newWaivedTotal > 0 && newPaidTotal == 0 ? 'waived' : 'paid',
      );
    }
    if (newPaidTotal > 0 || newWaivedTotal > 0) {
      return (check: const PolicyCheckResult.ok(), nextStatus: 'partial');
    }
    return (check: const PolicyCheckResult.ok(), nextStatus: 'unpaid');
  }
}
