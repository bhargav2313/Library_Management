-- GENERATED from library blueprint by vyuh_blueprint. Do not edit.

CREATE VIEW locations.rack_master_full WITH (security_invoker = true) AS
SELECT
  h.*
FROM locations.rack_master h
;

ALTER TABLE locations.rack_master ENABLE ROW LEVEL SECURITY;

REVOKE DELETE ON locations.rack_master FROM PUBLIC;

ALTER TABLE locations.rack_master_identity_audit ENABLE ROW LEVEL SECURITY;

DROP TRIGGER IF EXISTS rack_master_identity_audit_immutable ON locations.rack_master_identity_audit;

CREATE TRIGGER rack_master_identity_audit_immutable
BEFORE UPDATE OR DELETE ON locations.rack_master_identity_audit
FOR EACH ROW EXECUTE FUNCTION locations.reject_history_mutation();

ALTER TABLE locations.rack_master_versions ENABLE ROW LEVEL SECURITY;

DROP TRIGGER IF EXISTS rack_master_versions_immutable ON locations.rack_master_versions;

CREATE TRIGGER rack_master_versions_immutable
BEFORE UPDATE OR DELETE ON locations.rack_master_versions
FOR EACH ROW EXECUTE FUNCTION locations.reject_history_mutation();

ALTER TABLE locations.rack_master_version_pins ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON locations.rack_master_version_pins FROM PUBLIC;

CREATE POLICY rack_master_version_pins_tenant_select ON locations.rack_master_version_pins FOR SELECT USING (EXISTS (SELECT 1 FROM locations.rack_master_versions source_version WHERE source_version.entity_id = rack_master_version_pins.entity_id AND source_version.version = rack_master_version_pins.version));

CREATE POLICY rack_master_version_pins_tenant_insert ON locations.rack_master_version_pins FOR INSERT WITH CHECK (EXISTS (SELECT 1 FROM locations.rack_master_versions source_version WHERE source_version.entity_id = rack_master_version_pins.entity_id AND source_version.version = rack_master_version_pins.version));

DROP TRIGGER IF EXISTS rack_master_version_pins_immutable ON locations.rack_master_version_pins;

CREATE TRIGGER rack_master_version_pins_immutable
BEFORE UPDATE OR DELETE ON locations.rack_master_version_pins
FOR EACH ROW EXECUTE FUNCTION locations.reject_history_mutation();
