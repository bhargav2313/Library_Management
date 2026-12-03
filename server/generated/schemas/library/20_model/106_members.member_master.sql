-- GENERATED from library blueprint by vyuh_blueprint. Do not edit.

CREATE TABLE members.member_master (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  member_code text,
  member_name text NOT NULL,
  email text NOT NULL,
  phone text NOT NULL,
  membership_type text NOT NULL,
  joined_on date NOT NULL,
  validate_till date NOT NULL,
  is_active boolean DEFAULT true,
  version bigint NOT NULL DEFAULT 1,
  created_at timestamptz NOT NULL DEFAULT NULLIF(current_setting('vyuh.occurred_at', true), '')::timestamptz,
  created_by text CONSTRAINT created_by_is_actor CHECK (members.is_actor(created_by)),
  updated_at timestamptz NOT NULL DEFAULT NULLIF(current_setting('vyuh.occurred_at', true), '')::timestamptz,
  updated_by text CONSTRAINT updated_by_is_actor CHECK (members.is_actor(updated_by)),
  archived_at timestamptz,
  UNIQUE (member_code),
  UNIQUE (email),
  UNIQUE (phone),
  CONSTRAINT member_master_member_code_issued CHECK (member_code IS NOT NULL OR archived_at IS NOT NULL)
);

CREATE TABLE members.member_master_versions (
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
  CONSTRAINT actor_id_is_actor CHECK (members.is_actor(actor_id)),
  PRIMARY KEY (entity_id, version)
);
COMMENT ON COLUMN members.member_master_versions.action_context IS 'Stored document: vyuh.blueprint.historyActionContext/1.';

CREATE TABLE members.member_master_version_pins (
  entity_id uuid NOT NULL,
  version bigint NOT NULL CHECK (version > 0),
  consumer_scope text NOT NULL CHECK (btrim(consumer_scope) <> ''),
  request_id text NOT NULL CHECK (btrim(request_id) <> ''),
  PRIMARY KEY (entity_id, version, consumer_scope, request_id),
  CONSTRAINT member_master_version_pins_source_fk FOREIGN KEY (entity_id, version)
    REFERENCES members.member_master_versions(entity_id, version) ON DELETE RESTRICT
);

CREATE TABLE members.member_master_identity_audit (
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
  CONSTRAINT actor_id_is_actor CHECK (members.is_actor(actor_id))
);
COMMENT ON COLUMN members.member_master_identity_audit.action_context IS 'Stored document: vyuh.blueprint.historyActionContext/1.';

CREATE OR REPLACE FUNCTION members.member_master_member_code_taken_fn(p_tenant text, p_number text)
RETURNS boolean
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = pg_catalog, pg_temp
AS $$
BEGIN
  RETURN EXISTS (SELECT 1 FROM members.member_master
    WHERE lower(btrim(member_code::text)) = lower(btrim(p_number)));
END;
$$;

REVOKE ALL ON FUNCTION members.member_master_member_code_taken_fn(text, text) FROM PUBLIC;

CREATE OR REPLACE FUNCTION members.member_master_member_code_count_fn(p_tenant text)
RETURNS bigint
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = pg_catalog, pg_temp
AS $$
BEGIN
  RETURN (SELECT count(*) FROM members.member_master);
END;
$$;

REVOKE ALL ON FUNCTION members.member_master_member_code_count_fn(text) FROM PUBLIC;

CREATE TRIGGER member_master_system_write_guard
BEFORE INSERT OR UPDATE OR DELETE ON members.member_master
FOR EACH ROW EXECUTE FUNCTION members.system_write_guard('members.member_master_versions', 'id');

CREATE INDEX idx_member_master_member_code ON members.member_master (member_code);

CREATE INDEX member_master_identity_audit_history_idx ON members.member_master_identity_audit (entity_id, occurred_at DESC, id DESC);

CREATE INDEX member_master_versions_history_idx ON members.member_master_versions (entity_id, valid_from DESC, version DESC);

CREATE INDEX member_master_versions_action_record_id_idx ON members.member_master_versions (entity_id, action_record_id) WHERE action_record_id IS NOT NULL;

CREATE INDEX member_master_versions_request_id_idx ON members.member_master_versions (entity_id, request_id) WHERE request_id IS NOT NULL;

CREATE INDEX member_master_versions_content_id_idx ON members.member_master_versions (content_id);
