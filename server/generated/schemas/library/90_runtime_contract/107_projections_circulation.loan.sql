-- GENERATED from library blueprint by vyuh_blueprint. Do not edit.

INSERT INTO library_runtime.entity_projections (revision_id, module, entity, projection, kind, shape, facets, actions, metadata) VALUES ('library:1.0.0#0b3e5a6f0342e5e4', 'circulation', 'loan', 'list', 'list', 'flat', '[{"facet":"system","projection":"list","fields":[{"facet":"system","statePath":"system.id","flatName":"id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"system.properties.id"}},{"facet":"system","statePath":"system.version","flatName":"version","type":"bigint","filterable":true,"sortable":true,"searchable":false,"groupable":false,"hidden":false,"metadata":{"source_path":"system.properties.version"}}]},{"facet":"identity","projection":"list","fields":[{"facet":"identity","statePath":"identity.loan_code","flatName":"loan_code","type":"text","filterable":true,"sortable":true,"searchable":true,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.loan_code"}},{"facet":"identity","statePath":"identity.copy_id","flatName":"copy_id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.copy_id"}},{"facet":"identity","statePath":"identity.member_id","flatName":"member_id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.member_id"}},{"facet":"identity","statePath":"identity.issued_on","flatName":"issued_on","type":"date","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.issued_on"}},{"facet":"identity","statePath":"identity.due_date","flatName":"due_date","type":"date","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.due_date"}},{"facet":"identity","statePath":"identity.returned_on","flatName":"returned_on","type":"date","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.returned_on"}},{"facet":"identity","statePath":"identity.renewal_count","flatName":"renewal_count","type":"integer","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.renewal_count"}},{"facet":"identity","statePath":"identity.status","flatName":"status","type":"text","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.status"}},{"facet":"identity","statePath":"identity.notes","flatName":"notes","type":"text","filterable":true,"sortable":true,"searchable":false,"groupable":false,"hidden":false,"metadata":{"source_path":"identity.properties.notes"}}]}]'::jsonb, '[]'::jsonb, '{}'::jsonb) ON CONFLICT (revision_id, module, entity, projection) DO NOTHING;

INSERT INTO library_runtime.entity_projections (revision_id, module, entity, projection, kind, shape, facets, actions, metadata) VALUES ('library:1.0.0#0b3e5a6f0342e5e4', 'circulation', 'loan', 'summary', 'summary', 'flat', '[{"facet":"system","projection":"summary","fields":[{"facet":"system","statePath":"system.id","flatName":"id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"system.properties.id"}},{"facet":"system","statePath":"system.version","flatName":"version","type":"bigint","filterable":true,"sortable":true,"searchable":false,"groupable":false,"hidden":false,"metadata":{"source_path":"system.properties.version"}}]},{"facet":"identity","projection":"summary","fields":[{"facet":"identity","statePath":"identity.loan_code","flatName":"loan_code","type":"text","filterable":true,"sortable":true,"searchable":true,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.loan_code"}},{"facet":"identity","statePath":"identity.copy_id","flatName":"copy_id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.copy_id"}},{"facet":"identity","statePath":"identity.member_id","flatName":"member_id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.member_id"}}]}]'::jsonb, '[]'::jsonb, '{}'::jsonb) ON CONFLICT (revision_id, module, entity, projection) DO NOTHING;

