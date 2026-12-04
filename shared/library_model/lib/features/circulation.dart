// Module "circulation": owns Loan, Reservation, and Fine entities.
import 'package:vyuh_blueprint/vyuh_blueprint.dart';

import 'books.dart';
import 'members.dart';

abstract final class CirculationRefs {
  static const module = ModuleRef('circulation');
  static const loan = EntityRef(module: module, name: 'loan');
  static const reservation = EntityRef(module: module, name: 'reservation');
  static const fine = EntityRef(module: module, name: 'fine');
}

/// Book issue, return, and renewal transactions.
abstract final class LoanProperties {
  /// Auto-generated: LN-00001, LN-00002 … (read-only in the form).
  static final code = StandardProperties.number(
    name: 'loan_code',
    prefix: 'LN',
    scheme: NumberScheme.prefixed(digits: 5),
    maxLength: 8,
  );

  static final copyId = StandardProperties.reference(
    'copy_id',
    title: 'Book Copy',
    required: true,
    target: BookRefs.bookCopy,
  );

  static final copy = Relationship(
    name: 'book_copy',
    target: BookRefs.bookCopy,
    field: copyId,
    cardinality: RelationshipCardinality.hasOne,
    kind: RelationshipMeaning.takesPartIn,
    onDelete: OnDelete.restrict,
  );

  static final memberId = StandardProperties.reference(
    'member_id',
    title: 'Member',
    required: true,
    target: MemberRefs.member,
  );

  static final member = Relationship(
    name: 'member',
    target: MemberRefs.member,
    field: memberId,
    cardinality: RelationshipCardinality.hasOne,
    kind: RelationshipMeaning.takesPartIn,
    onDelete: OnDelete.restrict,
  );

  static final issuedOn = Property.date(
    'issued_on',
    title: 'Issued On',
    required: true,
    checks: const [WithinDaysOfToday(future: 0)],
  ).also(format: Format.date('dd-MM-yyyy'));

  static final dueDate = Property.date(
    'due_date',
    title: 'Due Date',
    required: true,
    checks: [
      Compare(
        .greaterThan,
        other: issuedOn,
        message: 'Due Date must be after Issued On',
      ),
    ],
  ).also(format: Format.date('dd-MM-yyyy'));

  static final returnedOn = Property.date(
    'returned_on',
    title: 'Returned On',
    checks: [
      Compare(
        .atLeast,
        other: issuedOn,
        message: 'Returned On must be on or after Issued On',
      ),
    ],
  ).also(format: Format.date('dd-MM-yyyy'));

  static final renewalCount = Property.wholeNumber(
    'renewal_count',
    title: 'Renewals',
    required: true,
    atLeast: 0,
    atMost: 5,
    defaultsTo: const DefaultValue(0),
  );

  static final status = Property.choice(
    'status',
    title: 'Status',
    required: true,
    layout: ChoiceLayout.dropdown,
    defaultsTo: const DefaultValue('issued'),
    options: const {
      'issued': Option('Issued'),
      'returned': Option('Returned'),
      'overdue': Option('Overdue'),
      'lost': Option('Lost'),
    },
  );

  static final notes = Property.text(
    'notes',
    title: 'Notes',
    hint: 'Optional desk notes',
    lines: 2,
    maxLength: 300,
  );
}

final loanEntity = Entity(
  name: 'loan',
  title: 'Loan',
  nature: EntityNature.event,
  history: const History.versions(),
  db: const EntityDb(tableName: 'loan_master'),
  ui: const EntityUI(display: RecordDisplay(title: 'loan_code')),
  uniqueKeys: [UniqueKey([LoanProperties.code])],
  facets: [
    IdentityFacet(
      properties: [
        LoanProperties.code,
        LoanProperties.copyId,
        LoanProperties.memberId,
        LoanProperties.issuedOn,
        LoanProperties.dueDate,
        LoanProperties.returnedOn,
        LoanProperties.renewalCount,
        LoanProperties.status,
        LoanProperties.notes,
      ],
      relationships: [LoanProperties.copy, LoanProperties.member],
    ),
  ],
);

