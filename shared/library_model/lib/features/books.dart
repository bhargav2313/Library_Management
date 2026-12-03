// Module "books": owns Book and BookCopy. A Book belongs to a Category; each
// physical BookCopy belongs to a Book and sits on a Rack.
import 'package:vyuh_blueprint/vyuh_blueprint.dart';

import 'category.dart';
import 'locations.dart';

abstract final class BookRefs {
  static const module = ModuleRef('books');
  static const book = EntityRef(module: module, name: 'book');
  static const bookCopy = EntityRef(module: module, name: 'book_copy');
}

/// The fields of the Create Book form.
abstract final class BookProperties {
  /// Auto-generated: BK-00001, BK-00002 … (read-only in the form).
  static final code = StandardProperties.number(
    name: 'book_code',
    prefix: 'BK',
    scheme: NumberScheme.prefixed(digits: 5),
    maxLength: 8,
  );

  static final name = Property.text(
    'book_name',
    title: 'Book Name',
    hint: 'e.g. Clean Code',
    required: true,
    minLength: 1,
    maxLength: 150,
  );

  /// Parent Category (dropdown in the form).
  static final categoryId = StandardProperties.reference(
    'category_id',
    title: 'Category',
    required: true,
    target: CategoryRefs.category,
  );

  static final category = Relationship(
    name: 'category',
    target: CategoryRefs.category,
    field: categoryId,
    cardinality: RelationshipCardinality.hasOne,
    kind: RelationshipMeaning.classifiedBy,
    onDelete: OnDelete.restrict,
  );

  static final author = Property.text(
    'author',
    title: 'Author',
    hint: 'e.g. Robert C. Martin',
    required: true,
    minLength: 2,
    maxLength: 150,
    forPeople: true,
    checks: const [
      MustMatch(
        r"^[A-Za-z][A-Za-z .'-]*$",
        message: 'Author name must contain letters only',
      ),
    ],
  );

  static final isbn = Property.text(
    'isbn',
    title: 'ISBN',
    hint: 'e.g. 9780132350884',
    minLength: 10,
    maxLength: 17,
    checks: const [
      MustMatch(
        r'^(?:[0-9]{9}[0-9Xx]|[0-9]{13}|[0-9]{1,5}-[0-9]{1,7}-[0-9]{1,7}-[0-9Xx])$',
        message: 'Enter a valid 10 or 13 digit ISBN',
      ),
    ],
  );

  static final publisher = Property.text(
    'publisher',
    title: 'Publisher',
    hint: 'e.g. Prentice Hall',
    maxLength: 120,
  );

  static final publicationYear = Property.wholeNumber(
    'publication_year',
    title: 'Publication Year',
    atLeast: 1450,
    atMost: 2030,
  );
}

final bookEntity = Entity(
  name: 'book',
  title: 'Book',
  nature: EntityNature.information,
  history: const History.versions(),
  db: const EntityDb(tableName: 'book_master'),
  ui: const EntityUI(display: RecordDisplay(title: 'book_name')),
  uniqueKeys: [
    UniqueKey([BookProperties.code]),
    UniqueKey([BookProperties.name, BookProperties.author]),
    UniqueKey([BookProperties.isbn]),
  ],
  facets: [
    // One facet = one table: book_master holds every field, including the
    // category_id foreign key. (Each extra Facet would become its own table.)
    IdentityFacet(
      properties: [
        BookProperties.code,
        BookProperties.name,
        BookProperties.categoryId,
        BookProperties.author,
        BookProperties.isbn,
        BookProperties.publisher,
        BookProperties.publicationYear,
      ],
      relationships: [BookProperties.category],
    ),
  ],
);

/// Physical copy inventory of a Book, placed on a specific Rack.
abstract final class BookCopyProperties {
  /// Auto-generated: CPY-00001, CPY-00002 … (read-only in the form).
  static final code = StandardProperties.number(
    name: 'copy_code',
    prefix: 'CPY',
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

  static final rackId = StandardProperties.reference(
    'rack_id',
    title: 'Rack',
    required: true,
    target: LocationRefs.rack,
  );

  static final rack = Relationship(
    name: 'rack',
    target: LocationRefs.rack,
    field: rackId,
    cardinality: RelationshipCardinality.hasOne,
    kind: RelationshipMeaning.locatedIn,
    onDelete: OnDelete.restrict,
  );

  static final barcode = Property.text(
    'barcode',
    title: 'Barcode',
    hint: 'e.g. LIB-000101',
    minLength: 3,
    maxLength: 40,
    checks: const [
      MustMatch(
        r'^[A-Za-z0-9-]+$',
        message: 'Barcode must contain letters, numbers, or hyphens only',
      ),
    ],
  );

  static final condition = Property.choice(
    'condition',
    title: 'Condition',
    required: true,
    layout: ChoiceLayout.dropdown,
    defaultsTo: const DefaultValue('good'),
    options: const {
      'new_copy': Option('New'),
      'good': Option('Good'),
      'worn': Option('Worn'),
      'damaged': Option('Damaged'),
      'lost': Option('Lost'),
    },
  );

  static final status = Property.choice(
    'status',
    title: 'Status',
    required: true,
    layout: ChoiceLayout.dropdown,
    defaultsTo: const DefaultValue('available'),
    options: const {
      'available': Option('Available'),
      'issued': Option('Issued'),
      'reserved': Option('Reserved'),
      'maintenance': Option('Maintenance'),
      'retired': Option('Retired'),
    },
  );

  static final acquiredOn = Property.date(
    'acquired_on',
    title: 'Acquired On',
    checks: const [WithinDaysOfToday(future: 0)],
  ).also(format: Format.date('dd-MM-yyyy'));

  static final replacementPrice = Property.wholeNumber(
    'replacement_price',
    title: 'Replacement Price (Rs)',
    required: true,
    atLeast: 0,
    atMost: 100000,
    defaultsTo: const DefaultValue(500),
  );
}

final bookCopyEntity = Entity(
  name: 'book_copy',
  title: 'Book Copy',
  nature: EntityNature.thing,
  history: const History.versions(),
  db: const EntityDb(tableName: 'book_copy_master'),
  ui: const EntityUI(display: RecordDisplay(title: 'copy_code')),
  uniqueKeys: [
    UniqueKey([BookCopyProperties.code]),
    UniqueKey([BookCopyProperties.barcode]),
  ],
  facets: [
    IdentityFacet(
      properties: [
        BookCopyProperties.code,
        BookCopyProperties.bookId,
        BookCopyProperties.rackId,
        BookCopyProperties.barcode,
        BookCopyProperties.condition,
        BookCopyProperties.status,
        BookCopyProperties.acquiredOn,
        BookCopyProperties.replacementPrice,
      ],
      relationships: [BookCopyProperties.book, BookCopyProperties.rack],
    ),
  ],
);

final booksModule = Module(
  name: 'books',
  title: 'Books',
  entities: [bookEntity, bookCopyEntity],
  dependencies: const [CategoryRefs.module, LocationRefs.module],
  exports: const [
    EntityExport(entity: BookRefs.book),
    EntityExport(entity: BookRefs.bookCopy),
  ],
);