INSERT INTO library_runtime.entity_projections (revision_id, module, entity, projection, kind, shape, facets, actions, metadata) VALUES ('library:1.0.0#0b3e5a6f0342e5e4', 'circulation', 'loan', 'detail', 'detail', 'nested', '[{"facet":"system","projection":"detail","fields":[{"facet":"system","statePath":"system.id","flatName":"id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"system.properties.id"}},{"facet":"system","statePath":"system.version","flatName":"version","type":"bigint","filterable":true,"sortable":true,"searchable":false,"groupable":false,"hidden":false,"metadata":{"source_path":"system.properties.version"}},{"facet":"system","statePath":"system.created_at","flatName":"created_at","type":"timestamp","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"system.properties.created_at"}},{"facet":"system","statePath":"system.updated_at","flatName":"updated_at","type":"timestamp","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"system.properties.updated_at"}},{"facet":"system","statePath":"system.archived_at","flatName":"archived_at","type":"timestamp","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"system.properties.archived_at"}},{"facet":"system","statePath":"system.created_by","flatName":"created_by","type":"text","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":true,"metadata":{"source_path":"system.properties.created_by"}},{"facet":"system","statePath":"system.updated_by","flatName":"updated_by","type":"text","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":true,"metadata":{"source_path":"system.properties.updated_by"}}]},{"facet":"identity","projection":"detail","fields":[{"facet":"identity","statePath":"identity.loan_code","flatName":"loan_code","type":"text","filterable":true,"sortable":true,"searchable":true,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.loan_code"}},{"facet":"identity","statePath":"identity.copy_id","flatName":"copy_id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.copy_id"}},{"facet":"identity","statePath":"identity.member_id","flatName":"member_id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.member_id"}},{"facet":"identity","statePath":"identity.issued_on","flatName":"issued_on","type":"date","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.issued_on"}},{"facet":"identity","statePath":"identity.due_date","flatName":"due_date","type":"date","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.due_date"}},{"facet":"identity","statePath":"identity.returned_on","flatName":"returned_on","type":"date","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.returned_on"}},{"facet":"identity","statePath":"identity.renewal_count","flatName":"renewal_count","type":"integer","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.renewal_count"}},{"facet":"identity","statePath":"identity.status","flatName":"status","type":"text","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.status"}},{"facet":"identity","statePath":"identity.notes","flatName":"notes","type":"text","filterable":true,"sortable":true,"searchable":false,"groupable":false,"hidden":false,"metadata":{"source_path":"identity.properties.notes"}}]}]'::jsonb, '[]'::jsonb, '{}'::jsonb) ON CONFLICT (revision_id, module, entity, projection) DO NOTHING;

INSERT INTO library_runtime.entity_projections (revision_id, module, entity, projection, kind, shape, facets, actions, metadata) VALUES ('library:1.0.0#0b3e5a6f0342e5e4', 'circulation', 'loan', 'reference', 'reference', 'flat', '[{"facet":"system","projection":"reference","fields":[{"facet":"system","statePath":"system.id","flatName":"id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"system.properties.id"}},{"facet":"system","statePath":"system.version","flatName":"version","type":"bigint","filterable":true,"sortable":true,"searchable":false,"groupable":false,"hidden":false,"metadata":{"source_path":"system.properties.version"}}]},{"facet":"identity","projection":"reference","fields":[{"facet":"identity","statePath":"identity.loan_code","flatName":"loan_code","type":"text","filterable":true,"sortable":true,"searchable":true,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.loan_code"}},{"facet":"identity","statePath":"identity.copy_id","flatName":"copy_id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.copy_id"}},{"facet":"identity","statePath":"identity.member_id","flatName":"member_id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.member_id"}},{"facet":"identity","statePath":"identity.issued_on","flatName":"issued_on","type":"date","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.issued_on"}}]}]'::jsonb, '[]'::jsonb, '{}'::jsonb) ON CONFLICT (revision_id, module, entity, projection) DO NOTHING;

INSERT INTO library_runtime.entity_projections (revision_id, module, entity, projection, kind, shape, facets, actions, metadata) VALUES ('library:1.0.0#0b3e5a6f0342e5e4', 'circulation', 'loan', 'picker', 'picker', 'flat', '[{"facet":"system","projection":"picker","fields":[{"facet":"system","statePath":"system.id","flatName":"id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"system.properties.id"}},{"facet":"system","statePath":"system.version","flatName":"version","type":"bigint","filterable":true,"sortable":true,"searchable":false,"groupable":false,"hidden":false,"metadata":{"source_path":"system.properties.version"}}]},{"facet":"identity","projection":"picker","fields":[{"facet":"identity","statePath":"identity.loan_code","flatName":"loan_code","type":"text","filterable":true,"sortable":true,"searchable":true,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.loan_code"}},{"facet":"identity","statePath":"identity.copy_id","flatName":"copy_id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.copy_id"}},{"facet":"identity","statePath":"identity.member_id","flatName":"member_id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.member_id"}},{"facet":"identity","statePath":"identity.issued_on","flatName":"issued_on","type":"date","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.issued_on"}}]}]'::jsonb, '[]'::jsonb, '{}'::jsonb) ON CONFLICT (revision_id, module, entity, projection) DO NOTHING;

