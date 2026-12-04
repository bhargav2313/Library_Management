-- GENERATED from library blueprint by vyuh_blueprint. Do not edit.

INSERT INTO library_runtime.entity_projections (revision_id, module, entity, projection, kind, shape, facets, actions, metadata) VALUES ('library:1.0.0#0b3e5a6f0342e5e4', 'circulation', 'fine', 'list', 'list', 'flat', '[{"facet":"system","projection":"list","fields":[{"facet":"system","statePath":"system.id","flatName":"id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"system.properties.id"}},{"facet":"system","statePath":"system.version","flatName":"version","type":"bigint","filterable":true,"sortable":true,"searchable":false,"groupable":false,"hidden":false,"metadata":{"source_path":"system.properties.version"}}]},{"facet":"identity","projection":"list","fields":[{"facet":"identity","statePath":"identity.fine_code","flatName":"fine_code","type":"text","filterable":true,"sortable":true,"searchable":true,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.fine_code"}},{"facet":"identity","statePath":"identity.loan_id","flatName":"loan_id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.loan_id"}},{"facet":"identity","statePath":"identity.member_id","flatName":"member_id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.member_id"}},{"facet":"identity","statePath":"identity.reason","flatName":"reason","type":"text","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.reason"}},{"facet":"identity","statePath":"identity.amount","flatName":"amount","type":"integer","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.amount"}},{"facet":"identity","statePath":"identity.paid_amount","flatName":"paid_amount","type":"integer","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.paid_amount"}},{"facet":"identity","statePath":"identity.waived_amount","flatName":"waived_amount","type":"integer","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.waived_amount"}},{"facet":"identity","statePath":"identity.payment_mode","flatName":"payment_mode","type":"text","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.payment_mode"}},{"facet":"identity","statePath":"identity.status","flatName":"status","type":"text","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.status"}},{"facet":"identity","statePath":"identity.assessed_on","flatName":"assessed_on","type":"date","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.assessed_on"}},{"facet":"identity","statePath":"identity.settled_on","flatName":"settled_on","type":"date","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.settled_on"}},{"facet":"identity","statePath":"identity.settlement_note","flatName":"settlement_note","type":"text","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.settlement_note"}},{"facet":"identity","statePath":"identity.transaction_screenshot","flatName":"transaction_screenshot","type":"text","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.transaction_screenshot"}}]}]'::jsonb, '[]'::jsonb, '{}'::jsonb) ON CONFLICT (revision_id, module, entity, projection) DO NOTHING;

INSERT INTO library_runtime.entity_projections (revision_id, module, entity, projection, kind, shape, facets, actions, metadata) VALUES ('library:1.0.0#0b3e5a6f0342e5e4', 'circulation', 'fine', 'summary', 'summary', 'flat', '[{"facet":"system","projection":"summary","fields":[{"facet":"system","statePath":"system.id","flatName":"id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"system.properties.id"}},{"facet":"system","statePath":"system.version","flatName":"version","type":"bigint","filterable":true,"sortable":true,"searchable":false,"groupable":false,"hidden":false,"metadata":{"source_path":"system.properties.version"}}]},{"facet":"identity","projection":"summary","fields":[{"facet":"identity","statePath":"identity.fine_code","flatName":"fine_code","type":"text","filterable":true,"sortable":true,"searchable":true,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.fine_code"}},{"facet":"identity","statePath":"identity.loan_id","flatName":"loan_id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.loan_id"}},{"facet":"identity","statePath":"identity.member_id","flatName":"member_id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.member_id"}}]}]'::jsonb, '[]'::jsonb, '{}'::jsonb) ON CONFLICT (revision_id, module, entity, projection) DO NOTHING;

