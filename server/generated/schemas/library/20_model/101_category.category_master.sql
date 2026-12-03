-- GENERATED from library blueprint by vyuh_blueprint. Do not edit.

CREATE TABLE category.category_master (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  category_code text,
  category_name text NOT NULL,
  description text,
  is_active boolean DEFAULT true,
  version bigint NOT NULL DEFAULT 1,
  created_at timestamptz NOT NULL DEFAULT NULLIF(current_setting('vyuh.occurred_at', true), '')::timestamptz,
  created_by text CONSTRAINT created_by_is_actor CHECK (category.is_actor(created_by)),
  updated_at timestamptz NOT NULL DEFAULT NULLIF(current_setting('vyuh.occurred_at', true), '')::timestamptz,
  updated_by text CONSTRAINT updated_by_is_actor CHECK (category.is_actor(updated_by)),
  archived_at timestamptz,
  UNIQUE (category_code),
  UNIQUE (category_name),
  CONSTRAINT category_master_category_code_issued CHECK (category_code IS NOT NULL OR archived_at IS NOT NULL)
);

CREATE TABLE category.category_master_versions (
  entity_id uuid NOT NULL,
  version bigint NOT NULL,
  content_id uuid NOT NULL,
  change_kind text NOT NULL DEFAULT 'update',
  valid_from timestamptz NOT NULL DEFAULT NULLIF(current_setting('vyuh.occurred_at', true), '')::timestamptz,
  actor_id text,
  on_behalf_of_id text,
  actor_source text NOT NULL DEFAULT 'anonymous',
  reason_code text,
  action_context jsonb NOT NULL DEFAULT '{}'::jsonb,
  action_record_id text,
  request_id text,
  command_id text,
  evidence_refs jsonb NOT NULL DEFAULT '[]'::jsonb,
  CONSTRAINT actor_id_is_actor CHECK (category.is_actor(actor_id)),
  PRIMARY KEY (entity_id, version)
);
COMMENT ON COLUMN category.category_master_versions.action_context IS 'Stored document: vyuh.blueprint.historyActionContext/1.';

CREATE TABLE category.category_master_version_pins (
  entity_id uuid NOT NULL,
  version bigint NOT NULL CHECK (version > 0),
  consumer_scope text NOT NULL CHECK (btrim(consumer_scope) <> ''),
  request_id text NOT NULL CHECK (btrim(request_id) <> ''),
  PRIMARY KEY (entity_id, version, consumer_scope, request_id),
  CONSTRAINT category_master_version_pins_source_fk FOREIGN KEY (entity_id, version)
    REFERENCES category.category_master_versions(entity_id, version) ON DELETE RESTRICT
);

CREATE TABLE category.category_master_identity_audit (
  id bigserial PRIMARY KEY,
  entity_id uuid NOT NULL,
  trigger_name text NOT NULL,
  from_state text,
  to_state text,
  payload jsonb,
  actor_id text,
  on_behalf_of_id text,
  actor_source text NOT NULL DEFAULT 'anonymous',
  signature text,
  reason_code text,
  occurred_at timestamptz NOT NULL DEFAULT NULLIF(current_setting('vyuh.occurred_at', true), '')::timestamptz,
  action_context jsonb NOT NULL,
  action_record_id text,
  request_id text,
  command_id text,
  blueprint_revision text,
  pinned_versions jsonb,
  CONSTRAINT actor_id_is_actor CHECK (category.is_actor(actor_id))
);
COMMENT ON COLUMN category.category_master_identity_audit.action_context IS 'Stored document: vyuh.blueprint.historyActionContext/1.';

CREATE OR REPLACE FUNCTION category.category_master_category_code_taken_fn(p_tenant text, p_number text)
RETURNS boolean
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = pg_catalog, pg_temp
AS $$
BEGIN
  RETURN EXISTS (SELECT 1 FROM category.category_master
    WHERE lower(btrim(category_code::text)) = lower(btrim(p_number)));
END;
$$;

REVOKE ALL ON FUNCTION category.category_master_category_code_taken_fn(text, text) FROM PUBLIC;

CREATE OR REPLACE FUNCTION category.category_master_category_code_count_fn(p_tenant text)
RETURNS bigint
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = pg_catalog, pg_temp
AS $$
BEGIN
  RETURN (SELECT count(*) FROM category.category_master);
END;
$$;

REVOKE ALL ON FUNCTION category.category_master_category_code_count_fn(text) FROM PUBLIC;

CREATE TRIGGER category_master_system_write_guard
BEFORE INSERT OR UPDATE OR DELETE ON category.category_master
FOR EACH ROW EXECUTE FUNCTION category.system_write_guard('category.category_master_versions', 'id');

CREATE INDEX idx_category_master_category_code ON category.category_master (category_code);

CREATE INDEX category_master_identity_audit_history_idx ON category.category_master_identity_audit (entity_id, occurred_at DESC, id DESC);

CREATE INDEX category_master_versions_history_idx ON category.category_master_versions (entity_id, valid_from DESC, version DESC);

CREATE INDEX category_master_versions_action_record_id_idx ON category.category_master_versions (entity_id, action_record_id) WHERE action_record_id IS NOT NULL;

CREATE INDEX category_master_versions_request_id_idx ON category.category_master_versions (entity_id, request_id) WHERE request_id IS NOT NULL;

CREATE INDEX category_master_versions_content_id_idx ON category.category_master_versions (content_id);
