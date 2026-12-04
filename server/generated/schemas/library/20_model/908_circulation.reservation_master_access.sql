-- GENERATED from library blueprint by vyuh_blueprint. Do not edit.

CREATE VIEW circulation.reservation_master_full WITH (security_invoker = true) AS
SELECT
  h.*
FROM circulation.reservation_master h
;

ALTER TABLE circulation.reservation_master ENABLE ROW LEVEL SECURITY;

REVOKE DELETE ON circulation.reservation_master FROM PUBLIC;

ALTER TABLE circulation.reservation_master_identity_audit ENABLE ROW LEVEL SECURITY;

DROP TRIGGER IF EXISTS reservation_master_identity_audit_immutable ON circulation.reservation_master_identity_audit;

CREATE TRIGGER reservation_master_identity_audit_immutable
BEFORE UPDATE OR DELETE ON circulation.reservation_master_identity_audit
FOR EACH ROW EXECUTE FUNCTION circulation.reject_history_mutation();

ALTER TABLE circulation.reservation_master_versions ENABLE ROW LEVEL SECURITY;

DROP TRIGGER IF EXISTS reservation_master_versions_immutable ON circulation.reservation_master_versions;

CREATE TRIGGER reservation_master_versions_immutable
BEFORE UPDATE OR DELETE ON circulation.reservation_master_versions
FOR EACH ROW EXECUTE FUNCTION circulation.reject_history_mutation();

ALTER TABLE circulation.reservation_master_version_pins ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON circulation.reservation_master_version_pins FROM PUBLIC;

CREATE POLICY reservation_master_version_pins_tenant_select ON circulation.reservation_master_version_pins FOR SELECT USING (EXISTS (SELECT 1 FROM circulation.reservation_master_versions source_version WHERE source_version.entity_id = reservation_master_version_pins.entity_id AND source_version.version = reservation_master_version_pins.version));

CREATE POLICY reservation_master_version_pins_tenant_insert ON circulation.reservation_master_version_pins FOR INSERT WITH CHECK (EXISTS (SELECT 1 FROM circulation.reservation_master_versions source_version WHERE source_version.entity_id = reservation_master_version_pins.entity_id AND source_version.version = reservation_master_version_pins.version));

DROP TRIGGER IF EXISTS reservation_master_version_pins_immutable ON circulation.reservation_master_version_pins;

CREATE TRIGGER reservation_master_version_pins_immutable
BEFORE UPDATE OR DELETE ON circulation.reservation_master_version_pins
FOR EACH ROW EXECUTE FUNCTION circulation.reject_history_mutation();
