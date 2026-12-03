import 'package:library_model/library_model.dart';
import 'package:test/test.dart';
import 'package:vyuh_blueprint/vyuh_blueprint.dart';

void main() {
  test('the validator finds no errors', () {
    final errors = BlueprintValidator.validate(libraryBlueprint);
    expect(errors, isEmpty, reason: errors.map((e) => e.message).join('\n'));
  });

  test('modules map to schemas, entities to tables', () {
    expect(categoryModule.schema, 'category');
    expect(booksModule.schema, 'books');
    expect(locationsModule.schema, 'locations');
    expect(membersModule.schema, 'members');
    expect(categoryEntity.db.tableName, 'category_master');
    expect(bookEntity.db.tableName, 'book_master');
    expect(bookCopyEntity.db.tableName, 'book_copy_master');
    expect(sectionEntity.db.tableName, 'section_master');
    expect(rackEntity.db.tableName, 'rack_master');
    expect(memberEntity.db.tableName, 'member_master');
    expect(loanEntity.db.tableName, 'loan_master');
    expect(reservationEntity.db.tableName, 'reservation_master');
    expect(fineEntity.db.tableName, 'fine_master');
  });

  test('all fields live in the identity facet (one table per entity)', () {
    List<String> fields(Entity e) => [
      for (final f in e.facets) ...f.properties.map((p) => p.name),
    ];
    expect([for (final f in categoryEntity.facets) f.name], ['identity']);
    expect([for (final f in bookEntity.facets) f.name], ['identity']);
    expect([for (final f in bookCopyEntity.facets) f.name], ['identity']);
    expect([for (final f in sectionEntity.facets) f.name], ['identity']);
    expect([for (final f in rackEntity.facets) f.name], ['identity']);
    expect([for (final f in memberEntity.facets) f.name], ['identity']);
    expect([for (final f in loanEntity.facets) f.name], ['identity']);
    expect([for (final f in reservationEntity.facets) f.name], ['identity']);
    expect([for (final f in fineEntity.facets) f.name], ['identity']);
    expect(fields(categoryEntity), [
      'category_code',
      'category_name',
      'description',
      'is_active',
    ]);
    expect(fields(bookEntity), [
      'book_code',
      'book_name',
      'category_id',
      'author',
      'isbn',
      'publisher',
      'publication_year',
    ]);
    expect(fields(bookCopyEntity), [
      'copy_code',
      'book_id',
      'rack_id',
      'barcode',
      'condition',
      'status',
      'acquired_on',
      'replacement_price',
    ]);
    expect(fields(sectionEntity), ['section_code', 'section_name', 'floor_no']);
    expect(fields(rackEntity), [
      'rack_code',
      'rack_name',
      'section_id',
      'capacity',
    ]);
    expect(fields(memberEntity), [
      'member_code',
      'member_name',
      'email',
      'phone',
      'membership_type',
      'joined_on',
      'validate_till',
      'is_active',
    ]);
    expect(fields(loanEntity), [
      'loan_code',
      'copy_id',
      'member_id',
      'issued_on',
      'due_date',
      'returned_on',
      'renewal_count',
      'status',
      'notes',
    ]);
    expect(fields(reservationEntity), [
      'reservation_code',
      'book_id',
      'member_id',
      'reserved_on',
      'pickup_deadline',
      'status',
    ]);
    expect(fields(fineEntity), [
      'fine_code',
      'loan_id',
      'member_id',
      'reason',
      'amount',
      'paid_amount',
      'waived_amount',
      'payment_mode',
      'status',
      'assessed_on',
      'settled_on',
      'settlement_note',
      'transaction_screenshot',
    ]);
  });

  test('module dependencies and exports are wired across catalog and circulation', () {
    expect(booksModule.dependencies, [CategoryRefs.module, LocationRefs.module]);
    expect(circulationModule.dependencies, [BookRefs.module, MemberRefs.module]);
    expect(categoryModule.exports.map((e) => e.qualifiedName), [
      'category.category',
    ]);
    expect(locationsModule.exports.map((e) => e.qualifiedName), [
      'locations.section',
      'locations.rack',
    ]);
  });

  test('codes are auto-numbered with CAT, BK, SEC, RK, and MEM prefixes', () {
    String? prefix(Property<Object?> p) =>
        p.facets.whereType<NumberPrefixFacet>().firstOrNull?.prefix;
    expect(prefix(CategoryProperties.code), 'CAT');
    expect(prefix(BookProperties.code), 'BK');
    expect(prefix(SectionProperties.code), 'SEC');
    expect(prefix(RackProperties.code), 'RK');
    expect(prefix(MemberProperties.code), 'MEM');
  });

  test('member choice, date, yesNo, lengths, and display are configured', () {
    final choice = MemberProperties.membershipType.kind as ChoiceKind<String>;
    expect(choice.layout, ChoiceLayout.dropdown);
    expect(choice.options.map((o) => o.title), ['Student', 'Staff', 'Public']);
    expect((MemberProperties.name.kind as TextKind).maxLength, 100);
    expect(MemberProperties.email.required, isTrue);
    expect((MemberProperties.email.kind as TextKind).maxLength, 100);
    expect(MemberProperties.phone.required, isTrue);
    expect((MemberProperties.phone.kind as TextKind).maxLength, 10);
    expect(MemberProperties.joinedOn.kind, isA<DateKind>());
    expect(MemberProperties.joinedOn.format, Format.date('dd-MM-yyyy'));
    expect(MemberProperties.joinedOn.checks, [
      const WithinDaysOfToday(future: 0),
    ]);
    expect(MemberProperties.validateTill.kind, isA<DateKind>());
    expect(MemberProperties.validateTill.required, isTrue);
    expect(MemberProperties.validateTill.format, Format.date('dd-MM-yyyy'));
    expect(MemberProperties.isActive.kind, isA<YesNoKind>());
    expect(MemberProperties.isActive.defaultsTo, const DefaultValue(true));
    expect(memberEntity.ui.display.title, 'member_name');
  });

  test('unique keys and numeric bounds are configured across entities', () {
    expect(categoryEntity.uniqueKeys.length, 2);
    expect((CategoryProperties.description.kind as TextKind).maxLength, 500);
    expect(BookProperties.author.required, isTrue);
    expect(bookEntity.uniqueKeys.length, 3);
    expect(sectionEntity.uniqueKeys.length, 2);
    expect(rackEntity.uniqueKeys.length, 2);
    expect((RackProperties.capacity.kind as WholeNumberKind).max, 500);
    expect(memberEntity.uniqueKeys.length, 3);
  });

  test('member validation rules enforce name, email, phone, and dates', () {
    final schema = PropertySchema([
      MemberProperties.name,
      MemberProperties.email,
      MemberProperties.phone,
      MemberProperties.joinedOn,
      MemberProperties.validateTill,
    ]);
    const region = Region(locale: 'en-US', timeZone: TimeZone('UTC'));
    final today = DateTime.utc(2026, 11, 27);

    CheckedValues check(Map<String, Object?> data) => CheckedValues.of(
      schema,
      JsonTarget(data),
      clock: () => today,
      region: region,
    );

    final valid = check({
      'member_name': 'Priya Sharma',
      'email': 'priya@library.org',
      'phone': '9876543210',
      'joined_on': '2026-11-26',
      'validate_till': '2027-11-26',
    });
    expect(valid.issues, isEmpty);

    // Same day validate_till == joined_on is allowed.
    final sameDay = check({
      'member_name': 'A. P. J. Kalam',
      'email': 'kalam@library.org',
      'phone': '9123456789',
      'joined_on': '2026-11-27',
      'validate_till': '2026-11-27',
    });
    expect(sameDay.issues, isEmpty);

    // Digits in member_name rejected.
    expect(
      check({
        'member_name': 'Priya123',
        'email': 'priya@library.org',
        'phone': '9876543210',
        'joined_on': '2026-11-26',
        'validate_till': '2027-11-26',
      }).issues,
      isNotEmpty,
    );

    // Invalid email rejected.
    expect(
      check({
        'member_name': 'Priya Sharma',
        'email': 'not-an-email',
        'phone': '9876543210',
        'joined_on': '2026-11-26',
        'validate_till': '2027-11-26',
      }).issues,
      isNotEmpty,
    );

    // Non-numeric or < 10 digit phone rejected.
    expect(
      check({
        'member_name': 'Priya Sharma',
        'email': 'priya@library.org',
        'phone': '98765abc10',
        'joined_on': '2026-11-26',
        'validate_till': '2027-11-26',
      }).issues,
      isNotEmpty,
    );
    expect(
      check({
        'member_name': 'Priya Sharma',
        'email': 'priya@library.org',
        'phone': '98765',
        'joined_on': '2026-11-26',
        'validate_till': '2027-11-26',
      }).issues,
      isNotEmpty,
    );

    // Future joined_on rejected.
    expect(
      check({
        'member_name': 'Priya Sharma',
        'email': 'priya@library.org',
        'phone': '9876543210',
        'joined_on': '2026-11-28',
        'validate_till': '2027-11-26',
      }).issues,
      isNotEmpty,
    );

    // validate_till before joined_on rejected.
    expect(
      check({
        'member_name': 'Priya Sharma',
        'email': 'priya@library.org',
        'phone': '9876543210',
        'joined_on': '2026-11-26',
        'validate_till': '2026-11-25',
      }).issues,
      isNotEmpty,
    );
  });

  test('shell text scaling exposes multiple steps for the user menu slider', () {
    expect(
      libraryBlueprint.shell.appearance.textScaleSteps,
      [0.8, 0.9, 1.0, 1.1, 1.2, 1.3, 1.4, 1.5],
    );
  });

  test('workflow custom route coexists with all individual entity routes', () {
    final assembled = libraryBlueprint.assemble();
    final routeNames = {for (final r in assembled.routes) r.name};
    expect(routeNames, contains('library_workspace'));
    expect(routeNames, contains('category_category'));
    expect(routeNames, contains('books_book'));
    expect(routeNames, contains('books_book_copy'));
    expect(routeNames, contains('locations_section'));
    expect(routeNames, contains('locations_rack'));
    expect(routeNames, contains('members_member'));
    expect(routeNames, contains('circulation_loan'));
    expect(routeNames, contains('circulation_reservation'));
    expect(routeNames, contains('circulation_fine'));
    expect(assembled.workspace.navigation.landing?.routeRef, 'library_workspace');
  });

  test('LibraryRules enforces rack capacity, quotas, eligibility, and fines', () {
    final today = DateTime.utc(2026, 11, 30);

    // Tiered quotas
    expect(LibraryRules.policyFor('student').maxActiveLoans, 5);
    expect(LibraryRules.policyFor('student').loanDays, 14);
    expect(LibraryRules.policyFor('staff').maxActiveLoans, 10);
    expect(LibraryRules.policyFor('staff').loanDays, 30);
    expect(LibraryRules.policyFor('public').maxActiveLoans, 2);
    expect(LibraryRules.policyFor('public').loanDays, 7);

    // Rack capacity
    final rack = {'id': 'r1', 'rack_name': 'Rack A1', 'capacity': 2};
    expect(
      LibraryRules.checkRackCapacity(
        rack: rack,
        allCopies: [
          {'id': 'c1', 'rack_id': 'r1', 'status': 'available', 'condition': 'good'},
          {'id': 'c2', 'rack_id': 'r1', 'status': 'retired', 'condition': 'worn'},
        ],
      ).allowed,
      isTrue,
    );
    expect(
      LibraryRules.checkRackCapacity(
        rack: rack,
        allCopies: [
          {'id': 'c1', 'rack_id': 'r1', 'status': 'available', 'condition': 'good'},
          {'id': 'c2', 'rack_id': 'r1', 'status': 'issued', 'condition': 'good'},
        ],
      ).allowed,
      isFalse,
    );

    // Issue eligibility
    final activeStudent = {
      'id': 'm1',
      'membership_type': 'student',
      'is_active': true,
      'validate_till': '2027-06-01',
    };
    final availCopy = {
      'id': 'c1',
      'book_id': 'b1',
      'status': 'available',
      'condition': 'good',
    };
    expect(
      LibraryRules.checkIssueEligibility(
        member: activeStudent,
        copy: availCopy,
        allLoans: const [],
        allFines: const [],
        allReservations: const [],
        issuedOn: today,
      ).allowed,
      isTrue,
    );
    // Unpaid fine blocks issue
    expect(
      LibraryRules.checkIssueEligibility(
        member: activeStudent,
        copy: availCopy,
        allLoans: const [],
        allFines: [
          {'member_id': 'm1', 'amount': 50, 'paid_amount': 0, 'waived_amount': 0, 'status': 'unpaid'},
        ],
        allReservations: const [],
        issuedOn: today,
      ).allowed,
      isFalse,
    );
    // Public tier max 2 active loans blocks 3rd
    expect(
      LibraryRules.checkIssueEligibility(
        member: {
          'id': 'm2',
          'membership_type': 'public',
          'is_active': true,
          'validate_till': '2027-06-01',
        },
        copy: availCopy,
        allLoans: [
          {'id': 'l1', 'member_id': 'm2', 'status': 'issued'},
          {'id': 'l2', 'member_id': 'm2', 'status': 'overdue'},
        ],
        allFines: const [],
        allReservations: const [],
        issuedOn: today,
      ).allowed,
      isFalse,
    );

    // Overdue fine: 1 grace day, Rs 10/day after grace day, capped at replacement
    final due = DateTime.utc(2026, 11, 20);
    expect(LibraryRules.calculateOverdueFine(dueDate: due, returnedOn: due), 0);
    expect(
      LibraryRules.calculateOverdueFine(
        dueDate: due,
        returnedOn: DateTime.utc(2026, 11, 21),
      ),
      0,
    );
    expect(
      LibraryRules.calculateOverdueFine(
        dueDate: due,
        returnedOn: DateTime.utc(2026, 11, 25),
      ),
      40,
    );
    expect(
      LibraryRules.calculateOverdueFine(
        dueDate: due,
        returnedOn: DateTime.utc(2027, 3, 1),
        replacementPriceRs: 500,
      ),
      500,
    );

    // Fine settlement requires note for waivers
    expect(
      LibraryRules.checkFineSettlement(
        totalAmount: 40,
        newPaidTotal: 0,
        newWaivedTotal: 40,
        newlyWaivedDelta: 40,
        note: '',
      ).check.allowed,
      isFalse,
    );
    final settled = LibraryRules.checkFineSettlement(
      totalAmount: 40,
      newPaidTotal: 40,
      newWaivedTotal: 0,
      newlyWaivedDelta: 0,
      newlyPaidDelta: 40,
      paymentMode: 'offline',
      note: 'RCPT-101',
    );
    expect(settled.check.allowed, isTrue);
    expect(settled.nextStatus, 'paid');

    // Offline payment without note must block; online without screenshot must block;
    // online with screenshot must succeed.
    expect(
      LibraryRules.checkFineSettlement(
        totalAmount: 40,
        newPaidTotal: 40,
        newWaivedTotal: 0,
        newlyWaivedDelta: 0,
        newlyPaidDelta: 40,
        paymentMode: 'offline',
        note: '',
      ).check.allowed,
      isFalse,
    );
    expect(
      LibraryRules.checkFineSettlement(
        totalAmount: 40,
        newPaidTotal: 40,
        newWaivedTotal: 0,
        newlyWaivedDelta: 0,
        newlyPaidDelta: 40,
        paymentMode: 'online',
        note: '',
        screenshot: '',
      ).check.allowed,
      isFalse,
    );
    expect(
      LibraryRules.checkFineSettlement(
        totalAmount: 40,
        newPaidTotal: 40,
        newWaivedTotal: 0,
        newlyWaivedDelta: 0,
        newlyPaidDelta: 40,
        paymentMode: 'online',
        note: '',
        screenshot: 'data:image/png;base64,iVBORw0KGgo=',
      ).check.allowed,
      isTrue,
    );

    // Due date exceeding member validate_till must block on Issue & Renew
    expect(
      LibraryRules.checkIssueEligibility(
        member: activeStudent,
        copy: availCopy,
        allLoans: const [],
        allFines: const [],
        allReservations: const [],
        issuedOn: today,
        dueDate: DateTime.utc(2027, 6, 5),
      ).allowed,
      isFalse,
    );
    expect(
      LibraryRules.checkRenewEligibility(
        loan: {
          'id': 'l-exp',
          'member_id': 'm1',
          'copy_id': 'c1',
          'due_date': '2027-05-25',
          'renewal_count': 0,
          'status': 'issued',
        },
        member: activeStudent,
        copy: availCopy,
        allFines: const [],
        allReservations: const [],
        asOfDate: DateTime.utc(2027, 5, 25),
      ).allowed,
      isFalse,
    );

    // Copy with existing active loan must be blocked even if status looks stale
    expect(
      LibraryRules.checkIssueEligibility(
        member: activeStudent,
        copy: availCopy,
        allLoans: [
          {'id': 'l-dup', 'copy_id': 'c1', 'member_id': 'm-other', 'status': 'issued'},
        ],
        allFines: const [],
        allReservations: const [],
        issuedOn: today,
      ).allowed,
      isFalse,
    );

    // Member date consistency check (joined_on <= today, validate_till >= joined_on)
    expect(
      LibraryRules.checkMemberDates(
        joinedOn: null,
        validateTill: today,
        today: today,
      ).allowed,
      isFalse,
    );
    expect(
      LibraryRules.checkMemberDates(
        joinedOn: today.add(const Duration(days: 1)),
        validateTill: today.add(const Duration(days: 30)),
        today: today,
      ).allowed,
      isFalse,
    );
    expect(
      LibraryRules.checkMemberDates(
        joinedOn: today,
        validateTill: today.subtract(const Duration(days: 1)),
        today: today,
      ).allowed,
      isFalse,
    );
    expect(
      LibraryRules.checkMemberDates(
        joinedOn: today,
        validateTill: today,
        today: today,
      ).allowed,
      isTrue,
    );
  });
}
