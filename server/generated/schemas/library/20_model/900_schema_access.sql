-- GENERATED from library blueprint by vyuh_blueprint. Do not edit.

REVOKE ALL ON SCHEMA category FROM PUBLIC;

REVOKE ALL ON ALL TABLES IN SCHEMA category FROM PUBLIC;

REVOKE ALL ON ALL SEQUENCES IN SCHEMA category FROM PUBLIC;

REVOKE ALL ON ALL FUNCTIONS IN SCHEMA category FROM PUBLIC;

REVOKE ALL ON SCHEMA books FROM PUBLIC;

REVOKE ALL ON ALL TABLES IN SCHEMA books FROM PUBLIC;

REVOKE ALL ON ALL SEQUENCES IN SCHEMA books FROM PUBLIC;

REVOKE ALL ON ALL FUNCTIONS IN SCHEMA books FROM PUBLIC;

REVOKE ALL ON SCHEMA locations FROM PUBLIC;

REVOKE ALL ON ALL TABLES IN SCHEMA locations FROM PUBLIC;

REVOKE ALL ON ALL SEQUENCES IN SCHEMA locations FROM PUBLIC;

REVOKE ALL ON ALL FUNCTIONS IN SCHEMA locations FROM PUBLIC;

REVOKE ALL ON SCHEMA members FROM PUBLIC;

REVOKE ALL ON ALL TABLES IN SCHEMA members FROM PUBLIC;

REVOKE ALL ON ALL SEQUENCES IN SCHEMA members FROM PUBLIC;

REVOKE ALL ON ALL FUNCTIONS IN SCHEMA members FROM PUBLIC;

REVOKE ALL ON SCHEMA circulation FROM PUBLIC;

REVOKE ALL ON ALL TABLES IN SCHEMA circulation FROM PUBLIC;

REVOKE ALL ON ALL SEQUENCES IN SCHEMA circulation FROM PUBLIC;

REVOKE ALL ON ALL FUNCTIONS IN SCHEMA circulation FROM PUBLIC;

ALTER TABLE category.entity_version_contents ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON category.entity_version_contents FROM PUBLIC;

DROP POLICY IF EXISTS category_version_contents_visible_version_select ON category.entity_version_contents;

CREATE POLICY category_version_contents_visible_version_select ON category.entity_version_contents FOR SELECT USING (EXISTS (SELECT 1 FROM category.category_master_versions visible_version WHERE visible_version.content_id = entity_version_contents.id));

ALTER TABLE books.entity_version_contents ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON books.entity_version_contents FROM PUBLIC;

DROP POLICY IF EXISTS books_version_contents_visible_version_select ON books.entity_version_contents;

CREATE POLICY books_version_contents_visible_version_select ON books.entity_version_contents FOR SELECT USING (EXISTS (SELECT 1 FROM books.book_master_versions visible_version WHERE visible_version.content_id = entity_version_contents.id) OR EXISTS (SELECT 1 FROM books.book_copy_master_versions visible_version WHERE visible_version.content_id = entity_version_contents.id));

ALTER TABLE locations.entity_version_contents ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON locations.entity_version_contents FROM PUBLIC;

DROP POLICY IF EXISTS locations_version_contents_visible_version_select ON locations.entity_version_contents;

CREATE POLICY locations_version_contents_visible_version_select ON locations.entity_version_contents FOR SELECT USING (EXISTS (SELECT 1 FROM locations.section_master_versions visible_version WHERE visible_version.content_id = entity_version_contents.id) OR EXISTS (SELECT 1 FROM locations.rack_master_versions visible_version WHERE visible_version.content_id = entity_version_contents.id));

ALTER TABLE members.entity_version_contents ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON members.entity_version_contents FROM PUBLIC;

DROP POLICY IF EXISTS members_version_contents_visible_version_select ON members.entity_version_contents;

CREATE POLICY members_version_contents_visible_version_select ON members.entity_version_contents FOR SELECT USING (EXISTS (SELECT 1 FROM members.member_master_versions visible_version WHERE visible_version.content_id = entity_version_contents.id));

ALTER TABLE circulation.entity_version_contents ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON circulation.entity_version_contents FROM PUBLIC;

DROP POLICY IF EXISTS circulation_version_contents_visible_version_select ON circulation.entity_version_contents;

CREATE POLICY circulation_version_contents_visible_version_select ON circulation.entity_version_contents FOR SELECT USING (EXISTS (SELECT 1 FROM circulation.loan_master_versions visible_version WHERE visible_version.content_id = entity_version_contents.id) OR EXISTS (SELECT 1 FROM circulation.reservation_master_versions visible_version WHERE visible_version.content_id = entity_version_contents.id) OR EXISTS (SELECT 1 FROM circulation.fine_master_versions visible_version WHERE visible_version.content_id = entity_version_contents.id));

