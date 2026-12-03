-- GENERATED from library blueprint by vyuh_blueprint. Do not edit.

INSERT INTO library_runtime.entity_projections (revision_id, module, entity, projection, kind, shape, facets, actions, metadata) VALUES ('library:1.0.0#0b3e5a6f0342e5e4', 'books', 'book_copy', 'list', 'list', 'flat', '[{"facet":"system","projection":"list","fields":[{"facet":"system","statePath":"system.id","flatName":"id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"system.properties.id"}},{"facet":"system","statePath":"system.version","flatName":"version","type":"bigint","filterable":true,"sortable":true,"searchable":false,"groupable":false,"hidden":false,"metadata":{"source_path":"system.properties.version"}}]},{"facet":"identity","projection":"list","fields":[{"facet":"identity","statePath":"identity.copy_code","flatName":"copy_code","type":"text","filterable":true,"sortable":true,"searchable":true,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.copy_code"}},{"facet":"identity","statePath":"identity.book_id","flatName":"book_id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.book_id"}},{"facet":"identity","statePath":"identity.rack_id","flatName":"rack_id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.rack_id"}},{"facet":"identity","statePath":"identity.barcode","flatName":"barcode","type":"text","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.barcode"}},{"facet":"identity","statePath":"identity.condition","flatName":"condition","type":"text","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.condition"}},{"facet":"identity","statePath":"identity.status","flatName":"status","type":"text","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.status"}},{"facet":"identity","statePath":"identity.acquired_on","flatName":"acquired_on","type":"date","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.acquired_on"}},{"facet":"identity","statePath":"identity.replacement_price","flatName":"replacement_price","type":"integer","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.replacement_price"}}]}]'::jsonb, '[]'::jsonb, '{}'::jsonb) ON CONFLICT (revision_id, module, entity, projection) DO NOTHING;

INSERT INTO library_runtime.entity_projections (revision_id, module, entity, projection, kind, shape, facets, actions, metadata) VALUES ('library:1.0.0#0b3e5a6f0342e5e4', 'books', 'book_copy', 'summary', 'summary', 'flat', '[{"facet":"system","projection":"summary","fields":[{"facet":"system","statePath":"system.id","flatName":"id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"system.properties.id"}},{"facet":"system","statePath":"system.version","flatName":"version","type":"bigint","filterable":true,"sortable":true,"searchable":false,"groupable":false,"hidden":false,"metadata":{"source_path":"system.properties.version"}}]},{"facet":"identity","projection":"summary","fields":[{"facet":"identity","statePath":"identity.copy_code","flatName":"copy_code","type":"text","filterable":true,"sortable":true,"searchable":true,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.copy_code"}},{"facet":"identity","statePath":"identity.book_id","flatName":"book_id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.book_id"}},{"facet":"identity","statePath":"identity.rack_id","flatName":"rack_id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.rack_id"}}]}]'::jsonb, '[]'::jsonb, '{}'::jsonb) ON CONFLICT (revision_id, module, entity, projection) DO NOTHING;

INSERT INTO library_runtime.entity_projections (revision_id, module, entity, projection, kind, shape, facets, actions, metadata) VALUES ('library:1.0.0#0b3e5a6f0342e5e4', 'books', 'book_copy', 'detail', 'detail', 'nested', '[{"facet":"system","projection":"detail","fields":[{"facet":"system","statePath":"system.id","flatName":"id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"system.properties.id"}},{"facet":"system","statePath":"system.version","flatName":"version","type":"bigint","filterable":true,"sortable":true,"searchable":false,"groupable":false,"hidden":false,"metadata":{"source_path":"system.properties.version"}},{"facet":"system","statePath":"system.created_at","flatName":"created_at","type":"timestamp","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"system.properties.created_at"}},{"facet":"system","statePath":"system.updated_at","flatName":"updated_at","type":"timestamp","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"system.properties.updated_at"}},{"facet":"system","statePath":"system.archived_at","flatName":"archived_at","type":"timestamp","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"system.properties.archived_at"}},{"facet":"system","statePath":"system.created_by","flatName":"created_by","type":"text","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":true,"metadata":{"source_path":"system.properties.created_by"}},{"facet":"system","statePath":"system.updated_by","flatName":"updated_by","type":"text","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":true,"metadata":{"source_path":"system.properties.updated_by"}}]},{"facet":"identity","projection":"detail","fields":[{"facet":"identity","statePath":"identity.copy_code","flatName":"copy_code","type":"text","filterable":true,"sortable":true,"searchable":true,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.copy_code"}},{"facet":"identity","statePath":"identity.book_id","flatName":"book_id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.book_id"}},{"facet":"identity","statePath":"identity.rack_id","flatName":"rack_id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.rack_id"}},{"facet":"identity","statePath":"identity.barcode","flatName":"barcode","type":"text","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.barcode"}},{"facet":"identity","statePath":"identity.condition","flatName":"condition","type":"text","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.condition"}},{"facet":"identity","statePath":"identity.status","flatName":"status","type":"text","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.status"}},{"facet":"identity","statePath":"identity.acquired_on","flatName":"acquired_on","type":"date","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.acquired_on"}},{"facet":"identity","statePath":"identity.replacement_price","flatName":"replacement_price","type":"integer","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.replacement_price"}}]}]'::jsonb, '[]'::jsonb, '{}'::jsonb) ON CONFLICT (revision_id, module, entity, projection) DO NOTHING;