/// Hold / reservation waitlist on a Book title for a Member.
abstract final class ReservationProperties {
  /// Auto-generated: RSV-00001, RSV-00002 … (read-only in the form).
  static final code = StandardProperties.number(
    name: 'reservation_code',
    prefix: 'RSV',
    scheme: NumberScheme.prefixed(digits: 5),
    maxLength: 9,
  );

  static final bookId = StandardProperties.reference(
    'book_id',
    title: 'Book',
    required: true,
    target: BookRefs.book,
  );

  static final book = Relationship(
    name: 'book',
    target: BookRefs.book,
    field: bookId,
    cardinality: RelationshipCardinality.hasOne,
    kind: RelationshipMeaning.about,
    onDelete: OnDelete.restrict,
  );

  static final memberId = StandardProperties.reference(
    'member_id',
    title: 'Member',
    required: true,
    target: MemberRefs.member,
  );

  static final member = Relationship(
    name: 'member',
    target: MemberRefs.member,
    field: memberId,
    cardinality: RelationshipCardinality.hasOne,
    kind: RelationshipMeaning.takesPartIn,
    onDelete: OnDelete.restrict,
  );

  static final reservedOn = Property.date(
    'reserved_on',
    title: 'Reserved On',
    required: true,
    checks: const [WithinDaysOfToday(future: 0)],
  ).also(format: Format.date('dd-MM-yyyy'));

  static final pickupDeadline = Property.date(
    'pickup_deadline',
    title: 'Pickup Deadline',
    checks: [
      Compare(
        .atLeast,
        other: reservedOn,
        message: 'Pickup Deadline must be on or after Reserved On',
      ),
    ],
  ).also(format: Format.date('dd-MM-yyyy'));

  static final status = Property.choice(
    'status',
    title: 'Status',
    required: true,
    layout: ChoiceLayout.dropdown,
    defaultsTo: const DefaultValue('queued'),
    options: const {
      'queued': Option('Queued'),
      'ready_for_pickup': Option('Ready for Pickup'),
      'fulfilled': Option('Fulfilled'),
      'expired': Option('Expired'),
      'cancelled': Option('Cancelled'),
    },
  );
}

final reservationEntity = Entity(
  name: 'reservation',
  title: 'Reservation',
  nature: EntityNature.event,
  history: const History.versions(),
  db: const EntityDb(tableName: 'reservation_master'),
  ui: const EntityUI(display: RecordDisplay(title: 'reservation_code')),
  uniqueKeys: [UniqueKey([ReservationProperties.code])],
  facets: [
    IdentityFacet(
      properties: [
        ReservationProperties.code,
        ReservationProperties.bookId,
        ReservationProperties.memberId,
        ReservationProperties.reservedOn,
        ReservationProperties.pickupDeadline,
        ReservationProperties.status,
      ],
      relationships: [
        ReservationProperties.book,
        ReservationProperties.member,
      ],
    ),
  ],
);

/// Overdue / lost / damage fines assessed on a Loan for a Member.
abstract final class FineProperties {
  /// Auto-generated: FN-00001, FN-00002 … (read-only in the form).
  static final code = StandardProperties.number(
    name: 'fine_code',
    prefix: 'FN',
    scheme: NumberScheme.prefixed(digits: 5),
    maxLength: 8,
  );

  static final loanId = StandardProperties.reference(
    'loan_id',
    title: 'Loan',
    required: true,
    target: CirculationRefs.loan,
  );

  static final loan = Relationship(
    name: 'loan',
    target: CirculationRefs.loan,
    field: loanId,
    cardinality: RelationshipCardinality.hasOne,
    kind: RelationshipMeaning.takesPartIn,
    onDelete: OnDelete.restrict,
  );

  static final memberId = StandardProperties.reference(
    'member_id',
    title: 'Member',
    required: true,
    target: MemberRefs.member,
  );

  static final member = Relationship(
    name: 'member',
    target: MemberRefs.member,
    field: memberId,
    cardinality: RelationshipCardinality.hasOne,
    kind: RelationshipMeaning.takesPartIn,
    onDelete: OnDelete.restrict,
  );

