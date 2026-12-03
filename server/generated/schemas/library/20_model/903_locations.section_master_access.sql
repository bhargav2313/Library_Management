-- GENERATED from library blueprint by vyuh_blueprint. Do not edit.

CREATE VIEW locations.section_master_full WITH (security_invoker = true) AS
SELECT
  h.*
FROM locations.section_master h
;

ALTER TABLE locations.section_master ENABLE ROW LEVEL SECURITY;

REVOKE DELETE ON locations.section_master FROM PUBLIC;

ALTER TABLE locations.section_master_identity_audit ENABLE ROW LEVEL SECURITY;

DROP TRIGGER IF EXISTS section_master_identity_audit_immutable ON locations.section_master_identity_audit;

CREATE TRIGGER section_master_identity_audit_immutable
BEFORE UPDATE OR DELETE ON locations.section_master_identity_audit
FOR EACH ROW EXECUTE FUNCTION locations.reject_history_mutation();

ALTER TABLE locations.section_master_versions ENABLE ROW LEVEL SECURITY;

DROP TRIGGER IF EXISTS section_master_versions_immutable ON locations.section_master_versions;

CREATE TRIGGER section_master_versions_immutable
BEFORE UPDATE OR DELETE ON locations.section_master_versions
FOR EACH ROW EXECUTE FUNCTION locations.reject_history_mutation();

ALTER TABLE locations.section_master_version_pins ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON locations.section_master_version_pins FROM PUBLIC;

CREATE POLICY section_master_version_pins_tenant_select ON locations.section_master_version_pins FOR SELECT USING (EXISTS (SELECT 1 FROM locations.section_master_versions source_version WHERE source_version.entity_id = section_master_version_pins.entity_id AND source_version.version = section_master_version_pins.version));

CREATE POLICY section_master_version_pins_tenant_insert ON locations.section_master_version_pins FOR INSERT WITH CHECK (EXISTS (SELECT 1 FROM locations.section_master_versions source_version WHERE source_version.entity_id = section_master_version_pins.entity_id AND source_version.version = section_master_version_pins.version));

DROP TRIGGER IF EXISTS section_master_version_pins_immutable ON locations.section_master_version_pins;

CREATE TRIGGER section_master_version_pins_immutable
BEFORE UPDATE OR DELETE ON locations.section_master_version_pins
FOR EACH ROW EXECUTE FUNCTION locations.reject_history_mutation();