INSERT INTO library_runtime.entity_projections (revision_id, module, entity, projection, kind, shape, facets, actions, metadata) VALUES ('library:1.0.0#0b3e5a6f0342e5e4', 'books', 'book_copy', 'reference', 'reference', 'flat', '[{"facet":"system","projection":"reference","fields":[{"facet":"system","statePath":"system.id","flatName":"id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"system.properties.id"}},{"facet":"system","statePath":"system.version","flatName":"version","type":"bigint","filterable":true,"sortable":true,"searchable":false,"groupable":false,"hidden":false,"metadata":{"source_path":"system.properties.version"}}]},{"facet":"identity","projection":"reference","fields":[{"facet":"identity","statePath":"identity.copy_code","flatName":"copy_code","type":"text","filterable":true,"sortable":true,"searchable":true,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.copy_code"}},{"facet":"identity","statePath":"identity.book_id","flatName":"book_id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.book_id"}},{"facet":"identity","statePath":"identity.rack_id","flatName":"rack_id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.rack_id"}},{"facet":"identity","statePath":"identity.barcode","flatName":"barcode","type":"text","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.barcode"}}]}]'::jsonb, '[]'::jsonb, '{}'::jsonb) ON CONFLICT (revision_id, module, entity, projection) DO NOTHING;

INSERT INTO library_runtime.entity_projections (revision_id, module, entity, projection, kind, shape, facets, actions, metadata) VALUES ('library:1.0.0#0b3e5a6f0342e5e4', 'books', 'book_copy', 'picker', 'picker', 'flat', '[{"facet":"system","projection":"picker","fields":[{"facet":"system","statePath":"system.id","flatName":"id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"system.properties.id"}},{"facet":"system","statePath":"system.version","flatName":"version","type":"bigint","filterable":true,"sortable":true,"searchable":false,"groupable":false,"hidden":false,"metadata":{"source_path":"system.properties.version"}}]},{"facet":"identity","projection":"picker","fields":[{"facet":"identity","statePath":"identity.copy_code","flatName":"copy_code","type":"text","filterable":true,"sortable":true,"searchable":true,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.copy_code"}},{"facet":"identity","statePath":"identity.book_id","flatName":"book_id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.book_id"}},{"facet":"identity","statePath":"identity.rack_id","flatName":"rack_id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.rack_id"}},{"facet":"identity","statePath":"identity.barcode","flatName":"barcode","type":"text","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.barcode"}}]}]'::jsonb, '[]'::jsonb, '{}'::jsonb) ON CONFLICT (revision_id, module, entity, projection) DO NOTHING;

