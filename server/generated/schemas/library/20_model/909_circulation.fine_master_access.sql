-- GENERATED from library blueprint by vyuh_blueprint. Do not edit.

CREATE VIEW circulation.fine_master_full WITH (security_invoker = true) AS
SELECT
  h.*
FROM circulation.fine_master h
;

ALTER TABLE circulation.fine_master ENABLE ROW LEVEL SECURITY;

REVOKE DELETE ON circulation.fine_master FROM PUBLIC;

ALTER TABLE circulation.fine_master_identity_audit ENABLE ROW LEVEL SECURITY;

DROP TRIGGER IF EXISTS fine_master_identity_audit_immutable ON circulation.fine_master_identity_audit;

CREATE TRIGGER fine_master_identity_audit_immutable
BEFORE UPDATE OR DELETE ON circulation.fine_master_identity_audit
FOR EACH ROW EXECUTE FUNCTION circulation.reject_history_mutation();

ALTER TABLE circulation.fine_master_versions ENABLE ROW LEVEL SECURITY;

DROP TRIGGER IF EXISTS fine_master_versions_immutable ON circulation.fine_master_versions;

CREATE TRIGGER fine_master_versions_immutable
BEFORE UPDATE OR DELETE ON circulation.fine_master_versions
FOR EACH ROW EXECUTE FUNCTION circulation.reject_history_mutation();

ALTER TABLE circulation.fine_master_version_pins ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON circulation.fine_master_version_pins FROM PUBLIC;

CREATE POLICY fine_master_version_pins_tenant_select ON circulation.fine_master_version_pins FOR SELECT USING (EXISTS (SELECT 1 FROM circulation.fine_master_versions source_version WHERE source_version.entity_id = fine_master_version_pins.entity_id AND source_version.version = fine_master_version_pins.version));

CREATE POLICY fine_master_version_pins_tenant_insert ON circulation.fine_master_version_pins FOR INSERT WITH CHECK (EXISTS (SELECT 1 FROM circulation.fine_master_versions source_version WHERE source_version.entity_id = fine_master_version_pins.entity_id AND source_version.version = fine_master_version_pins.version));

DROP TRIGGER IF EXISTS fine_master_version_pins_immutable ON circulation.fine_master_version_pins;

CREATE TRIGGER fine_master_version_pins_immutable
BEFORE UPDATE OR DELETE ON circulation.fine_master_version_pins
FOR EACH ROW EXECUTE FUNCTION circulation.reject_history_mutation();
