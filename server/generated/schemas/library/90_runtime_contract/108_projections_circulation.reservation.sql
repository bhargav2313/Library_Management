-- GENERATED from library blueprint by vyuh_blueprint. Do not edit.

INSERT INTO library_runtime.entity_projections (revision_id, module, entity, projection, kind, shape, facets, actions, metadata) VALUES ('library:1.0.0#0b3e5a6f0342e5e4', 'circulation', 'reservation', 'list', 'list', 'flat', '[{"facet":"system","projection":"list","fields":[{"facet":"system","statePath":"system.id","flatName":"id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"system.properties.id"}},{"facet":"system","statePath":"system.version","flatName":"version","type":"bigint","filterable":true,"sortable":true,"searchable":false,"groupable":false,"hidden":false,"metadata":{"source_path":"system.properties.version"}}]},{"facet":"identity","projection":"list","fields":[{"facet":"identity","statePath":"identity.reservation_code","flatName":"reservation_code","type":"text","filterable":true,"sortable":true,"searchable":true,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.reservation_code"}},{"facet":"identity","statePath":"identity.book_id","flatName":"book_id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.book_id"}},{"facet":"identity","statePath":"identity.member_id","flatName":"member_id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.member_id"}},{"facet":"identity","statePath":"identity.reserved_on","flatName":"reserved_on","type":"date","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.reserved_on"}},{"facet":"identity","statePath":"identity.pickup_deadline","flatName":"pickup_deadline","type":"date","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.pickup_deadline"}},{"facet":"identity","statePath":"identity.status","flatName":"status","type":"text","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.status"}}]}]'::jsonb, '[]'::jsonb, '{}'::jsonb) ON CONFLICT (revision_id, module, entity, projection) DO NOTHING;

INSERT INTO library_runtime.entity_projections (revision_id, module, entity, projection, kind, shape, facets, actions, metadata) VALUES ('library:1.0.0#0b3e5a6f0342e5e4', 'circulation', 'reservation', 'summary', 'summary', 'flat', '[{"facet":"system","projection":"summary","fields":[{"facet":"system","statePath":"system.id","flatName":"id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"system.properties.id"}},{"facet":"system","statePath":"system.version","flatName":"version","type":"bigint","filterable":true,"sortable":true,"searchable":false,"groupable":false,"hidden":false,"metadata":{"source_path":"system.properties.version"}}]},{"facet":"identity","projection":"summary","fields":[{"facet":"identity","statePath":"identity.reservation_code","flatName":"reservation_code","type":"text","filterable":true,"sortable":true,"searchable":true,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.reservation_code"}},{"facet":"identity","statePath":"identity.book_id","flatName":"book_id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.book_id"}},{"facet":"identity","statePath":"identity.member_id","flatName":"member_id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.member_id"}}]}]'::jsonb, '[]'::jsonb, '{}'::jsonb) ON CONFLICT (revision_id, module, entity, projection) DO NOTHING;

INSERT INTO library_runtime.entity_projections (revision_id, module, entity, projection, kind, shape, facets, actions, metadata) VALUES ('library:1.0.0#0b3e5a6f0342e5e4', 'circulation', 'reservation', 'detail', 'detail', 'nested', '[{"facet":"system","projection":"detail","fields":[{"facet":"system","statePath":"system.id","flatName":"id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"system.properties.id"}},{"facet":"system","statePath":"system.version","flatName":"version","type":"bigint","filterable":true,"sortable":true,"searchable":false,"groupable":false,"hidden":false,"metadata":{"source_path":"system.properties.version"}},{"facet":"system","statePath":"system.created_at","flatName":"created_at","type":"timestamp","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"system.properties.created_at"}},{"facet":"system","statePath":"system.updated_at","flatName":"updated_at","type":"timestamp","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"system.properties.updated_at"}},{"facet":"system","statePath":"system.archived_at","flatName":"archived_at","type":"timestamp","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"system.properties.archived_at"}},{"facet":"system","statePath":"system.created_by","flatName":"created_by","type":"text","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":true,"metadata":{"source_path":"system.properties.created_by"}},{"facet":"system","statePath":"system.updated_by","flatName":"updated_by","type":"text","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":true,"metadata":{"source_path":"system.properties.updated_by"}}]},{"facet":"identity","projection":"detail","fields":[{"facet":"identity","statePath":"identity.reservation_code","flatName":"reservation_code","type":"text","filterable":true,"sortable":true,"searchable":true,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.reservation_code"}},{"facet":"identity","statePath":"identity.book_id","flatName":"book_id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.book_id"}},{"facet":"identity","statePath":"identity.member_id","flatName":"member_id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.member_id"}},{"facet":"identity","statePath":"identity.reserved_on","flatName":"reserved_on","type":"date","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.reserved_on"}},{"facet":"identity","statePath":"identity.pickup_deadline","flatName":"pickup_deadline","type":"date","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.pickup_deadline"}},{"facet":"identity","statePath":"identity.status","flatName":"status","type":"text","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.status"}}]}]'::jsonb, '[]'::jsonb, '{}'::jsonb) ON CONFLICT (revision_id, module, entity, projection) DO NOTHING;