INSERT INTO library_runtime.projection_sources (revision_id, module, entity, projection, class_name, path, source, metadata) VALUES ('library:1.0.0#0b3e5a6f0342e5e4', 'books', 'book_copy', 'list', 'BookCopyListProjection', 'lib/generated/projections/book_copy_list.dart', '// Generated projection DTO for books.book_copy:list.
// Source of truth: BlueprintRuntimeArtifactCompiler.

final class BookCopyListProjection {
  const BookCopyListProjection({
    required this.id,
    required this.version,
    required this.copyCode,
    required this.bookId,
    required this.rackId,
    required this.barcode,
    required this.condition,
    required this.status,
    required this.acquiredOn,
    required this.replacementPrice,
  });

  final String id;
  final BigInt version;
  final String copyCode;
  final String bookId;
  final String rackId;
  final String barcode;
  final String condition;
  final String status;
  final DateTime acquiredOn;
  final int replacementPrice;

  factory BookCopyListProjection.fromJson(Map<String, Object?> json) {
    return BookCopyListProjection(
      id: json[''id''] as String,
      version: BigInt.parse(json[''version''] as String),
      copyCode: json[''copy_code''] as String,
      bookId: json[''book_id''] as String,
      rackId: json[''rack_id''] as String,
      barcode: json[''barcode''] as String,
      condition: json[''condition''] as String,
      status: json[''status''] as String,
      acquiredOn: DateTime.parse(json[''acquired_on''] as String),
      replacementPrice: json[''replacement_price''] as int,
    );
  }

  Map<String, Object?> toJson() => {
    ''id'': id,
    ''version'': version.toString(),
    ''copy_code'': copyCode,
    ''book_id'': bookId,
    ''rack_id'': rackId,
    ''barcode'': barcode,
    ''condition'': condition,
    ''status'': status,
    ''acquired_on'': acquiredOn.toIso8601String(),
    ''replacement_price'': replacementPrice,
  };
}
', '{"qualified_projection":"books.book_copy:list","shape":"flat","kind":"list"}'::jsonb) ON CONFLICT (revision_id, module, entity, projection, class_name) DO NOTHING;

INSERT INTO library_runtime.projection_sources (revision_id, module, entity, projection, class_name, path, source, metadata) VALUES ('library:1.0.0#0b3e5a6f0342e5e4', 'books', 'book_copy', 'summary', 'BookCopySummaryProjection', 'lib/generated/projections/book_copy_summary.dart', '// Generated projection DTO for books.book_copy:summary.
// Source of truth: BlueprintRuntimeArtifactCompiler.

final class BookCopySummaryProjection {
  const BookCopySummaryProjection({
    required this.id,
    required this.version,
    required this.copyCode,
    required this.bookId,
    required this.rackId,
  });

  final String id;
  final BigInt version;
  final String copyCode;
  final String bookId;
  final String rackId;

  factory BookCopySummaryProjection.fromJson(Map<String, Object?> json) {
    return BookCopySummaryProjection(
      id: json[''id''] as String,
      version: BigInt.parse(json[''version''] as String),
      copyCode: json[''copy_code''] as String,
      bookId: json[''book_id''] as String,
      rackId: json[''rack_id''] as String,
    );
  }

  Map<String, Object?> toJson() => {
    ''id'': id,
    ''version'': version.toString(),
    ''copy_code'': copyCode,
    ''book_id'': bookId,
    ''rack_id'': rackId,
  };
}
', '{"qualified_projection":"books.book_copy:summary","shape":"flat","kind":"summary"}'::jsonb) ON CONFLICT (revision_id, module, entity, projection, class_name) DO NOTHING;

INSERT INTO library_runtime.projection_sources (revision_id, module, entity, projection, class_name, path, source, metadata) VALUES ('library:1.0.0#0b3e5a6f0342e5e4', 'books', 'book_copy', 'detail', 'BookCopyDetailProjection', 'lib/generated/projections/book_copy_detail.dart', '// Generated projection DTO for books.book_copy:detail.
// Source of truth: BlueprintRuntimeArtifactCompiler.

final class BookCopyDetailProjection {
  const BookCopyDetailProjection({
    required this.id,
    required this.version,
    required this.createdAt,
    required this.updatedAt,
    required this.archivedAt,
    required this.createdBy,
    required this.updatedBy,
    required this.copyCode,
    required this.bookId,
    required this.rackId,
    required this.barcode,
    required this.condition,
    required this.status,
    required this.acquiredOn,
    required this.replacementPrice,
  });

  final String id;
  final BigInt version;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime archivedAt;
  final String createdBy;
  final String updatedBy;
  final String copyCode;
  final String bookId;
  final String rackId;
  final String barcode;
  final String condition;
  final String status;
  final DateTime acquiredOn;
  final int replacementPrice;

  factory BookCopyDetailProjection.fromJson(Map<String, Object?> json) {
    return BookCopyDetailProjection(
      id: json[''id''] as String,
      version: BigInt.parse(json[''version''] as String),
      createdAt: DateTime.parse(json[''created_at''] as String),
      updatedAt: DateTime.parse(json[''updated_at''] as String),
      archivedAt: DateTime.parse(json[''archived_at''] as String),
      createdBy: json[''created_by''] as String,
      updatedBy: json[''updated_by''] as String,
      copyCode: json[''copy_code''] as String,
      bookId: json[''book_id''] as String,
      rackId: json[''rack_id''] as String,
      barcode: json[''barcode''] as String,
      condition: json[''condition''] as String,
      status: json[''status''] as String,
      acquiredOn: DateTime.parse(json[''acquired_on''] as String),
      replacementPrice: json[''replacement_price''] as int,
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
    ''copy_code'': copyCode,
    ''book_id'': bookId,
    ''rack_id'': rackId,
    ''barcode'': barcode,
    ''condition'': condition,
    ''status'': status,
    ''acquired_on'': acquiredOn.toIso8601String(),
    ''replacement_price'': replacementPrice,
  };
}
', '{"qualified_projection":"books.book_copy:detail","shape":"nested","kind":"detail"}'::jsonb) ON CONFLICT (revision_id, module, entity, projection, class_name) DO NOTHING;

INSERT INTO library_runtime.projection_sources (revision_id, module, entity, projection, class_name, path, source, metadata) VALUES ('library:1.0.0#0b3e5a6f0342e5e4', 'books', 'book_copy', 'reference', 'BookCopyReferenceProjection', 'lib/generated/projections/book_copy_reference.dart', '// Generated projection DTO for books.book_copy:reference.
// Source of truth: BlueprintRuntimeArtifactCompiler.

final class BookCopyReferenceProjection {
  const BookCopyReferenceProjection({
    required this.id,
    required this.version,
    required this.copyCode,
    required this.bookId,
    required this.rackId,
    required this.barcode,
  });

  final String id;
  final BigInt version;
  final String copyCode;
  final String bookId;
  final String rackId;
  final String barcode;

  factory BookCopyReferenceProjection.fromJson(Map<String, Object?> json) {
    return BookCopyReferenceProjection(
      id: json[''id''] as String,
      version: BigInt.parse(json[''version''] as String),
      copyCode: json[''copy_code''] as String,
      bookId: json[''book_id''] as String,
      rackId: json[''rack_id''] as String,
      barcode: json[''barcode''] as String,
    );
  }

  Map<String, Object?> toJson() => {
    ''id'': id,
    ''version'': version.toString(),
    ''copy_code'': copyCode,
    ''book_id'': bookId,
    ''rack_id'': rackId,
    ''barcode'': barcode,
  };
}
', '{"qualified_projection":"books.book_copy:reference","shape":"flat","kind":"reference"}'::jsonb) ON CONFLICT (revision_id, module, entity, projection, class_name) DO NOTHING;

INSERT INTO library_runtime.projection_sources (revision_id, module, entity, projection, class_name, path, source, metadata) VALUES ('library:1.0.0#0b3e5a6f0342e5e4', 'books', 'book_copy', 'picker', 'BookCopyPickerProjection', 'lib/generated/projections/book_copy_picker.dart', '// Generated projection DTO for books.book_copy:picker.
// Source of truth: BlueprintRuntimeArtifactCompiler.

final class BookCopyPickerProjection {
  const BookCopyPickerProjection({
    required this.id,
    required this.version,
    required this.copyCode,
    required this.bookId,
    required this.rackId,
    required this.barcode,
  });

  final String id;
  final BigInt version;
  final String copyCode;
  final String bookId;
  final String rackId;
  final String barcode;

  factory BookCopyPickerProjection.fromJson(Map<String, Object?> json) {
    return BookCopyPickerProjection(
      id: json[''id''] as String,
      version: BigInt.parse(json[''version''] as String),
      copyCode: json[''copy_code''] as String,
      bookId: json[''book_id''] as String,
      rackId: json[''rack_id''] as String,
      barcode: json[''barcode''] as String,
    );
  }

  Map<String, Object?> toJson() => {
    ''id'': id,
    ''version'': version.toString(),
    ''copy_code'': copyCode,
    ''book_id'': bookId,
    ''rack_id'': rackId,
    ''barcode'': barcode,
  };
}
', '{"qualified_projection":"books.book_copy:picker","shape":"flat","kind":"picker"}'::jsonb) ON CONFLICT (revision_id, module, entity, projection, class_name) DO NOTHING;