  static final reason = Property.choice(
    'reason',
    title: 'Reason',
    required: true,
    layout: ChoiceLayout.dropdown,
    defaultsTo: const DefaultValue('overdue'),
    options: const {
      'overdue': Option('Overdue Return'),
      'lost': Option('Lost Book'),
      'damaged': Option('Damaged Book'),
    },
  );

  static final amount = Property.wholeNumber(
    'amount',
    title: 'Fine Amount (Rs)',
    required: true,
    atLeast: 0,
    atMost: 100000,
  );

  static final paidAmount = Property.wholeNumber(
    'paid_amount',
    title: 'Paid Amount (Rs)',
    required: true,
    atLeast: 0,
    atMost: 100000,
    defaultsTo: const DefaultValue(0),
  );

  static final waivedAmount = Property.wholeNumber(
    'waived_amount',
    title: 'Waived Amount (Rs)',
    required: true,
    atLeast: 0,
    atMost: 100000,
    defaultsTo: const DefaultValue(0),
  );

  static final status = Property.choice(
    'status',
    title: 'Status',
    required: true,
    layout: ChoiceLayout.dropdown,
    defaultsTo: const DefaultValue('unpaid'),
    options: const {
      'unpaid': Option('Unpaid'),
      'partial': Option('Partial'),
      'paid': Option('Paid'),
      'waived': Option('Waived'),
    },
  );

  static final assessedOn = Property.date(
    'assessed_on',
    title: 'Assessed On',
    required: true,
    checks: const [WithinDaysOfToday(future: 0)],
  ).also(format: Format.date('dd-MM-yyyy'));

  static final settledOn = Property.date(
    'settled_on',
    title: 'Settled On',
    checks: [
      Compare(
        .atLeast,
        other: assessedOn,
        message: 'Settled On must be on or after Assessed On',
      ),
    ],
  ).also(format: Format.date('dd-MM-yyyy'));

  static final paymentMode = Property.choice(
    'payment_mode',
    title: 'Record Pay',
    required: true,
    layout: ChoiceLayout.dropdown,
    defaultsTo: const DefaultValue('offline'),
    options: const {
      'offline': Option('Offline'),
      'online': Option('Online'),
    },
  );

  static final settlementNote = Property.text(
    'settlement_note',
    title: 'Offline Payment Record / Waiver Note',
    hint: 'Cash receipt / voucher details or waiver reason',
    maxLength: 500,
  );

  static final transactionScreenshot = Property.text(
    'transaction_screenshot',
    title: 'Transaction Screenshot',
    hint: 'Uploaded online payment transaction screenshot',
    maxLength: 2000000,
  );
}

final fineEntity = Entity(
  name: 'fine',
  title: 'Fine',
  nature: EntityNature.event,
  history: const History.versions(),
  db: const EntityDb(tableName: 'fine_master'),
  ui: const EntityUI(display: RecordDisplay(title: 'fine_code')),
  uniqueKeys: [UniqueKey([FineProperties.code])],
  facets: [
    IdentityFacet(
      properties: [
        FineProperties.code,
        FineProperties.loanId,
        FineProperties.memberId,
        FineProperties.reason,
        FineProperties.amount,
        FineProperties.paidAmount,
        FineProperties.waivedAmount,
        FineProperties.paymentMode,
        FineProperties.status,
        FineProperties.assessedOn,
        FineProperties.settledOn,
        FineProperties.settlementNote,
        FineProperties.transactionScreenshot,
      ],
      relationships: [FineProperties.loan, FineProperties.member],
    ),
  ],
);

final circulationModule = Module(
  name: 'circulation',
  title: 'Circulation',
  entities: [loanEntity, reservationEntity, fineEntity],
  dependencies: const [BookRefs.module, MemberRefs.module],
  exports: const [
    EntityExport(entity: CirculationRefs.loan),
    EntityExport(entity: CirculationRefs.reservation),
    EntityExport(entity: CirculationRefs.fine),
  ],
);
