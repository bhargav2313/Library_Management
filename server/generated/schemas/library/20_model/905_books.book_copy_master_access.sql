-- GENERATED from library blueprint by vyuh_blueprint. Do not edit.

CREATE VIEW books.book_copy_master_full WITH (security_invoker = true) AS
SELECT
  h.*
FROM books.book_copy_master h
;

ALTER TABLE books.book_copy_master ENABLE ROW LEVEL SECURITY;

REVOKE DELETE ON books.book_copy_master FROM PUBLIC;

ALTER TABLE books.book_copy_master_identity_audit ENABLE ROW LEVEL SECURITY;

DROP TRIGGER IF EXISTS book_copy_master_identity_audit_immutable ON books.book_copy_master_identity_audit;

CREATE TRIGGER book_copy_master_identity_audit_immutable
BEFORE UPDATE OR DELETE ON books.book_copy_master_identity_audit
FOR EACH ROW EXECUTE FUNCTION books.reject_history_mutation();

ALTER TABLE books.book_copy_master_versions ENABLE ROW LEVEL SECURITY;

DROP TRIGGER IF EXISTS book_copy_master_versions_immutable ON books.book_copy_master_versions;

CREATE TRIGGER book_copy_master_versions_immutable
BEFORE UPDATE OR DELETE ON books.book_copy_master_versions
FOR EACH ROW EXECUTE FUNCTION books.reject_history_mutation();

ALTER TABLE books.book_copy_master_version_pins ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON books.book_copy_master_version_pins FROM PUBLIC;

CREATE POLICY book_copy_master_version_pins_tenant_select ON books.book_copy_master_version_pins FOR SELECT USING (EXISTS (SELECT 1 FROM books.book_copy_master_versions source_version WHERE source_version.entity_id = book_copy_master_version_pins.entity_id AND source_version.version = book_copy_master_version_pins.version));

CREATE POLICY book_copy_master_version_pins_tenant_insert ON books.book_copy_master_version_pins FOR INSERT WITH CHECK (EXISTS (SELECT 1 FROM books.book_copy_master_versions source_version WHERE source_version.entity_id = book_copy_master_version_pins.entity_id AND source_version.version = book_copy_master_version_pins.version));

DROP TRIGGER IF EXISTS book_copy_master_version_pins_immutable ON books.book_copy_master_version_pins;

CREATE TRIGGER book_copy_master_version_pins_immutable
BEFORE UPDATE OR DELETE ON books.book_copy_master_version_pins
FOR EACH ROW EXECUTE FUNCTION books.reject_history_mutation();