INSERT INTO library_runtime.entity_projections (revision_id, module, entity, projection, kind, shape, facets, actions, metadata) VALUES ('library:1.0.0#0b3e5a6f0342e5e4', 'circulation', 'reservation', 'reference', 'reference', 'flat', '[{"facet":"system","projection":"reference","fields":[{"facet":"system","statePath":"system.id","flatName":"id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"system.properties.id"}},{"facet":"system","statePath":"system.version","flatName":"version","type":"bigint","filterable":true,"sortable":true,"searchable":false,"groupable":false,"hidden":false,"metadata":{"source_path":"system.properties.version"}}]},{"facet":"identity","projection":"reference","fields":[{"facet":"identity","statePath":"identity.reservation_code","flatName":"reservation_code","type":"text","filterable":true,"sortable":true,"searchable":true,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.reservation_code"}},{"facet":"identity","statePath":"identity.book_id","flatName":"book_id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.book_id"}},{"facet":"identity","statePath":"identity.member_id","flatName":"member_id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.member_id"}},{"facet":"identity","statePath":"identity.reserved_on","flatName":"reserved_on","type":"date","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.reserved_on"}}]}]'::jsonb, '[]'::jsonb, '{}'::jsonb) ON CONFLICT (revision_id, module, entity, projection) DO NOTHING;

INSERT INTO library_runtime.entity_projections (revision_id, module, entity, projection, kind, shape, facets, actions, metadata) VALUES ('library:1.0.0#0b3e5a6f0342e5e4', 'circulation', 'reservation', 'picker', 'picker', 'flat', '[{"facet":"system","projection":"picker","fields":[{"facet":"system","statePath":"system.id","flatName":"id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"system.properties.id"}},{"facet":"system","statePath":"system.version","flatName":"version","type":"bigint","filterable":true,"sortable":true,"searchable":false,"groupable":false,"hidden":false,"metadata":{"source_path":"system.properties.version"}}]},{"facet":"identity","projection":"picker","fields":[{"facet":"identity","statePath":"identity.reservation_code","flatName":"reservation_code","type":"text","filterable":true,"sortable":true,"searchable":true,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.reservation_code"}},{"facet":"identity","statePath":"identity.book_id","flatName":"book_id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.book_id"}},{"facet":"identity","statePath":"identity.member_id","flatName":"member_id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.member_id"}},{"facet":"identity","statePath":"identity.reserved_on","flatName":"reserved_on","type":"date","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.reserved_on"}}]}]'::jsonb, '[]'::jsonb, '{}'::jsonb) ON CONFLICT (revision_id, module, entity, projection) DO NOTHING;