REVOKE ALL ON FUNCTION category.is_actor(text) FROM PUBLIC;

REVOKE ALL ON category.system_actors FROM PUBLIC;

REVOKE ALL ON FUNCTION category.begin_system_write(text, text) FROM PUBLIC;

REVOKE ALL ON FUNCTION category.end_system_write(jsonb) FROM PUBLIC;

REVOKE ALL ON FUNCTION category.system_writes_kept() FROM PUBLIC;

REVOKE ALL ON FUNCTION books.is_actor(text) FROM PUBLIC;

REVOKE ALL ON books.system_actors FROM PUBLIC;

REVOKE ALL ON FUNCTION books.begin_system_write(text, text) FROM PUBLIC;

REVOKE ALL ON FUNCTION books.end_system_write(jsonb) FROM PUBLIC;

REVOKE ALL ON FUNCTION books.system_writes_kept() FROM PUBLIC;

REVOKE ALL ON FUNCTION locations.is_actor(text) FROM PUBLIC;

REVOKE ALL ON locations.system_actors FROM PUBLIC;

REVOKE ALL ON FUNCTION locations.begin_system_write(text, text) FROM PUBLIC;

REVOKE ALL ON FUNCTION locations.end_system_write(jsonb) FROM PUBLIC;

REVOKE ALL ON FUNCTION locations.system_writes_kept() FROM PUBLIC;

REVOKE ALL ON FUNCTION members.is_actor(text) FROM PUBLIC;

REVOKE ALL ON members.system_actors FROM PUBLIC;

REVOKE ALL ON FUNCTION members.begin_system_write(text, text) FROM PUBLIC;

REVOKE ALL ON FUNCTION members.end_system_write(jsonb) FROM PUBLIC;

REVOKE ALL ON FUNCTION members.system_writes_kept() FROM PUBLIC;

REVOKE ALL ON FUNCTION circulation.is_actor(text) FROM PUBLIC;

REVOKE ALL ON circulation.system_actors FROM PUBLIC;

REVOKE ALL ON FUNCTION circulation.begin_system_write(text, text) FROM PUBLIC;

REVOKE ALL ON FUNCTION circulation.end_system_write(jsonb) FROM PUBLIC;

REVOKE ALL ON FUNCTION circulation.system_writes_kept() FROM PUBLIC;

REVOKE ALL ON FUNCTION category.system_write_snapshot(text, uuid) FROM PUBLIC;

REVOKE ALL ON FUNCTION category.system_write_changes(text, jsonb, jsonb) FROM PUBLIC;

REVOKE ALL ON FUNCTION category.record_system_writes(text, uuid[], text, jsonb) FROM PUBLIC;

REVOKE ALL ON FUNCTION category.record_unrecorded_writes(text) FROM PUBLIC;

REVOKE ALL ON FUNCTION books.system_write_snapshot(text, uuid) FROM PUBLIC;

REVOKE ALL ON FUNCTION books.system_write_changes(text, jsonb, jsonb) FROM PUBLIC;

REVOKE ALL ON FUNCTION books.record_system_writes(text, uuid[], text, jsonb) FROM PUBLIC;

REVOKE ALL ON FUNCTION books.record_unrecorded_writes(text) FROM PUBLIC;

REVOKE ALL ON FUNCTION locations.system_write_snapshot(text, uuid) FROM PUBLIC;

REVOKE ALL ON FUNCTION locations.system_write_changes(text, jsonb, jsonb) FROM PUBLIC;

REVOKE ALL ON FUNCTION locations.record_system_writes(text, uuid[], text, jsonb) FROM PUBLIC;

REVOKE ALL ON FUNCTION locations.record_unrecorded_writes(text) FROM PUBLIC;

REVOKE ALL ON FUNCTION members.system_write_snapshot(text, uuid) FROM PUBLIC;

REVOKE ALL ON FUNCTION members.system_write_changes(text, jsonb, jsonb) FROM PUBLIC;

REVOKE ALL ON FUNCTION members.record_system_writes(text, uuid[], text, jsonb) FROM PUBLIC;

REVOKE ALL ON FUNCTION members.record_unrecorded_writes(text) FROM PUBLIC;

REVOKE ALL ON FUNCTION circulation.system_write_snapshot(text, uuid) FROM PUBLIC;

REVOKE ALL ON FUNCTION circulation.system_write_changes(text, jsonb, jsonb) FROM PUBLIC;

REVOKE ALL ON FUNCTION circulation.record_system_writes(text, uuid[], text, jsonb) FROM PUBLIC;

REVOKE ALL ON FUNCTION circulation.record_unrecorded_writes(text) FROM PUBLIC;