INSERT INTO library_runtime.projection_sources (revision_id, module, entity, projection, class_name, path, source, metadata) VALUES ('library:1.0.0#0b3e5a6f0342e5e4', 'circulation', 'loan', 'list', 'LoanListProjection', 'lib/generated/projections/loan_list.dart', '// Generated projection DTO for circulation.loan:list.
// Source of truth: BlueprintRuntimeArtifactCompiler.

final class LoanListProjection {
  const LoanListProjection({
    required this.id,
    required this.version,
    required this.loanCode,
    required this.copyId,
    required this.memberId,
    required this.issuedOn,
    required this.dueDate,
    required this.returnedOn,
    required this.renewalCount,
    required this.status,
    required this.notes,
  });

  final String id;
  final BigInt version;
  final String loanCode;
  final String copyId;
  final String memberId;
  final DateTime issuedOn;
  final DateTime dueDate;
  final DateTime returnedOn;
  final int renewalCount;
  final String status;
  final String notes;

  factory LoanListProjection.fromJson(Map<String, Object?> json) {
    return LoanListProjection(
      id: json[''id''] as String,
      version: BigInt.parse(json[''version''] as String),
      loanCode: json[''loan_code''] as String,
      copyId: json[''copy_id''] as String,
      memberId: json[''member_id''] as String,
      issuedOn: DateTime.parse(json[''issued_on''] as String),
      dueDate: DateTime.parse(json[''due_date''] as String),
      returnedOn: DateTime.parse(json[''returned_on''] as String),
      renewalCount: json[''renewal_count''] as int,
      status: json[''status''] as String,
      notes: json[''notes''] as String,
    );
  }

  Map<String, Object?> toJson() => {
    ''id'': id,
    ''version'': version.toString(),
    ''loan_code'': loanCode,
    ''copy_id'': copyId,
    ''member_id'': memberId,
    ''issued_on'': issuedOn.toIso8601String(),
    ''due_date'': dueDate.toIso8601String(),
    ''returned_on'': returnedOn.toIso8601String(),
    ''renewal_count'': renewalCount,
    ''status'': status,
    ''notes'': notes,
  };
}
', '{"qualified_projection":"circulation.loan:list","shape":"flat","kind":"list"}'::jsonb) ON CONFLICT (revision_id, module, entity, projection, class_name) DO NOTHING;

INSERT INTO library_runtime.projection_sources (revision_id, module, entity, projection, class_name, path, source, metadata) VALUES ('library:1.0.0#0b3e5a6f0342e5e4', 'circulation', 'loan', 'summary', 'LoanSummaryProjection', 'lib/generated/projections/loan_summary.dart', '// Generated projection DTO for circulation.loan:summary.
// Source of truth: BlueprintRuntimeArtifactCompiler.

final class LoanSummaryProjection {
  const LoanSummaryProjection({
    required this.id,
    required this.version,
    required this.loanCode,
    required this.copyId,
    required this.memberId,
  });

  final String id;
  final BigInt version;
  final String loanCode;
  final String copyId;
  final String memberId;

  factory LoanSummaryProjection.fromJson(Map<String, Object?> json) {
    return LoanSummaryProjection(
      id: json[''id''] as String,
      version: BigInt.parse(json[''version''] as String),
      loanCode: json[''loan_code''] as String,
      copyId: json[''copy_id''] as String,
      memberId: json[''member_id''] as String,
    );
  }

  Map<String, Object?> toJson() => {
    ''id'': id,
    ''version'': version.toString(),
    ''loan_code'': loanCode,
    ''copy_id'': copyId,
    ''member_id'': memberId,
  };
}
', '{"qualified_projection":"circulation.loan:summary","shape":"flat","kind":"summary"}'::jsonb) ON CONFLICT (revision_id, module, entity, projection, class_name) DO NOTHING;

INSERT INTO library_runtime.projection_sources (revision_id, module, entity, projection, class_name, path, source, metadata) VALUES ('library:1.0.0#0b3e5a6f0342e5e4', 'circulation', 'loan', 'detail', 'LoanDetailProjection', 'lib/generated/projections/loan_detail.dart', '// Generated projection DTO for circulation.loan:detail.
// Source of truth: BlueprintRuntimeArtifactCompiler.

final class LoanDetailProjection {
  const LoanDetailProjection({
    required this.id,
    required this.version,
    required this.createdAt,
    required this.updatedAt,
    required this.archivedAt,
    required this.createdBy,
    required this.updatedBy,
    required this.loanCode,
    required this.copyId,
    required this.memberId,
    required this.issuedOn,
    required this.dueDate,
    required this.returnedOn,
    required this.renewalCount,
    required this.status,
    required this.notes,
  });

  final String id;
  final BigInt version;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime archivedAt;
  final String createdBy;
  final String updatedBy;
  final String loanCode;
  final String copyId;
  final String memberId;
  final DateTime issuedOn;
  final DateTime dueDate;
  final DateTime returnedOn;
  final int renewalCount;
  final String status;
  final String notes;

  factory LoanDetailProjection.fromJson(Map<String, Object?> json) {
    return LoanDetailProjection(
      id: json[''id''] as String,
      version: BigInt.parse(json[''version''] as String),
      createdAt: DateTime.parse(json[''created_at''] as String),
      updatedAt: DateTime.parse(json[''updated_at''] as String),
      archivedAt: DateTime.parse(json[''archived_at''] as String),
      createdBy: json[''created_by''] as String,
      updatedBy: json[''updated_by''] as String,
      loanCode: json[''loan_code''] as String,
      copyId: json[''copy_id''] as String,
      memberId: json[''member_id''] as String,
      issuedOn: DateTime.parse(json[''issued_on''] as String),
      dueDate: DateTime.parse(json[''due_date''] as String),
      returnedOn: DateTime.parse(json[''returned_on''] as String),
      renewalCount: json[''renewal_count''] as int,
      status: json[''status''] as String,
      notes: json[''notes''] as String,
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
    ''loan_code'': loanCode,
    ''copy_id'': copyId,
    ''member_id'': memberId,
    ''issued_on'': issuedOn.toIso8601String(),
    ''due_date'': dueDate.toIso8601String(),
    ''returned_on'': returnedOn.toIso8601String(),
    ''renewal_count'': renewalCount,
    ''status'': status,
    ''notes'': notes,
  };
}
', '{"qualified_projection":"circulation.loan:detail","shape":"nested","kind":"detail"}'::jsonb) ON CONFLICT (revision_id, module, entity, projection, class_name) DO NOTHING;

INSERT INTO library_runtime.projection_sources (revision_id, module, entity, projection, class_name, path, source, metadata) VALUES ('library:1.0.0#0b3e5a6f0342e5e4', 'circulation', 'loan', 'reference', 'LoanReferenceProjection', 'lib/generated/projections/loan_reference.dart', '// Generated projection DTO for circulation.loan:reference.
// Source of truth: BlueprintRuntimeArtifactCompiler.

final class LoanReferenceProjection {
  const LoanReferenceProjection({
    required this.id,
    required this.version,
    required this.loanCode,
    required this.copyId,
    required this.memberId,
    required this.issuedOn,
  });

  final String id;
  final BigInt version;
  final String loanCode;
  final String copyId;
  final String memberId;
  final DateTime issuedOn;

  factory LoanReferenceProjection.fromJson(Map<String, Object?> json) {
    return LoanReferenceProjection(
      id: json[''id''] as String,
      version: BigInt.parse(json[''version''] as String),
      loanCode: json[''loan_code''] as String,
      copyId: json[''copy_id''] as String,
      memberId: json[''member_id''] as String,
      issuedOn: DateTime.parse(json[''issued_on''] as String),
    );
  }

  Map<String, Object?> toJson() => {
    ''id'': id,
    ''version'': version.toString(),
    ''loan_code'': loanCode,
    ''copy_id'': copyId,
    ''member_id'': memberId,
    ''issued_on'': issuedOn.toIso8601String(),
  };
}
', '{"qualified_projection":"circulation.loan:reference","shape":"flat","kind":"reference"}'::jsonb) ON CONFLICT (revision_id, module, entity, projection, class_name) DO NOTHING;

INSERT INTO library_runtime.projection_sources (revision_id, module, entity, projection, class_name, path, source, metadata) VALUES ('library:1.0.0#0b3e5a6f0342e5e4', 'circulation', 'loan', 'picker', 'LoanPickerProjection', 'lib/generated/projections/loan_picker.dart', '// Generated projection DTO for circulation.loan:picker.
// Source of truth: BlueprintRuntimeArtifactCompiler.

final class LoanPickerProjection {
  const LoanPickerProjection({
    required this.id,
    required this.version,
    required this.loanCode,
    required this.copyId,
    required this.memberId,
    required this.issuedOn,
  });

  final String id;
  final BigInt version;
  final String loanCode;
  final String copyId;
  final String memberId;
  final DateTime issuedOn;

  factory LoanPickerProjection.fromJson(Map<String, Object?> json) {
    return LoanPickerProjection(
      id: json[''id''] as String,
      version: BigInt.parse(json[''version''] as String),
      loanCode: json[''loan_code''] as String,
      copyId: json[''copy_id''] as String,
      memberId: json[''member_id''] as String,
      issuedOn: DateTime.parse(json[''issued_on''] as String),
    );
  }

  Map<String, Object?> toJson() => {
    ''id'': id,
    ''version'': version.toString(),
    ''loan_code'': loanCode,
    ''copy_id'': copyId,
    ''member_id'': memberId,
    ''issued_on'': issuedOn.toIso8601String(),
  };
}
', '{"qualified_projection":"circulation.loan:picker","shape":"flat","kind":"picker"}'::jsonb) ON CONFLICT (revision_id, module, entity, projection, class_name) DO NOTHING;
