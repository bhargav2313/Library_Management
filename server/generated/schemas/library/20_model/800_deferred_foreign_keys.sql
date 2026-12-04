-- GENERATED from library blueprint by vyuh_blueprint. Do not edit.

ALTER TABLE category.category_master_versions ADD CONSTRAINT category_master_versions_content_fk FOREIGN KEY (content_id) REFERENCES category.entity_version_contents(id) DEFERRABLE INITIALLY DEFERRED;

ALTER TABLE books.book_master_versions ADD CONSTRAINT book_master_versions_content_fk FOREIGN KEY (content_id) REFERENCES books.entity_version_contents(id) DEFERRABLE INITIALLY DEFERRED;

ALTER TABLE locations.section_master_versions ADD CONSTRAINT section_master_versions_content_fk FOREIGN KEY (content_id) REFERENCES locations.entity_version_contents(id) DEFERRABLE INITIALLY DEFERRED;

ALTER TABLE locations.rack_master_versions ADD CONSTRAINT rack_master_versions_content_fk FOREIGN KEY (content_id) REFERENCES locations.entity_version_contents(id) DEFERRABLE INITIALLY DEFERRED;

ALTER TABLE books.book_copy_master_versions ADD CONSTRAINT book_copy_master_versions_content_fk FOREIGN KEY (content_id) REFERENCES books.entity_version_contents(id) DEFERRABLE INITIALLY DEFERRED;

ALTER TABLE members.member_master_versions ADD CONSTRAINT member_master_versions_content_fk FOREIGN KEY (content_id) REFERENCES members.entity_version_contents(id) DEFERRABLE INITIALLY DEFERRED;

ALTER TABLE circulation.loan_master_versions ADD CONSTRAINT loan_master_versions_content_fk FOREIGN KEY (content_id) REFERENCES circulation.entity_version_contents(id) DEFERRABLE INITIALLY DEFERRED;

ALTER TABLE circulation.reservation_master_versions ADD CONSTRAINT reservation_master_versions_content_fk FOREIGN KEY (content_id) REFERENCES circulation.entity_version_contents(id) DEFERRABLE INITIALLY DEFERRED;

ALTER TABLE circulation.fine_master_versions ADD CONSTRAINT fine_master_versions_content_fk FOREIGN KEY (content_id) REFERENCES circulation.entity_version_contents(id) DEFERRABLE INITIALLY DEFERRED;
