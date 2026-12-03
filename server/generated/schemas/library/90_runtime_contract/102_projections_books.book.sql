-- GENERATED from library blueprint by vyuh_blueprint. Do not edit.

INSERT INTO library_runtime.entity_projections (revision_id, module, entity, projection, kind, shape, facets, actions, metadata) VALUES ('library:1.0.0#0b3e5a6f0342e5e4', 'books', 'book', 'list', 'list', 'flat', '[{"facet":"system","projection":"list","fields":[{"facet":"system","statePath":"system.id","flatName":"id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"system.properties.id"}},{"facet":"system","statePath":"system.version","flatName":"version","type":"bigint","filterable":true,"sortable":true,"searchable":false,"groupable":false,"hidden":false,"metadata":{"source_path":"system.properties.version"}}]},{"facet":"identity","projection":"list","fields":[{"facet":"identity","statePath":"identity.book_code","flatName":"book_code","type":"text","filterable":true,"sortable":true,"searchable":true,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.book_code"}},{"facet":"identity","statePath":"identity.book_name","flatName":"book_name","type":"text","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.book_name"}},{"facet":"identity","statePath":"identity.category_id","flatName":"category_id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.category_id"}},{"facet":"identity","statePath":"identity.author","flatName":"author","type":"text","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.author"}},{"facet":"identity","statePath":"identity.isbn","flatName":"isbn","type":"text","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.isbn"}},{"facet":"identity","statePath":"identity.publisher","flatName":"publisher","type":"text","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.publisher"}},{"facet":"identity","statePath":"identity.publication_year","flatName":"publication_year","type":"integer","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.publication_year"}}]}]'::jsonb, '[]'::jsonb, '{}'::jsonb) ON CONFLICT (revision_id, module, entity, projection) DO NOTHING;

INSERT INTO library_runtime.entity_projections (revision_id, module, entity, projection, kind, shape, facets, actions, metadata) VALUES ('library:1.0.0#0b3e5a6f0342e5e4', 'books', 'book', 'summary', 'summary', 'flat', '[{"facet":"system","projection":"summary","fields":[{"facet":"system","statePath":"system.id","flatName":"id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"system.properties.id"}},{"facet":"system","statePath":"system.version","flatName":"version","type":"bigint","filterable":true,"sortable":true,"searchable":false,"groupable":false,"hidden":false,"metadata":{"source_path":"system.properties.version"}}]},{"facet":"identity","projection":"summary","fields":[{"facet":"identity","statePath":"identity.book_code","flatName":"book_code","type":"text","filterable":true,"sortable":true,"searchable":true,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.book_code"}},{"facet":"identity","statePath":"identity.book_name","flatName":"book_name","type":"text","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.book_name"}},{"facet":"identity","statePath":"identity.category_id","flatName":"category_id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.category_id"}}]}]'::jsonb, '[]'::jsonb, '{}'::jsonb) ON CONFLICT (revision_id, module, entity, projection) DO NOTHING;

INSERT INTO library_runtime.entity_projections (revision_id, module, entity, projection, kind, shape, facets, actions, metadata) VALUES ('library:1.0.0#0b3e5a6f0342e5e4', 'books', 'book', 'detail', 'detail', 'nested', '[{"facet":"system","projection":"detail","fields":[{"facet":"system","statePath":"system.id","flatName":"id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"system.properties.id"}},{"facet":"system","statePath":"system.version","flatName":"version","type":"bigint","filterable":true,"sortable":true,"searchable":false,"groupable":false,"hidden":false,"metadata":{"source_path":"system.properties.version"}},{"facet":"system","statePath":"system.created_at","flatName":"created_at","type":"timestamp","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"system.properties.created_at"}},{"facet":"system","statePath":"system.updated_at","flatName":"updated_at","type":"timestamp","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"system.properties.updated_at"}},{"facet":"system","statePath":"system.archived_at","flatName":"archived_at","type":"timestamp","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"system.properties.archived_at"}},{"facet":"system","statePath":"system.created_by","flatName":"created_by","type":"text","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":true,"metadata":{"source_path":"system.properties.created_by"}},{"facet":"system","statePath":"system.updated_by","flatName":"updated_by","type":"text","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":true,"metadata":{"source_path":"system.properties.updated_by"}}]},{"facet":"identity","projection":"detail","fields":[{"facet":"identity","statePath":"identity.book_code","flatName":"book_code","type":"text","filterable":true,"sortable":true,"searchable":true,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.book_code"}},{"facet":"identity","statePath":"identity.book_name","flatName":"book_name","type":"text","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.book_name"}},{"facet":"identity","statePath":"identity.category_id","flatName":"category_id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.category_id"}},{"facet":"identity","statePath":"identity.author","flatName":"author","type":"text","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.author"}},{"facet":"identity","statePath":"identity.isbn","flatName":"isbn","type":"text","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.isbn"}},{"facet":"identity","statePath":"identity.publisher","flatName":"publisher","type":"text","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.publisher"}},{"facet":"identity","statePath":"identity.publication_year","flatName":"publication_year","type":"integer","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.publication_year"}}]}]'::jsonb, '[]'::jsonb, '{}'::jsonb) ON CONFLICT (revision_id, module, entity, projection) DO NOTHING;