INSERT INTO library_runtime.projection_sources (revision_id, module, entity, projection, class_name, path, source, metadata) VALUES ('library:1.0.0#0b3e5a6f0342e5e4', 'circulation', 'reservation', 'list', 'ReservationListProjection', 'lib/generated/projections/reservation_list.dart', '// Generated projection DTO for circulation.reservation:list.
// Source of truth: BlueprintRuntimeArtifactCompiler.

final class ReservationListProjection {
  const ReservationListProjection({
    required this.id,
    required this.version,
    required this.reservationCode,
    required this.bookId,
    required this.memberId,
    required this.reservedOn,
    required this.pickupDeadline,
    required this.status,
  });

  final String id;
  final BigInt version;
  final String reservationCode;
  final String bookId;
  final String memberId;
  final DateTime reservedOn;
  final DateTime pickupDeadline;
  final String status;

  factory ReservationListProjection.fromJson(Map<String, Object?> json) {
    return ReservationListProjection(
      id: json[''id''] as String,
      version: BigInt.parse(json[''version''] as String),
      reservationCode: json[''reservation_code''] as String,
      bookId: json[''book_id''] as String,
      memberId: json[''member_id''] as String,
      reservedOn: DateTime.parse(json[''reserved_on''] as String),
      pickupDeadline: DateTime.parse(json[''pickup_deadline''] as String),
      status: json[''status''] as String,
    );
  }

  Map<String, Object?> toJson() => {
    ''id'': id,
    ''version'': version.toString(),
    ''reservation_code'': reservationCode,
    ''book_id'': bookId,
    ''member_id'': memberId,
    ''reserved_on'': reservedOn.toIso8601String(),
    ''pickup_deadline'': pickupDeadline.toIso8601String(),
    ''status'': status,
  };
}
', '{"qualified_projection":"circulation.reservation:list","shape":"flat","kind":"list"}'::jsonb) ON CONFLICT (revision_id, module, entity, projection, class_name) DO NOTHING;

INSERT INTO library_runtime.projection_sources (revision_id, module, entity, projection, class_name, path, source, metadata) VALUES ('library:1.0.0#0b3e5a6f0342e5e4', 'circulation', 'reservation', 'summary', 'ReservationSummaryProjection', 'lib/generated/projections/reservation_summary.dart', '// Generated projection DTO for circulation.reservation:summary.
// Source of truth: BlueprintRuntimeArtifactCompiler.

final class ReservationSummaryProjection {
  const ReservationSummaryProjection({
    required this.id,
    required this.version,
    required this.reservationCode,
    required this.bookId,
    required this.memberId,
  });

  final String id;
  final BigInt version;
  final String reservationCode;
  final String bookId;
  final String memberId;

  factory ReservationSummaryProjection.fromJson(Map<String, Object?> json) {
    return ReservationSummaryProjection(
      id: json[''id''] as String,
      version: BigInt.parse(json[''version''] as String),
      reservationCode: json[''reservation_code''] as String,
      bookId: json[''book_id''] as String,
      memberId: json[''member_id''] as String,
    );
  }

  Map<String, Object?> toJson() => {
    ''id'': id,
    ''version'': version.toString(),
    ''reservation_code'': reservationCode,
    ''book_id'': bookId,
    ''member_id'': memberId,
  };
}
', '{"qualified_projection":"circulation.reservation:summary","shape":"flat","kind":"summary"}'::jsonb) ON CONFLICT (revision_id, module, entity, projection, class_name) DO NOTHING;

INSERT INTO library_runtime.projection_sources (revision_id, module, entity, projection, class_name, path, source, metadata) VALUES ('library:1.0.0#0b3e5a6f0342e5e4', 'circulation', 'reservation', 'detail', 'ReservationDetailProjection', 'lib/generated/projections/reservation_detail.dart', '// Generated projection DTO for circulation.reservation:detail.
// Source of truth: BlueprintRuntimeArtifactCompiler.

final class ReservationDetailProjection {
  const ReservationDetailProjection({
    required this.id,
    required this.version,
    required this.createdAt,
    required this.updatedAt,
    required this.archivedAt,
    required this.createdBy,
    required this.updatedBy,
    required this.reservationCode,
    required this.bookId,
    required this.memberId,
    required this.reservedOn,
    required this.pickupDeadline,
    required this.status,
  });

  final String id;
  final BigInt version;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime archivedAt;
  final String createdBy;
  final String updatedBy;
  final String reservationCode;
  final String bookId;
  final String memberId;
  final DateTime reservedOn;
  final DateTime pickupDeadline;
  final String status;

  factory ReservationDetailProjection.fromJson(Map<String, Object?> json) {
    return ReservationDetailProjection(
      id: json[''id''] as String,
      version: BigInt.parse(json[''version''] as String),
      createdAt: DateTime.parse(json[''created_at''] as String),
      updatedAt: DateTime.parse(json[''updated_at''] as String),
      archivedAt: DateTime.parse(json[''archived_at''] as String),
      createdBy: json[''created_by''] as String,
      updatedBy: json[''updated_by''] as String,
      reservationCode: json[''reservation_code''] as String,
      bookId: json[''book_id''] as String,
      memberId: json[''member_id''] as String,
      reservedOn: DateTime.parse(json[''reserved_on''] as String),
      pickupDeadline: DateTime.parse(json[''pickup_deadline''] as String),
      status: json[''status''] as String,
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
    ''reservation_code'': reservationCode,
    ''book_id'': bookId,
    ''member_id'': memberId,
    ''reserved_on'': reservedOn.toIso8601String(),
    ''pickup_deadline'': pickupDeadline.toIso8601String(),
    ''status'': status,
  };
}
', '{"qualified_projection":"circulation.reservation:detail","shape":"nested","kind":"detail"}'::jsonb) ON CONFLICT (revision_id, module, entity, projection, class_name) DO NOTHING;

INSERT INTO library_runtime.projection_sources (revision_id, module, entity, projection, class_name, path, source, metadata) VALUES ('library:1.0.0#0b3e5a6f0342e5e4', 'circulation', 'reservation', 'reference', 'ReservationReferenceProjection', 'lib/generated/projections/reservation_reference.dart', '// Generated projection DTO for circulation.reservation:reference.
// Source of truth: BlueprintRuntimeArtifactCompiler.

final class ReservationReferenceProjection {
  const ReservationReferenceProjection({
    required this.id,
    required this.version,
    required this.reservationCode,
    required this.bookId,
    required this.memberId,
    required this.reservedOn,
  });

  final String id;
  final BigInt version;
  final String reservationCode;
  final String bookId;
  final String memberId;
  final DateTime reservedOn;

  factory ReservationReferenceProjection.fromJson(Map<String, Object?> json) {
    return ReservationReferenceProjection(
      id: json[''id''] as String,
      version: BigInt.parse(json[''version''] as String),
      reservationCode: json[''reservation_code''] as String,
      bookId: json[''book_id''] as String,
      memberId: json[''member_id''] as String,
      reservedOn: DateTime.parse(json[''reserved_on''] as String),
    );
  }

  Map<String, Object?> toJson() => {
    ''id'': id,
    ''version'': version.toString(),
    ''reservation_code'': reservationCode,
    ''book_id'': bookId,
    ''member_id'': memberId,
    ''reserved_on'': reservedOn.toIso8601String(),
  };
}
', '{"qualified_projection":"circulation.reservation:reference","shape":"flat","kind":"reference"}'::jsonb) ON CONFLICT (revision_id, module, entity, projection, class_name) DO NOTHING;

INSERT INTO library_runtime.projection_sources (revision_id, module, entity, projection, class_name, path, source, metadata) VALUES ('library:1.0.0#0b3e5a6f0342e5e4', 'circulation', 'reservation', 'picker', 'ReservationPickerProjection', 'lib/generated/projections/reservation_picker.dart', '// Generated projection DTO for circulation.reservation:picker.
// Source of truth: BlueprintRuntimeArtifactCompiler.

final class ReservationPickerProjection {
  const ReservationPickerProjection({
    required this.id,
    required this.version,
    required this.reservationCode,
    required this.bookId,
    required this.memberId,
    required this.reservedOn,
  });

  final String id;
  final BigInt version;
  final String reservationCode;
  final String bookId;
  final String memberId;
  final DateTime reservedOn;

  factory ReservationPickerProjection.fromJson(Map<String, Object?> json) {
    return ReservationPickerProjection(
      id: json[''id''] as String,
      version: BigInt.parse(json[''version''] as String),
      reservationCode: json[''reservation_code''] as String,
      bookId: json[''book_id''] as String,
      memberId: json[''member_id''] as String,
      reservedOn: DateTime.parse(json[''reserved_on''] as String),
    );
  }

  Map<String, Object?> toJson() => {
    ''id'': id,
    ''version'': version.toString(),
    ''reservation_code'': reservationCode,
    ''book_id'': bookId,
    ''member_id'': memberId,
    ''reserved_on'': reservedOn.toIso8601String(),
  };
}
', '{"qualified_projection":"circulation.reservation:picker","shape":"flat","kind":"picker"}'::jsonb) ON CONFLICT (revision_id, module, entity, projection, class_name) DO NOTHING;