INSERT INTO library_runtime.entity_projections (revision_id, module, entity, projection, kind, shape, facets, actions, metadata) VALUES ('library:1.0.0#0b3e5a6f0342e5e4', 'circulation', 'fine', 'detail', 'detail', 'nested', '[{"facet":"system","projection":"detail","fields":[{"facet":"system","statePath":"system.id","flatName":"id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"system.properties.id"}},{"facet":"system","statePath":"system.version","flatName":"version","type":"bigint","filterable":true,"sortable":true,"searchable":false,"groupable":false,"hidden":false,"metadata":{"source_path":"system.properties.version"}},{"facet":"system","statePath":"system.created_at","flatName":"created_at","type":"timestamp","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"system.properties.created_at"}},{"facet":"system","statePath":"system.updated_at","flatName":"updated_at","type":"timestamp","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"system.properties.updated_at"}},{"facet":"system","statePath":"system.archived_at","flatName":"archived_at","type":"timestamp","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"system.properties.archived_at"}},{"facet":"system","statePath":"system.created_by","flatName":"created_by","type":"text","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":true,"metadata":{"source_path":"system.properties.created_by"}},{"facet":"system","statePath":"system.updated_by","flatName":"updated_by","type":"text","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":true,"metadata":{"source_path":"system.properties.updated_by"}}]},{"facet":"identity","projection":"detail","fields":[{"facet":"identity","statePath":"identity.fine_code","flatName":"fine_code","type":"text","filterable":true,"sortable":true,"searchable":true,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.fine_code"}},{"facet":"identity","statePath":"identity.loan_id","flatName":"loan_id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.loan_id"}},{"facet":"identity","statePath":"identity.member_id","flatName":"member_id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.member_id"}},{"facet":"identity","statePath":"identity.reason","flatName":"reason","type":"text","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.reason"}},{"facet":"identity","statePath":"identity.amount","flatName":"amount","type":"integer","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.amount"}},{"facet":"identity","statePath":"identity.paid_amount","flatName":"paid_amount","type":"integer","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.paid_amount"}},{"facet":"identity","statePath":"identity.waived_amount","flatName":"waived_amount","type":"integer","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.waived_amount"}},{"facet":"identity","statePath":"identity.payment_mode","flatName":"payment_mode","type":"text","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.payment_mode"}},{"facet":"identity","statePath":"identity.status","flatName":"status","type":"text","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.status"}},{"facet":"identity","statePath":"identity.assessed_on","flatName":"assessed_on","type":"date","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.assessed_on"}},{"facet":"identity","statePath":"identity.settled_on","flatName":"settled_on","type":"date","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.settled_on"}},{"facet":"identity","statePath":"identity.settlement_note","flatName":"settlement_note","type":"text","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.settlement_note"}},{"facet":"identity","statePath":"identity.transaction_screenshot","flatName":"transaction_screenshot","type":"text","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.transaction_screenshot"}}]}]'::jsonb, '[]'::jsonb, '{}'::jsonb) ON CONFLICT (revision_id, module, entity, projection) DO NOTHING;

INSERT INTO library_runtime.entity_projections (revision_id, module, entity, projection, kind, shape, facets, actions, metadata) VALUES ('library:1.0.0#0b3e5a6f0342e5e4', 'circulation', 'fine', 'reference', 'reference', 'flat', '[{"facet":"system","projection":"reference","fields":[{"facet":"system","statePath":"system.id","flatName":"id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"system.properties.id"}},{"facet":"system","statePath":"system.version","flatName":"version","type":"bigint","filterable":true,"sortable":true,"searchable":false,"groupable":false,"hidden":false,"metadata":{"source_path":"system.properties.version"}}]},{"facet":"identity","projection":"reference","fields":[{"facet":"identity","statePath":"identity.fine_code","flatName":"fine_code","type":"text","filterable":true,"sortable":true,"searchable":true,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.fine_code"}},{"facet":"identity","statePath":"identity.loan_id","flatName":"loan_id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.loan_id"}},{"facet":"identity","statePath":"identity.member_id","flatName":"member_id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.member_id"}},{"facet":"identity","statePath":"identity.reason","flatName":"reason","type":"text","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.reason"}}]}]'::jsonb, '[]'::jsonb, '{}'::jsonb) ON CONFLICT (revision_id, module, entity, projection) DO NOTHING;

