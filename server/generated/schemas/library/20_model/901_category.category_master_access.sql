-- GENERATED from library blueprint by vyuh_blueprint. Do not edit.

CREATE VIEW category.category_master_full WITH (security_invoker = true) AS
SELECT
  h.*
FROM category.category_master h
;

ALTER TABLE category.category_master ENABLE ROW LEVEL SECURITY;

REVOKE DELETE ON category.category_master FROM PUBLIC;

ALTER TABLE category.category_master_identity_audit ENABLE ROW LEVEL SECURITY;

DROP TRIGGER IF EXISTS category_master_identity_audit_immutable ON category.category_master_identity_audit;

CREATE TRIGGER category_master_identity_audit_immutable
BEFORE UPDATE OR DELETE ON category.category_master_identity_audit
FOR EACH ROW EXECUTE FUNCTION category.reject_history_mutation();

ALTER TABLE category.category_master_versions ENABLE ROW LEVEL SECURITY;

DROP TRIGGER IF EXISTS category_master_versions_immutable ON category.category_master_versions;

CREATE TRIGGER category_master_versions_immutable
BEFORE UPDATE OR DELETE ON category.category_master_versions
FOR EACH ROW EXECUTE FUNCTION category.reject_history_mutation();

ALTER TABLE category.category_master_version_pins ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON category.category_master_version_pins FROM PUBLIC;

CREATE POLICY category_master_version_pins_tenant_select ON category.category_master_version_pins FOR SELECT USING (EXISTS (SELECT 1 FROM category.category_master_versions source_version WHERE source_version.entity_id = category_master_version_pins.entity_id AND source_version.version = category_master_version_pins.version));

CREATE POLICY category_master_version_pins_tenant_insert ON category.category_master_version_pins FOR INSERT WITH CHECK (EXISTS (SELECT 1 FROM category.category_master_versions source_version WHERE source_version.entity_id = category_master_version_pins.entity_id AND source_version.version = category_master_version_pins.version));

DROP TRIGGER IF EXISTS category_master_version_pins_immutable ON category.category_master_version_pins;

CREATE TRIGGER category_master_version_pins_immutable
BEFORE UPDATE OR DELETE ON category.category_master_version_pins
FOR EACH ROW EXECUTE FUNCTION category.reject_history_mutation();