INSERT INTO library_runtime.entity_projections (revision_id, module, entity, projection, kind, shape, facets, actions, metadata) VALUES ('library:1.0.0#0b3e5a6f0342e5e4', 'books', 'book', 'reference', 'reference', 'flat', '[{"facet":"system","projection":"reference","fields":[{"facet":"system","statePath":"system.id","flatName":"id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"system.properties.id"}},{"facet":"system","statePath":"system.version","flatName":"version","type":"bigint","filterable":true,"sortable":true,"searchable":false,"groupable":false,"hidden":false,"metadata":{"source_path":"system.properties.version"}}]},{"facet":"identity","projection":"reference","fields":[{"facet":"identity","statePath":"identity.book_code","flatName":"book_code","type":"text","filterable":true,"sortable":true,"searchable":true,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.book_code"}},{"facet":"identity","statePath":"identity.book_name","flatName":"book_name","type":"text","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.book_name"}},{"facet":"identity","statePath":"identity.category_id","flatName":"category_id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.category_id"}},{"facet":"identity","statePath":"identity.author","flatName":"author","type":"text","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.author"}}]}]'::jsonb, '[]'::jsonb, '{}'::jsonb) ON CONFLICT (revision_id, module, entity, projection) DO NOTHING;

INSERT INTO library_runtime.entity_projections (revision_id, module, entity, projection, kind, shape, facets, actions, metadata) VALUES ('library:1.0.0#0b3e5a6f0342e5e4', 'books', 'book', 'picker', 'picker', 'flat', '[{"facet":"system","projection":"picker","fields":[{"facet":"system","statePath":"system.id","flatName":"id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"system.properties.id"}},{"facet":"system","statePath":"system.version","flatName":"version","type":"bigint","filterable":true,"sortable":true,"searchable":false,"groupable":false,"hidden":false,"metadata":{"source_path":"system.properties.version"}}]},{"facet":"identity","projection":"picker","fields":[{"facet":"identity","statePath":"identity.book_code","flatName":"book_code","type":"text","filterable":true,"sortable":true,"searchable":true,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.book_code"}},{"facet":"identity","statePath":"identity.book_name","flatName":"book_name","type":"text","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.book_name"}},{"facet":"identity","statePath":"identity.category_id","flatName":"category_id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.category_id"}},{"facet":"identity","statePath":"identity.author","flatName":"author","type":"text","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.author"}}]}]'::jsonb, '[]'::jsonb, '{}'::jsonb) ON CONFLICT (revision_id, module, entity, projection) DO NOTHING;