INSERT INTO library_runtime.entity_projections (revision_id, module, entity, projection, kind, shape, facets, actions, metadata) VALUES ('library:1.0.0#0b3e5a6f0342e5e4', 'circulation', 'fine', 'picker', 'picker', 'flat', '[{"facet":"system","projection":"picker","fields":[{"facet":"system","statePath":"system.id","flatName":"id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"system.properties.id"}},{"facet":"system","statePath":"system.version","flatName":"version","type":"bigint","filterable":true,"sortable":true,"searchable":false,"groupable":false,"hidden":false,"metadata":{"source_path":"system.properties.version"}}]},{"facet":"identity","projection":"picker","fields":[{"facet":"identity","statePath":"identity.fine_code","flatName":"fine_code","type":"text","filterable":true,"sortable":true,"searchable":true,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.fine_code"}},{"facet":"identity","statePath":"identity.loan_id","flatName":"loan_id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.loan_id"}},{"facet":"identity","statePath":"identity.member_id","flatName":"member_id","type":"uuid","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.member_id"}},{"facet":"identity","statePath":"identity.reason","flatName":"reason","type":"text","filterable":true,"sortable":true,"searchable":false,"groupable":true,"hidden":false,"metadata":{"source_path":"identity.properties.reason"}}]}]'::jsonb, '[]'::jsonb, '{}'::jsonb) ON CONFLICT (revision_id, module, entity, projection) DO NOTHING;

INSERT INTO library_runtime.projection_sources (revision_id, module, entity, projection, class_name, path, source, metadata) VALUES ('library:1.0.0#0b3e5a6f0342e5e4', 'circulation', 'fine', 'list', 'FineListProjection', 'lib/generated/projections/fine_list.dart', '// Generated projection DTO for circulation.fine:list.
// Source of truth: BlueprintRuntimeArtifactCompiler.

final class FineListProjection {
  const FineListProjection({
    required this.id,
    required this.version,
    required this.fineCode,
    required this.loanId,
    required this.memberId,
    required this.reason,
    required this.amount,
    required this.paidAmount,
    required this.waivedAmount,
    required this.paymentMode,
    required this.status,
    required this.assessedOn,
    required this.settledOn,
    required this.settlementNote,
    required this.transactionScreenshot,
  });

  final String id;
  final BigInt version;
  final String fineCode;
  final String loanId;
  final String memberId;
  final String reason;
  final int amount;
  final int paidAmount;
  final int waivedAmount;
  final String paymentMode;
  final String status;
  final DateTime assessedOn;
  final DateTime settledOn;
  final String settlementNote;
  final String transactionScreenshot;

  factory FineListProjection.fromJson(Map<String, Object?> json) {
    return FineListProjection(
      id: json[''id''] as String,
      version: BigInt.parse(json[''version''] as String),
      fineCode: json[''fine_code''] as String,
      loanId: json[''loan_id''] as String,
      memberId: json[''member_id''] as String,
      reason: json[''reason''] as String,
      amount: json[''amount''] as int,
      paidAmount: json[''paid_amount''] as int,
      waivedAmount: json[''waived_amount''] as int,
      paymentMode: json[''payment_mode''] as String,
      status: json[''status''] as String,
      assessedOn: DateTime.parse(json[''assessed_on''] as String),
      settledOn: DateTime.parse(json[''settled_on''] as String),
      settlementNote: json[''settlement_note''] as String,
      transactionScreenshot: json[''transaction_screenshot''] as String,
    );
  }

  Map<String, Object?> toJson() => {
    ''id'': id,
    ''version'': version.toString(),
    ''fine_code'': fineCode,
    ''loan_id'': loanId,
    ''member_id'': memberId,
    ''reason'': reason,
    ''amount'': amount,
    ''paid_amount'': paidAmount,
    ''waived_amount'': waivedAmount,
    ''payment_mode'': paymentMode,
    ''status'': status,
    ''assessed_on'': assessedOn.toIso8601String(),
    ''settled_on'': settledOn.toIso8601String(),
    ''settlement_note'': settlementNote,
    ''transaction_screenshot'': transactionScreenshot,
  };
}
', '{"qualified_projection":"circulation.fine:list","shape":"flat","kind":"list"}'::jsonb) ON CONFLICT (revision_id, module, entity, projection, class_name) DO NOTHING;

INSERT INTO library_runtime.projection_sources (revision_id, module, entity, projection, class_name, path, source, metadata) VALUES ('library:1.0.0#0b3e5a6f0342e5e4', 'circulation', 'fine', 'summary', 'FineSummaryProjection', 'lib/generated/projections/fine_summary.dart', '// Generated projection DTO for circulation.fine:summary.
// Source of truth: BlueprintRuntimeArtifactCompiler.

final class FineSummaryProjection {
  const FineSummaryProjection({
    required this.id,
    required this.version,
    required this.fineCode,
    required this.loanId,
    required this.memberId,
  });

  final String id;
  final BigInt version;
  final String fineCode;
  final String loanId;
  final String memberId;

  factory FineSummaryProjection.fromJson(Map<String, Object?> json) {
    return FineSummaryProjection(
      id: json[''id''] as String,
      version: BigInt.parse(json[''version''] as String),
      fineCode: json[''fine_code''] as String,
      loanId: json[''loan_id''] as String,
      memberId: json[''member_id''] as String,
    );
  }

  Map<String, Object?> toJson() => {
    ''id'': id,
    ''version'': version.toString(),
    ''fine_code'': fineCode,
    ''loan_id'': loanId,
    ''member_id'': memberId,
  };
}
', '{"qualified_projection":"circulation.fine:summary","shape":"flat","kind":"summary"}'::jsonb) ON CONFLICT (revision_id, module, entity, projection, class_name) DO NOTHING;

INSERT INTO library_runtime.projection_sources (revision_id, module, entity, projection, class_name, path, source, metadata) VALUES ('library:1.0.0#0b3e5a6f0342e5e4', 'circulation', 'fine', 'detail', 'FineDetailProjection', 'lib/generated/projections/fine_detail.dart', '// Generated projection DTO for circulation.fine:detail.
// Source of truth: BlueprintRuntimeArtifactCompiler.

final class FineDetailProjection {
  const FineDetailProjection({
    required this.id,
    required this.version,
    required this.createdAt,
    required this.updatedAt,
    required this.archivedAt,
    required this.createdBy,
    required this.updatedBy,
    required this.fineCode,
    required this.loanId,
    required this.memberId,
    required this.reason,
    required this.amount,
    required this.paidAmount,
    required this.waivedAmount,
    required this.paymentMode,
    required this.status,
    required this.assessedOn,
    required this.settledOn,
    required this.settlementNote,
    required this.transactionScreenshot,
  });

  final String id;
  final BigInt version;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime archivedAt;
  final String createdBy;
  final String updatedBy;
  final String fineCode;
  final String loanId;
  final String memberId;
  final String reason;
  final int amount;
  final int paidAmount;
  final int waivedAmount;
  final String paymentMode;
  final String status;
  final DateTime assessedOn;
  final DateTime settledOn;
  final String settlementNote;
  final String transactionScreenshot;

  factory FineDetailProjection.fromJson(Map<String, Object?> json) {
    return FineDetailProjection(
      id: json[''id''] as String,
      version: BigInt.parse(json[''version''] as String),
      createdAt: DateTime.parse(json[''created_at''] as String),
      updatedAt: DateTime.parse(json[''updated_at''] as String),
      archivedAt: DateTime.parse(json[''archived_at''] as String),
      createdBy: json[''created_by''] as String,
      updatedBy: json[''updated_by''] as String,
      fineCode: json[''fine_code''] as String,
      loanId: json[''loan_id''] as String,
      memberId: json[''member_id''] as String,
      reason: json[''reason''] as String,
      amount: json[''amount''] as int,
      paidAmount: json[''paid_amount''] as int,
      waivedAmount: json[''waived_amount''] as int,
      paymentMode: json[''payment_mode''] as String,
      status: json[''status''] as String,
      assessedOn: DateTime.parse(json[''assessed_on''] as String),
      settledOn: DateTime.parse(json[''settled_on''] as String),
      settlementNote: json[''settlement_note''] as String,
      transactionScreenshot: json[''transaction_screenshot''] as String,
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
    ''fine_code'': fineCode,
    ''loan_id'': loanId,
    ''member_id'': memberId,
    ''reason'': reason,
    ''amount'': amount,
    ''paid_amount'': paidAmount,
    ''waived_amount'': waivedAmount,
    ''payment_mode'': paymentMode,
    ''status'': status,
    ''assessed_on'': assessedOn.toIso8601String(),
    ''settled_on'': settledOn.toIso8601String(),
    ''settlement_note'': settlementNote,
    ''transaction_screenshot'': transactionScreenshot,
  };
}
', '{"qualified_projection":"circulation.fine:detail","shape":"nested","kind":"detail"}'::jsonb) ON CONFLICT (revision_id, module, entity, projection, class_name) DO NOTHING;

INSERT INTO library_runtime.projection_sources (revision_id, module, entity, projection, class_name, path, source, metadata) VALUES ('library:1.0.0#0b3e5a6f0342e5e4', 'circulation', 'fine', 'reference', 'FineReferenceProjection', 'lib/generated/projections/fine_reference.dart', '// Generated projection DTO for circulation.fine:reference.
// Source of truth: BlueprintRuntimeArtifactCompiler.

final class FineReferenceProjection {
  const FineReferenceProjection({
    required this.id,
    required this.version,
    required this.fineCode,
    required this.loanId,
    required this.memberId,
    required this.reason,
  });

  final String id;
  final BigInt version;
  final String fineCode;
  final String loanId;
  final String memberId;
  final String reason;

  factory FineReferenceProjection.fromJson(Map<String, Object?> json) {
    return FineReferenceProjection(
      id: json[''id''] as String,
      version: BigInt.parse(json[''version''] as String),
      fineCode: json[''fine_code''] as String,
      loanId: json[''loan_id''] as String,
      memberId: json[''member_id''] as String,
      reason: json[''reason''] as String,
    );
  }

  Map<String, Object?> toJson() => {
    ''id'': id,
    ''version'': version.toString(),
    ''fine_code'': fineCode,
    ''loan_id'': loanId,
    ''member_id'': memberId,
    ''reason'': reason,
  };
}
', '{"qualified_projection":"circulation.fine:reference","shape":"flat","kind":"reference"}'::jsonb) ON CONFLICT (revision_id, module, entity, projection, class_name) DO NOTHING;

INSERT INTO library_runtime.projection_sources (revision_id, module, entity, projection, class_name, path, source, metadata) VALUES ('library:1.0.0#0b3e5a6f0342e5e4', 'circulation', 'fine', 'picker', 'FinePickerProjection', 'lib/generated/projections/fine_picker.dart', '// Generated projection DTO for circulation.fine:picker.
// Source of truth: BlueprintRuntimeArtifactCompiler.

final class FinePickerProjection {
  const FinePickerProjection({
    required this.id,
    required this.version,
    required this.fineCode,
    required this.loanId,
    required this.memberId,
    required this.reason,
  });

  final String id;
  final BigInt version;
  final String fineCode;
  final String loanId;
  final String memberId;
  final String reason;

  factory FinePickerProjection.fromJson(Map<String, Object?> json) {
    return FinePickerProjection(
      id: json[''id''] as String,
      version: BigInt.parse(json[''version''] as String),
      fineCode: json[''fine_code''] as String,
      loanId: json[''loan_id''] as String,
      memberId: json[''member_id''] as String,
      reason: json[''reason''] as String,
    );
  }

  Map<String, Object?> toJson() => {
    ''id'': id,
    ''version'': version.toString(),
    ''fine_code'': fineCode,
    ''loan_id'': loanId,
    ''member_id'': memberId,
    ''reason'': reason,
  };
}
', '{"qualified_projection":"circulation.fine:picker","shape":"flat","kind":"picker"}'::jsonb) ON CONFLICT (revision_id, module, entity, projection, class_name) DO NOTHING;