INSERT INTO library_runtime.projection_sources (revision_id, module, entity, projection, class_name, path, source, metadata) VALUES ('library:1.0.0#0b3e5a6f0342e5e4', 'books', 'book', 'list', 'BookListProjection', 'lib/generated/projections/book_list.dart', '// Generated projection DTO for books.book:list.
// Source of truth: BlueprintRuntimeArtifactCompiler.

final class BookListProjection {
  const BookListProjection({
    required this.id,
    required this.version,
    required this.bookCode,
    required this.bookName,
    required this.categoryId,
    required this.author,
    required this.isbn,
    required this.publisher,
    required this.publicationYear,
  });

  final String id;
  final BigInt version;
  final String bookCode;
  final String bookName;
  final String categoryId;
  final String author;
  final String isbn;
  final String publisher;
  final int publicationYear;

  factory BookListProjection.fromJson(Map<String, Object?> json) {
    return BookListProjection(
      id: json[''id''] as String,
      version: BigInt.parse(json[''version''] as String),
      bookCode: json[''book_code''] as String,
      bookName: json[''book_name''] as String,
      categoryId: json[''category_id''] as String,
      author: json[''author''] as String,
      isbn: json[''isbn''] as String,
      publisher: json[''publisher''] as String,
      publicationYear: json[''publication_year''] as int,
    );
  }

  Map<String, Object?> toJson() => {
    ''id'': id,
    ''version'': version.toString(),
    ''book_code'': bookCode,
    ''book_name'': bookName,
    ''category_id'': categoryId,
    ''author'': author,
    ''isbn'': isbn,
    ''publisher'': publisher,
    ''publication_year'': publicationYear,
  };
}
', '{"qualified_projection":"books.book:list","shape":"flat","kind":"list"}'::jsonb) ON CONFLICT (revision_id, module, entity, projection, class_name) DO NOTHING;

INSERT INTO library_runtime.projection_sources (revision_id, module, entity, projection, class_name, path, source, metadata) VALUES ('library:1.0.0#0b3e5a6f0342e5e4', 'books', 'book', 'summary', 'BookSummaryProjection', 'lib/generated/projections/book_summary.dart', '// Generated projection DTO for books.book:summary.
// Source of truth: BlueprintRuntimeArtifactCompiler.

final class BookSummaryProjection {
  const BookSummaryProjection({
    required this.id,
    required this.version,
    required this.bookCode,
    required this.bookName,
    required this.categoryId,
  });

  final String id;
  final BigInt version;
  final String bookCode;
  final String bookName;
  final String categoryId;

  factory BookSummaryProjection.fromJson(Map<String, Object?> json) {
    return BookSummaryProjection(
      id: json[''id''] as String,
      version: BigInt.parse(json[''version''] as String),
      bookCode: json[''book_code''] as String,
      bookName: json[''book_name''] as String,
      categoryId: json[''category_id''] as String,
    );
  }

  Map<String, Object?> toJson() => {
    ''id'': id,
    ''version'': version.toString(),
    ''book_code'': bookCode,
    ''book_name'': bookName,
    ''category_id'': categoryId,
  };
}
', '{"qualified_projection":"books.book:summary","shape":"flat","kind":"summary"}'::jsonb) ON CONFLICT (revision_id, module, entity, projection, class_name) DO NOTHING;

INSERT INTO library_runtime.projection_sources (revision_id, module, entity, projection, class_name, path, source, metadata) VALUES ('library:1.0.0#0b3e5a6f0342e5e4', 'books', 'book', 'detail', 'BookDetailProjection', 'lib/generated/projections/book_detail.dart', '// Generated projection DTO for books.book:detail.
// Source of truth: BlueprintRuntimeArtifactCompiler.

final class BookDetailProjection {
  const BookDetailProjection({
    required this.id,
    required this.version,
    required this.createdAt,
    required this.updatedAt,
    required this.archivedAt,
    required this.createdBy,
    required this.updatedBy,
    required this.bookCode,
    required this.bookName,
    required this.categoryId,
    required this.author,
    required this.isbn,
    required this.publisher,
    required this.publicationYear,
  });

  final String id;
  final BigInt version;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime archivedAt;
  final String createdBy;
  final String updatedBy;
  final String bookCode;
  final String bookName;
  final String categoryId;
  final String author;
  final String isbn;
  final String publisher;
  final int publicationYear;

  factory BookDetailProjection.fromJson(Map<String, Object?> json) {
    return BookDetailProjection(
      id: json[''id''] as String,
      version: BigInt.parse(json[''version''] as String),
      createdAt: DateTime.parse(json[''created_at''] as String),
      updatedAt: DateTime.parse(json[''updated_at''] as String),
      archivedAt: DateTime.parse(json[''archived_at''] as String),
      createdBy: json[''created_by''] as String,
      updatedBy: json[''updated_by''] as String,
      bookCode: json[''book_code''] as String,
      bookName: json[''book_name''] as String,
      categoryId: json[''category_id''] as String,
      author: json[''author''] as String,
      isbn: json[''isbn''] as String,
      publisher: json[''publisher''] as String,
      publicationYear: json[''publication_year''] as int,
    );
  }

  Map<String, Object?> toJson() => {
    ''id'': id,
    ''version'': version.toString(),
    ''created_at'': createdAt.toIso8601String(),
    ''updated_at'': updatedAt.toIso8601String(),
    ''archived_at'': archivedAt.toIso8601String(),
    ''created_by'': createdBy,
    ''updated_by'': updatedBy,
    ''book_code'': bookCode,
    ''book_name'': bookName,
    ''category_id'': categoryId,
    ''author'': author,
    ''isbn'': isbn,
    ''publisher'': publisher,
    ''publication_year'': publicationYear,
  };
}
', '{"qualified_projection":"books.book:detail","shape":"nested","kind":"detail"}'::jsonb) ON CONFLICT (revision_id, module, entity, projection, class_name) DO NOTHING;

INSERT INTO library_runtime.projection_sources (revision_id, module, entity, projection, class_name, path, source, metadata) VALUES ('library:1.0.0#0b3e5a6f0342e5e4', 'books', 'book', 'reference', 'BookReferenceProjection', 'lib/generated/projections/book_reference.dart', '// Generated projection DTO for books.book:reference.
// Source of truth: BlueprintRuntimeArtifactCompiler.

final class BookReferenceProjection {
  const BookReferenceProjection({
    required this.id,
    required this.version,
    required this.bookCode,
    required this.bookName,
    required this.categoryId,
    required this.author,
  });

  final String id;
  final BigInt version;
  final String bookCode;
  final String bookName;
  final String categoryId;
  final String author;

  factory BookReferenceProjection.fromJson(Map<String, Object?> json) {
    return BookReferenceProjection(
      id: json[''id''] as String,
      version: BigInt.parse(json[''version''] as String),
      bookCode: json[''book_code''] as String,
      bookName: json[''book_name''] as String,
      categoryId: json[''category_id''] as String,
      author: json[''author''] as String,
    );
  }

  Map<String, Object?> toJson() => {
    ''id'': id,
    ''version'': version.toString(),
    ''book_code'': bookCode,
    ''book_name'': bookName,
    ''category_id'': categoryId,
    ''author'': author,
  };
}
', '{"qualified_projection":"books.book:reference","shape":"flat","kind":"reference"}'::jsonb) ON CONFLICT (revision_id, module, entity, projection, class_name) DO NOTHING;

INSERT INTO library_runtime.projection_sources (revision_id, module, entity, projection, class_name, path, source, metadata) VALUES ('library:1.0.0#0b3e5a6f0342e5e4', 'books', 'book', 'picker', 'BookPickerProjection', 'lib/generated/projections/book_picker.dart', '// Generated projection DTO for books.book:picker.
// Source of truth: BlueprintRuntimeArtifactCompiler.

final class BookPickerProjection {
  const BookPickerProjection({
    required this.id,
    required this.version,
    required this.bookCode,
    required this.bookName,
    required this.categoryId,
    required this.author,
  });

  final String id;
  final BigInt version;
  final String bookCode;
  final String bookName;
  final String categoryId;
  final String author;

  factory BookPickerProjection.fromJson(Map<String, Object?> json) {
    return BookPickerProjection(
      id: json[''id''] as String,
      version: BigInt.parse(json[''version''] as String),
      bookCode: json[''book_code''] as String,
      bookName: json[''book_name''] as String,
      categoryId: json[''category_id''] as String,
      author: json[''author''] as String,
    );
  }

  Map<String, Object?> toJson() => {
    ''id'': id,
    ''version'': version.toString(),
    ''book_code'': bookCode,
    ''book_name'': bookName,
    ''category_id'': categoryId,
    ''author'': author,
  };
}
', '{"qualified_projection":"books.book:picker","shape":"flat","kind":"picker"}'::jsonb) ON CONFLICT (revision_id, module, entity, projection, class_name) DO NOTHING;
