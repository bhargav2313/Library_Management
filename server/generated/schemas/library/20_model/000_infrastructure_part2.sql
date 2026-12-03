-- GENERATED from library blueprint by vyuh_blueprint. Do not edit.

CREATE OR REPLACE FUNCTION locations.system_write_guard()
RETURNS trigger
LANGUAGE plpgsql SECURITY INVOKER
AS $$
DECLARE
  v_source text := NULLIF(current_setting('vyuh.actor_source', true), '');
  v_power text := NULLIF(current_setting('vyuh.system_power', true), '');
  v_id text;
  v_latest text;
  v_kept text;
BEGIN
  IF v_source IS NULL THEN
    RAISE EXCEPTION 'A write to %.% names no actor. Run it through the runtime, or open the transaction with begin_system_write(<facet>)', TG_TABLE_SCHEMA, TG_TABLE_NAME
      USING ERRCODE = '42501';
  END IF;
  IF v_power IS NULL OR v_power NOT IN ('create', 'maintain') THEN
    RETURN CASE WHEN TG_OP = 'DELETE' THEN OLD ELSE NEW END;
  END IF;
  v_id := to_jsonb(CASE WHEN TG_OP = 'INSERT' THEN NEW ELSE OLD END) ->> TG_ARGV[1];
  EXECUTE format('SELECT actor_source FROM %s WHERE entity_id = $1 ORDER BY version DESC LIMIT 1', TG_ARGV[0])
    INTO v_latest USING v_id::uuid;
  IF v_latest IS NULL OR (v_power = 'maintain' AND v_latest = 'system') THEN
    RETURN CASE WHEN TG_OP = 'DELETE' THEN OLD ELSE NEW END;
  END IF;
  IF v_latest <> 'system' THEN
    RAISE NOTICE 'Kept %.% %: a person changed it, so % leaves it as it is', TG_TABLE_SCHEMA, TG_TABLE_NAME, v_id, current_setting('vyuh.actor_id', true);
    v_kept := NULLIF(current_setting('vyuh.system_kept', true), '');
    PERFORM set_config('vyuh.system_kept', CASE WHEN v_kept IS NULL THEN v_id ELSE v_kept || ',' || v_id END, true);
  END IF;
  RETURN NULL;
END;
$$;

CREATE OR REPLACE VIEW members.system_actors AS
  SELECT * FROM (VALUES
    ('system:seed', 'seed', 'Seed', ARRAY['create', 'maintain']::text[]),
    ('system:provisioning', 'provisioning', 'Provisioning', ARRAY['create']::text[]),
    ('system:fixture', 'fixture', 'Fixture', ARRAY['create', 'migrate']::text[]),
    ('system:migration', 'migration', 'Migration', ARRAY['migrate']::text[]),
    ('system:restore', 'restore', 'Restore', ARRAY['migrate']::text[]),
    ('system:kernel', 'kernel', 'Runtime', ARRAY['act']::text[]),
    ('system:outbox-dispatcher', 'outbox-dispatcher', 'Outbox', ARRAY['act']::text[]),
    ('system:workflow-bridge', 'workflow-bridge', 'Workflow', ARRAY['act']::text[]),
    ('system:storage-download', 'storage-download', 'Storage', ARRAY['act']::text[]),
    ('system:storage-sweep', 'storage-sweep', 'Storage', ARRAY['act']::text[]),
    ('system:storage-processor', 'storage-processor', 'Storage', ARRAY['act']::text[])
  ) AS actors(id, facet, label, powers);

CREATE OR REPLACE FUNCTION members.is_actor(p_actor text)
RETURNS boolean
LANGUAGE sql IMMUTABLE PARALLEL SAFE
AS $$
  SELECT p_actor IS NULL
    OR NOT (lower(p_actor) = 'system' OR lower(p_actor) LIKE 'system:%')
    OR p_actor = ANY (ARRAY['system:seed', 'system:provisioning', 'system:fixture', 'system:migration', 'system:restore', 'system:kernel', 'system:outbox-dispatcher', 'system:workflow-bridge', 'system:storage-download', 'system:storage-sweep', 'system:storage-processor']::text[])
$$;

CREATE OR REPLACE FUNCTION members.begin_system_write(
  p_facet text,
  p_power text DEFAULT NULL
)
RETURNS jsonb
LANGUAGE plpgsql SECURITY INVOKER
AS $$
DECLARE
  v_powers text[];
  v_power text;
  v_previous jsonb;
BEGIN
  SELECT powers INTO v_powers FROM members.system_actors WHERE facet = p_facet;
  IF v_powers IS NULL THEN
    RAISE EXCEPTION 'system:% is not a declared System facet', p_facet
      USING ERRCODE = '22023';
  END IF;
  v_power := COALESCE(p_power, v_powers[1]);
  IF NOT v_power = ANY (v_powers) THEN
    RAISE EXCEPTION 'system:% may not %', p_facet, v_power
      USING ERRCODE = '42501';
  END IF;
  SELECT jsonb_object_agg(name, COALESCE(current_setting(name, true), ''))
    INTO v_previous FROM unnest(ARRAY['vyuh.actor_id', 'vyuh.actor_source', 'vyuh.actor_roles', 'vyuh.system_power', 'vyuh.system_kept']) AS name;
  PERFORM set_config('vyuh.actor_id', 'system:' || p_facet, true),
    set_config('vyuh.actor_source', 'system', true),
    set_config('vyuh.actor_roles', '["system"]', true),
    set_config('vyuh.system_power', v_power, true),
    set_config('vyuh.system_kept', '', true);
  RETURN v_previous;
END;
$$;

CREATE OR REPLACE FUNCTION members.end_system_write(p_previous jsonb)
RETURNS void
LANGUAGE sql SECURITY INVOKER
AS $$
  SELECT count(set_config(name, COALESCE(p_previous ->> name, ''), true))::int
  FROM unnest(ARRAY['vyuh.actor_id', 'vyuh.actor_source', 'vyuh.actor_roles', 'vyuh.system_power', 'vyuh.system_kept']) AS name;
$$;

CREATE OR REPLACE FUNCTION members.system_writes_kept()
RETURNS integer
LANGUAGE sql STABLE
AS $$
  SELECT count(DISTINCT id)::int FROM unnest(string_to_array(NULLIF(current_setting('vyuh.system_kept', true), ''), ',')) AS id
$$;

CREATE OR REPLACE FUNCTION members.system_write_guard()
RETURNS trigger
LANGUAGE plpgsql SECURITY INVOKER
AS $$
DECLARE
  v_source text := NULLIF(current_setting('vyuh.actor_source', true), '');
  v_power text := NULLIF(current_setting('vyuh.system_power', true), '');
  v_id text;
  v_latest text;
  v_kept text;
BEGIN
  IF v_source IS NULL THEN
    RAISE EXCEPTION 'A write to %.% names no actor. Run it through the runtime, or open the transaction with begin_system_write(<facet>)', TG_TABLE_SCHEMA, TG_TABLE_NAME
      USING ERRCODE = '42501';
  END IF;
  IF v_power IS NULL OR v_power NOT IN ('create', 'maintain') THEN
    RETURN CASE WHEN TG_OP = 'DELETE' THEN OLD ELSE NEW END;
  END IF;
  v_id := to_jsonb(CASE WHEN TG_OP = 'INSERT' THEN NEW ELSE OLD END) ->> TG_ARGV[1];
  EXECUTE format('SELECT actor_source FROM %s WHERE entity_id = $1 ORDER BY version DESC LIMIT 1', TG_ARGV[0])
    INTO v_latest USING v_id::uuid;
  IF v_latest IS NULL OR (v_power = 'maintain' AND v_latest = 'system') THEN
    RETURN CASE WHEN TG_OP = 'DELETE' THEN OLD ELSE NEW END;
  END IF;
  IF v_latest <> 'system' THEN
    RAISE NOTICE 'Kept %.% %: a person changed it, so % leaves it as it is', TG_TABLE_SCHEMA, TG_TABLE_NAME, v_id, current_setting('vyuh.actor_id', true);
    v_kept := NULLIF(current_setting('vyuh.system_kept', true), '');
    PERFORM set_config('vyuh.system_kept', CASE WHEN v_kept IS NULL THEN v_id ELSE v_kept || ',' || v_id END, true);
  END IF;
  RETURN NULL;
END;
$$;

CREATE OR REPLACE VIEW circulation.system_actors AS
  SELECT * FROM (VALUES
    ('system:seed', 'seed', 'Seed', ARRAY['create', 'maintain']::text[]),
    ('system:provisioning', 'provisioning', 'Provisioning', ARRAY['create']::text[]),
    ('system:fixture', 'fixture', 'Fixture', ARRAY['create', 'migrate']::text[]),
    ('system:migration', 'migration', 'Migration', ARRAY['migrate']::text[]),
    ('system:restore', 'restore', 'Restore', ARRAY['migrate']::text[]),
    ('system:kernel', 'kernel', 'Runtime', ARRAY['act']::text[]),
    ('system:outbox-dispatcher', 'outbox-dispatcher', 'Outbox', ARRAY['act']::text[]),
    ('system:workflow-bridge', 'workflow-bridge', 'Workflow', ARRAY['act']::text[]),
    ('system:storage-download', 'storage-download', 'Storage', ARRAY['act']::text[]),
    ('system:storage-sweep', 'storage-sweep', 'Storage', ARRAY['act']::text[]),
    ('system:storage-processor', 'storage-processor', 'Storage', ARRAY['act']::text[])
  ) AS actors(id, facet, label, powers);

CREATE OR REPLACE FUNCTION circulation.is_actor(p_actor text)
RETURNS boolean
LANGUAGE sql IMMUTABLE PARALLEL SAFE
AS $$
  SELECT p_actor IS NULL
    OR NOT (lower(p_actor) = 'system' OR lower(p_actor) LIKE 'system:%')
    OR p_actor = ANY (ARRAY['system:seed', 'system:provisioning', 'system:fixture', 'system:migration', 'system:restore', 'system:kernel', 'system:outbox-dispatcher', 'system:workflow-bridge', 'system:storage-download', 'system:storage-sweep', 'system:storage-processor']::text[])
$$;

CREATE OR REPLACE FUNCTION circulation.begin_system_write(
  p_facet text,
  p_power text DEFAULT NULL
)
RETURNS jsonb
LANGUAGE plpgsql SECURITY INVOKER
AS $$
DECLARE
  v_powers text[];
  v_power text;
  v_previous jsonb;
BEGIN
  SELECT powers INTO v_powers FROM circulation.system_actors WHERE facet = p_facet;
  IF v_powers IS NULL THEN
    RAISE EXCEPTION 'system:% is not a declared System facet', p_facet
      USING ERRCODE = '22023';
  END IF;
  v_power := COALESCE(p_power, v_powers[1]);
  IF NOT v_power = ANY (v_powers) THEN
    RAISE EXCEPTION 'system:% may not %', p_facet, v_power
      USING ERRCODE = '42501';
  END IF;
  SELECT jsonb_object_agg(name, COALESCE(current_setting(name, true), ''))
    INTO v_previous FROM unnest(ARRAY['vyuh.actor_id', 'vyuh.actor_source', 'vyuh.actor_roles', 'vyuh.system_power', 'vyuh.system_kept']) AS name;
  PERFORM set_config('vyuh.actor_id', 'system:' || p_facet, true),
    set_config('vyuh.actor_source', 'system', true),
    set_config('vyuh.actor_roles', '["system"]', true),
    set_config('vyuh.system_power', v_power, true),
    set_config('vyuh.system_kept', '', true);
  RETURN v_previous;
END;
$$;

CREATE OR REPLACE FUNCTION circulation.end_system_write(p_previous jsonb)
RETURNS void
LANGUAGE sql SECURITY INVOKER
AS $$
  SELECT count(set_config(name, COALESCE(p_previous ->> name, ''), true))::int
  FROM unnest(ARRAY['vyuh.actor_id', 'vyuh.actor_source', 'vyuh.actor_roles', 'vyuh.system_power', 'vyuh.system_kept']) AS name;
$$;

CREATE OR REPLACE FUNCTION circulation.system_writes_kept()
RETURNS integer
LANGUAGE sql STABLE
AS $$
  SELECT count(DISTINCT id)::int FROM unnest(string_to_array(NULLIF(current_setting('vyuh.system_kept', true), ''), ',')) AS id
$$;

CREATE OR REPLACE FUNCTION circulation.system_write_guard()
RETURNS trigger
LANGUAGE plpgsql SECURITY INVOKER
AS $$
DECLARE
  v_source text := NULLIF(current_setting('vyuh.actor_source', true), '');
  v_power text := NULLIF(current_setting('vyuh.system_power', true), '');
  v_id text;
  v_latest text;
  v_kept text;
BEGIN
  IF v_source IS NULL THEN
    RAISE EXCEPTION 'A write to %.% names no actor. Run it through the runtime, or open the transaction with begin_system_write(<facet>)', TG_TABLE_SCHEMA, TG_TABLE_NAME
      USING ERRCODE = '42501';
  END IF;
  IF v_power IS NULL OR v_power NOT IN ('create', 'maintain') THEN
    RETURN CASE WHEN TG_OP = 'DELETE' THEN OLD ELSE NEW END;
  END IF;
  v_id := to_jsonb(CASE WHEN TG_OP = 'INSERT' THEN NEW ELSE OLD END) ->> TG_ARGV[1];
  EXECUTE format('SELECT actor_source FROM %s WHERE entity_id = $1 ORDER BY version DESC LIMIT 1', TG_ARGV[0])
    INTO v_latest USING v_id::uuid;
  IF v_latest IS NULL OR (v_power = 'maintain' AND v_latest = 'system') THEN
    RETURN CASE WHEN TG_OP = 'DELETE' THEN OLD ELSE NEW END;
  END IF;
  IF v_latest <> 'system' THEN
    RAISE NOTICE 'Kept %.% %: a person changed it, so % leaves it as it is', TG_TABLE_SCHEMA, TG_TABLE_NAME, v_id, current_setting('vyuh.actor_id', true);
    v_kept := NULLIF(current_setting('vyuh.system_kept', true), '');
    PERFORM set_config('vyuh.system_kept', CASE WHEN v_kept IS NULL THEN v_id ELSE v_kept || ',' || v_id END, true);
  END IF;
  RETURN NULL;
END;
$$;

CREATE OR REPLACE FUNCTION category.system_write_snapshot(p_view text, p_id uuid)
RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY INVOKER
AS $$
DECLARE
  v_row jsonb;
BEGIN
  EXECUTE format('SELECT to_jsonb(r) FROM %s r WHERE r.id = $1', p_view)
    INTO v_row USING p_id;
  IF v_row IS NULL THEN
    RETURN NULL;
  END IF;
  RETURN (
    SELECT jsonb_object_agg(a.attname, CASE
      WHEN jsonb_typeof(v_row -> a.attname) = 'null' THEN 'null'::jsonb
      WHEN b.typname = 'timestamptz' THEN to_jsonb(CASE WHEN (v_row ->> a.attname)::timestamptz IS NULL THEN NULL WHEN extract(microseconds FROM (v_row ->> a.attname)::timestamptz)::bigint % 1000 = 0 THEN to_char((v_row ->> a.attname)::timestamptz AT TIME ZONE 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"') ELSE to_char((v_row ->> a.attname)::timestamptz AT TIME ZONE 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS.US"Z"') END)
      WHEN b.typname = 'timestamp' THEN to_jsonb(CASE WHEN ((v_row ->> a.attname)::timestamp AT TIME ZONE 'UTC') IS NULL THEN NULL WHEN extract(microseconds FROM ((v_row ->> a.attname)::timestamp AT TIME ZONE 'UTC'))::bigint % 1000 = 0 THEN to_char(((v_row ->> a.attname)::timestamp AT TIME ZONE 'UTC') AT TIME ZONE 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"') ELSE to_char(((v_row ->> a.attname)::timestamp AT TIME ZONE 'UTC') AT TIME ZONE 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS.US"Z"') END)
      WHEN b.typname = 'date' THEN to_jsonb(to_char((v_row ->> a.attname)::date, 'YYYY-MM-DD') || 'T00:00:00.000Z')
      WHEN b.typname = 'numeric' THEN to_jsonb(v_row ->> a.attname)
      ELSE v_row -> a.attname END)
    FROM pg_attribute a
    JOIN pg_type t ON t.oid = a.atttypid
    JOIN pg_type b ON b.oid = CASE WHEN t.typtype = 'd' THEN t.typbasetype ELSE t.oid END
    WHERE a.attrelid = p_view::regclass AND a.attnum > 0 AND NOT a.attisdropped
      AND a.attname <> 'revision_status'
  );
END;
$$;

CREATE OR REPLACE FUNCTION category.system_write_changes(p_view text, p_snapshot jsonb, p_previous jsonb)
RETURNS jsonb
LANGUAGE sql STABLE SECURITY INVOKER
AS $$
  SELECT COALESCE(jsonb_object_agg(a.attname, p_snapshot -> a.attname), '{}'::jsonb)
  FROM pg_attribute a
  JOIN pg_type t ON t.oid = a.atttypid
  JOIN pg_type b ON b.oid = CASE WHEN t.typtype = 'd' THEN t.typbasetype ELSE t.oid END
  WHERE a.attrelid = p_view::regclass AND a.attnum > 0 AND NOT a.attisdropped
    AND a.attname <> ALL (ARRAY['version', 'updated_at', 'updated_by', 'created_by', 'effective_revision_id', 'effective_version', 'revision_status'])
    AND (p_previous IS NULL OR p_previous ? a.attname)
    AND CASE
      WHEN p_previous IS NULL THEN true
      WHEN jsonb_typeof(p_snapshot -> a.attname) = 'null' OR jsonb_typeof(p_previous -> a.attname) = 'null'
        THEN jsonb_typeof(p_snapshot -> a.attname) IS DISTINCT FROM jsonb_typeof(p_previous -> a.attname)
      WHEN b.typname IN ('timestamptz', 'timestamp', 'date')
        THEN (p_snapshot ->> a.attname)::timestamptz IS DISTINCT FROM (p_previous ->> a.attname)::timestamptz
      WHEN b.typname = 'numeric'
        THEN (p_snapshot ->> a.attname)::numeric IS DISTINCT FROM (p_previous ->> a.attname)::numeric
      ELSE p_snapshot -> a.attname IS DISTINCT FROM p_previous -> a.attname
    END
$$;

CREATE OR REPLACE FUNCTION category.record_system_writes(
  p_entity_type text,
  p_ids uuid[],
  p_reason text,
  p_context jsonb DEFAULT '{}'::jsonb
)
RETURNS integer
LANGUAGE plpgsql SECURITY INVOKER
AS $$
DECLARE
  e record;
  v_id uuid;
  v_tenant uuid;
  v_host_version bigint;
  v_created timestamptz;
  v_archived timestamptz;
  v_effective_version bigint;
  v_max bigint;
  v_previous jsonb;
  v_snapshot jsonb;
  v_kind text;
  v_version bigint;
  v_valid_from timestamptz;
  v_payload jsonb;
  v_context jsonb;
  v_content_id uuid;
  v_revision uuid;
  v_parent uuid;
  v_parent_head bigint;
  v_number bigint;
  v_working boolean;
  v_tenant_column text;
  v_tenant_value text;
  v_count integer := 0;
  v_recorded jsonb := '{}'::jsonb;
  v_tenant_key text;
  v_notice_ids jsonb;
  v_notice jsonb;
  v_actor text := NULLIF(current_setting('vyuh.actor_id', true), '');
  v_power text := NULLIF(current_setting('vyuh.system_power', true), '');
  v_latest_source text;
  v_now timestamptz := NULLIF(current_setting('vyuh.occurred_at', true), '')::timestamptz;
  v_request text := 'system:' || gen_random_uuid()::text;
BEGIN
  IF v_now IS NULL THEN
    RAISE EXCEPTION 'A system write is an act and needs its captured time: set vyuh.occurred_at (applyProgramTime) before it'
      USING ERRCODE = '22023';
  END IF;
  IF v_actor IS NULL OR v_actor NOT LIKE 'system:_%' OR NOT category.is_actor(v_actor)
      OR current_setting('vyuh.actor_source', true) IS DISTINCT FROM 'system' THEN
    RAISE EXCEPTION 'A system write is recorded as a declared System facet; open the transaction with begin_system_write(<facet>), not as %', COALESCE(v_actor, 'no actor')
      USING ERRCODE = '22023';
  END IF;
  PERFORM set_config('vyuh.system_power', 'record', true);
  SELECT * INTO e FROM (VALUES
    ('category.category', 'category.category_master', 'category.category_master_full', 'category.category_master_versions', 'category.category_master_identity_audit', NULL, NULL)
  ) AS t(entity_type, host, projection, versions, audit, revisions, tenant_column)
  WHERE t.entity_type = p_entity_type;
  IF e.entity_type IS NULL THEN
    RAISE EXCEPTION '% is not a versioned entity of schema category', p_entity_type
      USING ERRCODE = '22023';
  END IF;
  v_tenant_column := CASE WHEN e.tenant_column IS NULL THEN '' ELSE ', tenant_id' END;
  v_tenant_value := CASE WHEN e.tenant_column IS NULL THEN '' ELSE ', $2' END;
  FOR v_id IN SELECT DISTINCT u FROM unnest(p_ids) u WHERE u IS NOT NULL ORDER BY 1 LOOP
    v_host_version := NULL;
    v_effective_version := NULL;
    EXECUTE format('SELECT version, created_at, archived_at, %s, %s FROM %s WHERE id = $1',
      COALESCE(e.tenant_column, 'NULL::uuid'),
      CASE WHEN e.revisions IS NULL THEN 'NULL::bigint' ELSE 'effective_version' END,
      e.host)
      INTO v_host_version, v_created, v_archived, v_tenant, v_effective_version
      USING v_id;
    IF v_host_version IS NULL THEN
      RAISE EXCEPTION '% % does not exist', p_entity_type, v_id USING ERRCODE = 'P0002';
    END IF;
    v_max := NULL;
    v_previous := NULL;
    EXECUTE format('SELECT max(version) FROM %s WHERE entity_id = $1', e.versions)
      INTO v_max USING v_id;
    IF v_max IS NOT NULL THEN
      EXECUTE format('SELECT c.content FROM %s v JOIN category.entity_version_contents c ON c.id = v.content_id WHERE v.entity_id = $1 AND v.version = $2', e.versions)
        INTO v_previous USING v_id, COALESCE(v_effective_version, v_max);
    END IF;
    v_snapshot := category.system_write_snapshot(e.projection, v_id);
    v_payload := category.system_write_changes(e.projection, v_snapshot, v_previous);
    IF v_previous IS NOT NULL AND v_payload = '{}'::jsonb THEN
      CONTINUE;
    END IF;
    IF v_max IS NOT NULL AND v_power = 'create' THEN
      CONTINUE;
    END IF;
    IF v_max IS NOT NULL AND v_power = 'maintain' THEN
      EXECUTE format('SELECT actor_source FROM %s WHERE entity_id = $1 AND version = $2', e.versions)
        INTO v_latest_source USING v_id, v_max;
      IF v_latest_source IS DISTINCT FROM 'system' THEN
        CONTINUE;
      END IF;
    END IF;
    IF v_max IS NULL THEN
      v_kind := 'create';
      v_version := v_host_version;
      v_valid_from := v_created;
      EXECUTE format('UPDATE %s SET created_by = COALESCE(created_by, $2), updated_by = COALESCE(updated_by, $2) WHERE id = $1', e.host)
        USING v_id, v_actor;
      v_snapshot := category.system_write_snapshot(e.projection, v_id);
      v_payload := v_snapshot;
    ELSE
      v_kind := CASE WHEN v_archived IS NOT NULL AND v_payload ? 'archived_at' THEN 'archive' ELSE 'update' END;
      v_version := greatest(v_host_version, v_max + 1);
      v_valid_from := v_now;
      IF e.revisions IS NOT NULL THEN
        EXECUTE format('SELECT EXISTS (SELECT 1 FROM %s WHERE entity_id = $1 AND status IN (''draft'', ''inReview''))', e.revisions)
          INTO v_working USING v_id;
        IF v_working THEN
          RAISE EXCEPTION '% % has a revision in progress; a system change is not recorded beside it', p_entity_type, v_id
            USING ERRCODE = '55000';
        END IF;
      END IF;
      EXECUTE format('UPDATE %s SET version = $2, updated_at = $3, updated_by = $4 WHERE id = $1', e.host)
        USING v_id, v_version, v_now, v_actor;
      v_snapshot := category.system_write_snapshot(e.projection, v_id);
    END IF;
    v_context := jsonb_build_object(
      'occurredAt', CASE WHEN v_now IS NULL THEN NULL WHEN extract(microseconds FROM v_now)::bigint % 1000 = 0 THEN to_char(v_now AT TIME ZONE 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"') ELSE to_char(v_now AT TIME ZONE 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS.US"Z"') END,
      'actor', jsonb_build_object('kind', 'system', 'id', v_actor),
      'sourceSystem', p_reason,
      'reasonCode', p_reason,
      'action', p_entity_type || '.$entity.' || CASE WHEN v_kind = 'create' THEN 'create' ELSE 'update' END)
      || CASE WHEN v_tenant IS NULL THEN '{}'::jsonb ELSE jsonb_build_object('tenantId', v_tenant::text) END
      || COALESCE(p_context, '{}'::jsonb);
    v_content_id := NULL;
    INSERT INTO category.entity_version_contents (entity_type, tenant_id, content)
    VALUES (p_entity_type, v_tenant, v_snapshot)
    ON CONFLICT (entity_type, tenant_id, content_digest) DO NOTHING
    RETURNING id INTO v_content_id;
    IF v_content_id IS NULL THEN
      SELECT id INTO v_content_id FROM category.entity_version_contents
      WHERE entity_type = p_entity_type AND tenant_id IS NOT DISTINCT FROM v_tenant
        AND content = v_snapshot;
    END IF;
    v_revision := NULL;
    IF e.revisions IS NOT NULL THEN
      v_revision := gen_random_uuid();
      EXECUTE format('SELECT max(revision_number) FROM %s WHERE entity_id = $1', e.revisions)
        INTO v_number USING v_id;
      IF v_kind = 'create' THEN
        EXECUTE format('INSERT INTO %s (id, entity_id%s, revision_number, status, operation, head_version, created_by, updated_by, effective_at, effective_by, reason_code) VALUES ($1, $3%s, $4, ''effective'', ''create'', $5, $6, $6, $7, $6, $8)',
          e.revisions, v_tenant_column, v_tenant_value)
          USING v_revision, v_tenant, v_id, COALESCE(v_number, 0) + 1, v_version, v_actor, v_valid_from, p_reason;
      ELSE
        EXECUTE format('SELECT r.id, r.head_version FROM %s r JOIN %s h ON h.effective_revision_id = r.id WHERE r.entity_id = $1 AND r.status = ''effective''', e.revisions, e.host)
          INTO v_parent, v_parent_head USING v_id;
        IF v_parent IS NULL THEN
          RAISE EXCEPTION '% % has no effective revision to change', p_entity_type, v_id
            USING ERRCODE = '55000';
        END IF;
        EXECUTE format('INSERT INTO %s (id, entity_id%s, revision_number, status, operation, parent_revision_id, base_version, approval_admission, created_by, updated_by, reason_code) VALUES ($1, $3%s, $4, ''draft'', ''update'', $5, $6, ''manual'', $7, $7, $8)',
          e.revisions, v_tenant_column, v_tenant_value)
          USING v_revision, v_tenant, v_id, v_number + 1, v_parent, v_parent_head, v_actor, p_reason;
      END IF;
    END IF;
    EXECUTE format('INSERT INTO %s (entity_id%s, version, content_id, change_kind, valid_from, actor_id, actor_source, reason_code, action_context, request_id%s) VALUES ($1%s, $3, $4, $5, $6, $7, ''system'', $8, $9, $10%s)',
      e.versions, v_tenant_column,
      CASE WHEN e.revisions IS NULL THEN '' ELSE ', revision_id, revision_status' END,
      v_tenant_value,
      CASE WHEN e.revisions IS NULL THEN '' WHEN v_kind = 'create' THEN ', $11, ''effective''' ELSE ', $11, ''draft''' END)
      USING v_id, v_tenant, v_version, v_content_id, v_kind, v_valid_from, v_actor, p_reason,
        v_context || jsonb_build_object('commandIds', '[]'::jsonb), v_request, v_revision;
    IF e.revisions IS NOT NULL THEN
      IF v_kind <> 'create' THEN
        EXECUTE format('UPDATE %s SET head_version = $2, status = ''inReview'', submitted_at = $3, submitted_by = $4, updated_at = $3, updated_by = $4 WHERE id = $1', e.revisions)
          USING v_revision, v_version, v_now, v_actor;
        EXECUTE format('UPDATE %s SET revision_status = ''inReview'' WHERE entity_id = $1 AND version = $2', e.versions)
          USING v_id, v_version;
        EXECUTE format('UPDATE %s SET status = ''superseded'', updated_at = $2, updated_by = $3 WHERE id = $1', e.revisions)
          USING v_parent, v_now, v_actor;
        EXECUTE format('UPDATE %s SET revision_status = ''superseded'' WHERE entity_id = $1 AND version = $2', e.versions)
          USING v_id, v_parent_head;
        EXECUTE format('UPDATE %s SET status = ''effective'', effective_at = $2, effective_by = $3, updated_at = $2, updated_by = $3 WHERE id = $1', e.revisions)
          USING v_revision, v_now, v_actor;
        EXECUTE format('UPDATE %s SET revision_status = ''effective'' WHERE entity_id = $1 AND version = $2', e.versions)
          USING v_id, v_version;
      END IF;
      EXECUTE format('UPDATE %s SET effective_revision_id = $2, effective_version = $3 WHERE id = $1', e.host)
        USING v_id, v_revision, v_version;
    END IF;
    EXECUTE format('INSERT INTO %s (entity_id%s, trigger_name, payload, actor_id, actor_source, reason_code, occurred_at, action_context, request_id) VALUES ($1%s, $3, $4, $5, ''system'', $6, $7, $8, $9)',
      e.audit, v_tenant_column, v_tenant_value)
      USING v_id, v_tenant,
        CASE WHEN v_actor = 'system:seed' AND v_kind = 'create' THEN 'seed.create' ELSE v_kind END,
        v_payload, v_actor, p_reason, v_valid_from, v_context, v_request;
    v_count := v_count + 1;
    v_tenant_key := COALESCE(v_tenant::text, '');
    v_recorded := jsonb_set(v_recorded, ARRAY[v_tenant_key],
      COALESCE(v_recorded -> v_tenant_key, '[]'::jsonb) || to_jsonb(v_id::text));
  END LOOP;
  FOR v_tenant_key, v_notice_ids IN SELECT key, value FROM jsonb_each(v_recorded) LOOP
    v_notice := jsonb_build_object('reason', 'system_write',
      'tenant_id', NULLIF(v_tenant_key, ''),
      'invalidations', jsonb_build_array(jsonb_build_object(
        'entity', p_entity_type, 'entity_ids', v_notice_ids,
        'infer_relationships', true)));
    IF octet_length(v_notice::text) > 7999 THEN
      v_notice := jsonb_set(v_notice, '{invalidations}', jsonb_build_array(
        (v_notice #> '{invalidations,0}') - 'entity_ids'));
    END IF;
    PERFORM pg_notify('vyuh_blueprint_committed', v_notice::text);
  END LOOP;
  PERFORM set_config('vyuh.system_power', COALESCE(v_power, ''), true);
  RETURN v_count;
END;
$$;

CREATE OR REPLACE FUNCTION category.record_unrecorded_writes(p_reason text)
RETURNS integer
LANGUAGE plpgsql SECURITY INVOKER
AS $$
DECLARE
  e record;
  v_ids uuid[];
  v_count integer := 0;
BEGIN
  FOR e IN SELECT * FROM (VALUES
    ('category.category', 'category.category_master', 'category.category_master_versions')
  ) AS t(entity_type, host, versions) WHERE t.entity_type IS NOT NULL LOOP
    EXECUTE format('SELECT array_agg(h.id) FROM %s h WHERE NOT EXISTS (SELECT 1 FROM %s v WHERE v.entity_id = h.id)', e.host, e.versions)
      INTO v_ids;
    IF v_ids IS NOT NULL THEN
      v_count := v_count + category.record_system_writes(e.entity_type, v_ids, p_reason);
    END IF;
  END LOOP;
  RETURN v_count;
END;
$$;

CREATE OR REPLACE FUNCTION books.system_write_snapshot(p_view text, p_id uuid)
RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY INVOKER
AS $$
DECLARE
  v_row jsonb;
BEGIN
  EXECUTE format('SELECT to_jsonb(r) FROM %s r WHERE r.id = $1', p_view)
    INTO v_row USING p_id;
  IF v_row IS NULL THEN
    RETURN NULL;
  END IF;
  RETURN (
    SELECT jsonb_object_agg(a.attname, CASE
      WHEN jsonb_typeof(v_row -> a.attname) = 'null' THEN 'null'::jsonb
      WHEN b.typname = 'timestamptz' THEN to_jsonb(CASE WHEN (v_row ->> a.attname)::timestamptz IS NULL THEN NULL WHEN extract(microseconds FROM (v_row ->> a.attname)::timestamptz)::bigint % 1000 = 0 THEN to_char((v_row ->> a.attname)::timestamptz AT TIME ZONE 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"') ELSE to_char((v_row ->> a.attname)::timestamptz AT TIME ZONE 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS.US"Z"') END)
      WHEN b.typname = 'timestamp' THEN to_jsonb(CASE WHEN ((v_row ->> a.attname)::timestamp AT TIME ZONE 'UTC') IS NULL THEN NULL WHEN extract(microseconds FROM ((v_row ->> a.attname)::timestamp AT TIME ZONE 'UTC'))::bigint % 1000 = 0 THEN to_char(((v_row ->> a.attname)::timestamp AT TIME ZONE 'UTC') AT TIME ZONE 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"') ELSE to_char(((v_row ->> a.attname)::timestamp AT TIME ZONE 'UTC') AT TIME ZONE 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS.US"Z"') END)
      WHEN b.typname = 'date' THEN to_jsonb(to_char((v_row ->> a.attname)::date, 'YYYY-MM-DD') || 'T00:00:00.000Z')
      WHEN b.typname = 'numeric' THEN to_jsonb(v_row ->> a.attname)
      ELSE v_row -> a.attname END)
    FROM pg_attribute a
    JOIN pg_type t ON t.oid = a.atttypid
    JOIN pg_type b ON b.oid = CASE WHEN t.typtype = 'd' THEN t.typbasetype ELSE t.oid END
    WHERE a.attrelid = p_view::regclass AND a.attnum > 0 AND NOT a.attisdropped
      AND a.attname <> 'revision_status'
  );
END;
$$;

CREATE OR REPLACE FUNCTION books.system_write_changes(p_view text, p_snapshot jsonb, p_previous jsonb)
RETURNS jsonb
LANGUAGE sql STABLE SECURITY INVOKER
AS $$
  SELECT COALESCE(jsonb_object_agg(a.attname, p_snapshot -> a.attname), '{}'::jsonb)
  FROM pg_attribute a
  JOIN pg_type t ON t.oid = a.atttypid
  JOIN pg_type b ON b.oid = CASE WHEN t.typtype = 'd' THEN t.typbasetype ELSE t.oid END
  WHERE a.attrelid = p_view::regclass AND a.attnum > 0 AND NOT a.attisdropped
    AND a.attname <> ALL (ARRAY['version', 'updated_at', 'updated_by', 'created_by', 'effective_revision_id', 'effective_version', 'revision_status'])
    AND (p_previous IS NULL OR p_previous ? a.attname)
    AND CASE
      WHEN p_previous IS NULL THEN true
      WHEN jsonb_typeof(p_snapshot -> a.attname) = 'null' OR jsonb_typeof(p_previous -> a.attname) = 'null'
        THEN jsonb_typeof(p_snapshot -> a.attname) IS DISTINCT FROM jsonb_typeof(p_previous -> a.attname)
      WHEN b.typname IN ('timestamptz', 'timestamp', 'date')
        THEN (p_snapshot ->> a.attname)::timestamptz IS DISTINCT FROM (p_previous ->> a.attname)::timestamptz
      WHEN b.typname = 'numeric'
        THEN (p_snapshot ->> a.attname)::numeric IS DISTINCT FROM (p_previous ->> a.attname)::numeric
      ELSE p_snapshot -> a.attname IS DISTINCT FROM p_previous -> a.attname
    END
$$;

CREATE OR REPLACE FUNCTION books.record_system_writes(
  p_entity_type text,
  p_ids uuid[],
  p_reason text,
  p_context jsonb DEFAULT '{}'::jsonb
)
RETURNS integer
LANGUAGE plpgsql SECURITY INVOKER
AS $$
DECLARE
  e record;
  v_id uuid;
  v_tenant uuid;
  v_host_version bigint;
  v_created timestamptz;
  v_archived timestamptz;
  v_effective_version bigint;
  v_max bigint;
  v_previous jsonb;
  v_snapshot jsonb;
  v_kind text;
  v_version bigint;
  v_valid_from timestamptz;
  v_payload jsonb;
  v_context jsonb;
  v_content_id uuid;
  v_revision uuid;
  v_parent uuid;
  v_parent_head bigint;
  v_number bigint;
  v_working boolean;
  v_tenant_column text;
  v_tenant_value text;
  v_count integer := 0;
  v_recorded jsonb := '{}'::jsonb;
  v_tenant_key text;
  v_notice_ids jsonb;
  v_notice jsonb;
  v_actor text := NULLIF(current_setting('vyuh.actor_id', true), '');
  v_power text := NULLIF(current_setting('vyuh.system_power', true), '');
  v_latest_source text;
  v_now timestamptz := NULLIF(current_setting('vyuh.occurred_at', true), '')::timestamptz;
  v_request text := 'system:' || gen_random_uuid()::text;
BEGIN
  IF v_now IS NULL THEN
    RAISE EXCEPTION 'A system write is an act and needs its captured time: set vyuh.occurred_at (applyProgramTime) before it'
      USING ERRCODE = '22023';
  END IF;
  IF v_actor IS NULL OR v_actor NOT LIKE 'system:_%' OR NOT books.is_actor(v_actor)
      OR current_setting('vyuh.actor_source', true) IS DISTINCT FROM 'system' THEN
    RAISE EXCEPTION 'A system write is recorded as a declared System facet; open the transaction with begin_system_write(<facet>), not as %', COALESCE(v_actor, 'no actor')
      USING ERRCODE = '22023';
  END IF;
  PERFORM set_config('vyuh.system_power', 'record', true);
  SELECT * INTO e FROM (VALUES
    ('books.book', 'books.book_master', 'books.book_master_full', 'books.book_master_versions', 'books.book_master_identity_audit', NULL, NULL),
    ('books.book_copy', 'books.book_copy_master', 'books.book_copy_master_full', 'books.book_copy_master_versions', 'books.book_copy_master_identity_audit', NULL, NULL)
  ) AS t(entity_type, host, projection, versions, audit, revisions, tenant_column)
  WHERE t.entity_type = p_entity_type;
  IF e.entity_type IS NULL THEN
    RAISE EXCEPTION '% is not a versioned entity of schema books', p_entity_type
      USING ERRCODE = '22023';
  END IF;
  v_tenant_column := CASE WHEN e.tenant_column IS NULL THEN '' ELSE ', tenant_id' END;
  v_tenant_value := CASE WHEN e.tenant_column IS NULL THEN '' ELSE ', $2' END;
  FOR v_id IN SELECT DISTINCT u FROM unnest(p_ids) u WHERE u IS NOT NULL ORDER BY 1 LOOP
    v_host_version := NULL;
    v_effective_version := NULL;
    EXECUTE format('SELECT version, created_at, archived_at, %s, %s FROM %s WHERE id = $1',
      COALESCE(e.tenant_column, 'NULL::uuid'),
      CASE WHEN e.revisions IS NULL THEN 'NULL::bigint' ELSE 'effective_version' END,
      e.host)
      INTO v_host_version, v_created, v_archived, v_tenant, v_effective_version
      USING v_id;
    IF v_host_version IS NULL THEN
      RAISE EXCEPTION '% % does not exist', p_entity_type, v_id USING ERRCODE = 'P0002';
    END IF;
    v_max := NULL;
    v_previous := NULL;
    EXECUTE format('SELECT max(version) FROM %s WHERE entity_id = $1', e.versions)
      INTO v_max USING v_id;
    IF v_max IS NOT NULL THEN
      EXECUTE format('SELECT c.content FROM %s v JOIN books.entity_version_contents c ON c.id = v.content_id WHERE v.entity_id = $1 AND v.version = $2', e.versions)
        INTO v_previous USING v_id, COALESCE(v_effective_version, v_max);
    END IF;
    v_snapshot := books.system_write_snapshot(e.projection, v_id);
    v_payload := books.system_write_changes(e.projection, v_snapshot, v_previous);
    IF v_previous IS NOT NULL AND v_payload = '{}'::jsonb THEN
      CONTINUE;
    END IF;
    IF v_max IS NOT NULL AND v_power = 'create' THEN
      CONTINUE;
    END IF;
    IF v_max IS NOT NULL AND v_power = 'maintain' THEN
      EXECUTE format('SELECT actor_source FROM %s WHERE entity_id = $1 AND version = $2', e.versions)
        INTO v_latest_source USING v_id, v_max;
      IF v_latest_source IS DISTINCT FROM 'system' THEN
        CONTINUE;
      END IF;
    END IF;
    IF v_max IS NULL THEN
      v_kind := 'create';
      v_version := v_host_version;
      v_valid_from := v_created;
      EXECUTE format('UPDATE %s SET created_by = COALESCE(created_by, $2), updated_by = COALESCE(updated_by, $2) WHERE id = $1', e.host)
        USING v_id, v_actor;
      v_snapshot := books.system_write_snapshot(e.projection, v_id);
      v_payload := v_snapshot;
    ELSE
      v_kind := CASE WHEN v_archived IS NOT NULL AND v_payload ? 'archived_at' THEN 'archive' ELSE 'update' END;
      v_version := greatest(v_host_version, v_max + 1);
      v_valid_from := v_now;
      IF e.revisions IS NOT NULL THEN
        EXECUTE format('SELECT EXISTS (SELECT 1 FROM %s WHERE entity_id = $1 AND status IN (''draft'', ''inReview''))', e.revisions)
          INTO v_working USING v_id;
        IF v_working THEN
          RAISE EXCEPTION '% % has a revision in progress; a system change is not recorded beside it', p_entity_type, v_id
            USING ERRCODE = '55000';
        END IF;
      END IF;
      EXECUTE format('UPDATE %s SET version = $2, updated_at = $3, updated_by = $4 WHERE id = $1', e.host)
        USING v_id, v_version, v_now, v_actor;
      v_snapshot := books.system_write_snapshot(e.projection, v_id);
    END IF;
    v_context := jsonb_build_object(
      'occurredAt', CASE WHEN v_now IS NULL THEN NULL WHEN extract(microseconds FROM v_now)::bigint % 1000 = 0 THEN to_char(v_now AT TIME ZONE 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"') ELSE to_char(v_now AT TIME ZONE 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS.US"Z"') END,
      'actor', jsonb_build_object('kind', 'system', 'id', v_actor),
      'sourceSystem', p_reason,
      'reasonCode', p_reason,
      'action', p_entity_type || '.$entity.' || CASE WHEN v_kind = 'create' THEN 'create' ELSE 'update' END)
      || CASE WHEN v_tenant IS NULL THEN '{}'::jsonb ELSE jsonb_build_object('tenantId', v_tenant::text) END
      || COALESCE(p_context, '{}'::jsonb);
    v_content_id := NULL;
    INSERT INTO books.entity_version_contents (entity_type, tenant_id, content)
    VALUES (p_entity_type, v_tenant, v_snapshot)
    ON CONFLICT (entity_type, tenant_id, content_digest) DO NOTHING
    RETURNING id INTO v_content_id;
    IF v_content_id IS NULL THEN
      SELECT id INTO v_content_id FROM books.entity_version_contents
      WHERE entity_type = p_entity_type AND tenant_id IS NOT DISTINCT FROM v_tenant
        AND content = v_snapshot;
    END IF;
    v_revision := NULL;
    IF e.revisions IS NOT NULL THEN
      v_revision := gen_random_uuid();
      EXECUTE format('SELECT max(revision_number) FROM %s WHERE entity_id = $1', e.revisions)
        INTO v_number USING v_id;
      IF v_kind = 'create' THEN
        EXECUTE format('INSERT INTO %s (id, entity_id%s, revision_number, status, operation, head_version, created_by, updated_by, effective_at, effective_by, reason_code) VALUES ($1, $3%s, $4, ''effective'', ''create'', $5, $6, $6, $7, $6, $8)',
          e.revisions, v_tenant_column, v_tenant_value)
          USING v_revision, v_tenant, v_id, COALESCE(v_number, 0) + 1, v_version, v_actor, v_valid_from, p_reason;
      ELSE
        EXECUTE format('SELECT r.id, r.head_version FROM %s r JOIN %s h ON h.effective_revision_id = r.id WHERE r.entity_id = $1 AND r.status = ''effective''', e.revisions, e.host)
          INTO v_parent, v_parent_head USING v_id;
        IF v_parent IS NULL THEN
          RAISE EXCEPTION '% % has no effective revision to change', p_entity_type, v_id
            USING ERRCODE = '55000';
        END IF;
        EXECUTE format('INSERT INTO %s (id, entity_id%s, revision_number, status, operation, parent_revision_id, base_version, approval_admission, created_by, updated_by, reason_code) VALUES ($1, $3%s, $4, ''draft'', ''update'', $5, $6, ''manual'', $7, $7, $8)',
          e.revisions, v_tenant_column, v_tenant_value)
          USING v_revision, v_tenant, v_id, v_number + 1, v_parent, v_parent_head, v_actor, p_reason;
      END IF;
    END IF;
    EXECUTE format('INSERT INTO %s (entity_id%s, version, content_id, change_kind, valid_from, actor_id, actor_source, reason_code, action_context, request_id%s) VALUES ($1%s, $3, $4, $5, $6, $7, ''system'', $8, $9, $10%s)',
      e.versions, v_tenant_column,
      CASE WHEN e.revisions IS NULL THEN '' ELSE ', revision_id, revision_status' END,
      v_tenant_value,
      CASE WHEN e.revisions IS NULL THEN '' WHEN v_kind = 'create' THEN ', $11, ''effective''' ELSE ', $11, ''draft''' END)
      USING v_id, v_tenant, v_version, v_content_id, v_kind, v_valid_from, v_actor, p_reason,
        v_context || jsonb_build_object('commandIds', '[]'::jsonb), v_request, v_revision;
    IF e.revisions IS NOT NULL THEN
      IF v_kind <> 'create' THEN
        EXECUTE format('UPDATE %s SET head_version = $2, status = ''inReview'', submitted_at = $3, submitted_by = $4, updated_at = $3, updated_by = $4 WHERE id = $1', e.revisions)
          USING v_revision, v_version, v_now, v_actor;
        EXECUTE format('UPDATE %s SET revision_status = ''inReview'' WHERE entity_id = $1 AND version = $2', e.versions)
          USING v_id, v_version;
        EXECUTE format('UPDATE %s SET status = ''superseded'', updated_at = $2, updated_by = $3 WHERE id = $1', e.revisions)
          USING v_parent, v_now, v_actor;
        EXECUTE format('UPDATE %s SET revision_status = ''superseded'' WHERE entity_id = $1 AND version = $2', e.versions)
          USING v_id, v_parent_head;
        EXECUTE format('UPDATE %s SET status = ''effective'', effective_at = $2, effective_by = $3, updated_at = $2, updated_by = $3 WHERE id = $1', e.revisions)
          USING v_revision, v_now, v_actor;
        EXECUTE format('UPDATE %s SET revision_status = ''effective'' WHERE entity_id = $1 AND version = $2', e.versions)
          USING v_id, v_version;
      END IF;
      EXECUTE format('UPDATE %s SET effective_revision_id = $2, effective_version = $3 WHERE id = $1', e.host)
        USING v_id, v_revision, v_version;
    END IF;
    EXECUTE format('INSERT INTO %s (entity_id%s, trigger_name, payload, actor_id, actor_source, reason_code, occurred_at, action_context, request_id) VALUES ($1%s, $3, $4, $5, ''system'', $6, $7, $8, $9)',
      e.audit, v_tenant_column, v_tenant_value)
      USING v_id, v_tenant,
        CASE WHEN v_actor = 'system:seed' AND v_kind = 'create' THEN 'seed.create' ELSE v_kind END,
        v_payload, v_actor, p_reason, v_valid_from, v_context, v_request;
    v_count := v_count + 1;
    v_tenant_key := COALESCE(v_tenant::text, '');
    v_recorded := jsonb_set(v_recorded, ARRAY[v_tenant_key],
      COALESCE(v_recorded -> v_tenant_key, '[]'::jsonb) || to_jsonb(v_id::text));
  END LOOP;
  FOR v_tenant_key, v_notice_ids IN SELECT key, value FROM jsonb_each(v_recorded) LOOP
    v_notice := jsonb_build_object('reason', 'system_write',
      'tenant_id', NULLIF(v_tenant_key, ''),
      'invalidations', jsonb_build_array(jsonb_build_object(
        'entity', p_entity_type, 'entity_ids', v_notice_ids,
        'infer_relationships', true)));
    IF octet_length(v_notice::text) > 7999 THEN
      v_notice := jsonb_set(v_notice, '{invalidations}', jsonb_build_array(
        (v_notice #> '{invalidations,0}') - 'entity_ids'));
    END IF;
    PERFORM pg_notify('vyuh_blueprint_committed', v_notice::text);
  END LOOP;
  PERFORM set_config('vyuh.system_power', COALESCE(v_power, ''), true);
  RETURN v_count;
END;
$$;

CREATE OR REPLACE FUNCTION books.record_unrecorded_writes(p_reason text)
RETURNS integer
LANGUAGE plpgsql SECURITY INVOKER
AS $$
DECLARE
  e record;
  v_ids uuid[];
  v_count integer := 0;
BEGIN
  FOR e IN SELECT * FROM (VALUES
    ('books.book', 'books.book_master', 'books.book_master_versions'),
    ('books.book_copy', 'books.book_copy_master', 'books.book_copy_master_versions')
  ) AS t(entity_type, host, versions) WHERE t.entity_type IS NOT NULL LOOP
    EXECUTE format('SELECT array_agg(h.id) FROM %s h WHERE NOT EXISTS (SELECT 1 FROM %s v WHERE v.entity_id = h.id)', e.host, e.versions)
      INTO v_ids;
    IF v_ids IS NOT NULL THEN
      v_count := v_count + books.record_system_writes(e.entity_type, v_ids, p_reason);
    END IF;
  END LOOP;
  RETURN v_count;
END;
$$;

CREATE OR REPLACE FUNCTION locations.system_write_snapshot(p_view text, p_id uuid)
RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY INVOKER
AS $$
DECLARE
  v_row jsonb;
BEGIN
  EXECUTE format('SELECT to_jsonb(r) FROM %s r WHERE r.id = $1', p_view)
    INTO v_row USING p_id;
  IF v_row IS NULL THEN
    RETURN NULL;
  END IF;
  RETURN (
    SELECT jsonb_object_agg(a.attname, CASE
      WHEN jsonb_typeof(v_row -> a.attname) = 'null' THEN 'null'::jsonb
      WHEN b.typname = 'timestamptz' THEN to_jsonb(CASE WHEN (v_row ->> a.attname)::timestamptz IS NULL THEN NULL WHEN extract(microseconds FROM (v_row ->> a.attname)::timestamptz)::bigint % 1000 = 0 THEN to_char((v_row ->> a.attname)::timestamptz AT TIME ZONE 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"') ELSE to_char((v_row ->> a.attname)::timestamptz AT TIME ZONE 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS.US"Z"') END)
      WHEN b.typname = 'timestamp' THEN to_jsonb(CASE WHEN ((v_row ->> a.attname)::timestamp AT TIME ZONE 'UTC') IS NULL THEN NULL WHEN extract(microseconds FROM ((v_row ->> a.attname)::timestamp AT TIME ZONE 'UTC'))::bigint % 1000 = 0 THEN to_char(((v_row ->> a.attname)::timestamp AT TIME ZONE 'UTC') AT TIME ZONE 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"') ELSE to_char(((v_row ->> a.attname)::timestamp AT TIME ZONE 'UTC') AT TIME ZONE 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS.US"Z"') END)
      WHEN b.typname = 'date' THEN to_jsonb(to_char((v_row ->> a.attname)::date, 'YYYY-MM-DD') || 'T00:00:00.000Z')
      WHEN b.typname = 'numeric' THEN to_jsonb(v_row ->> a.attname)
      ELSE v_row -> a.attname END)
    FROM pg_attribute a
    JOIN pg_type t ON t.oid = a.atttypid
    JOIN pg_type b ON b.oid = CASE WHEN t.typtype = 'd' THEN t.typbasetype ELSE t.oid END
    WHERE a.attrelid = p_view::regclass AND a.attnum > 0 AND NOT a.attisdropped
      AND a.attname <> 'revision_status'
  );
END;
$$;

CREATE OR REPLACE FUNCTION locations.system_write_changes(p_view text, p_snapshot jsonb, p_previous jsonb)
RETURNS jsonb
LANGUAGE sql STABLE SECURITY INVOKER
AS $$
  SELECT COALESCE(jsonb_object_agg(a.attname, p_snapshot -> a.attname), '{}'::jsonb)
  FROM pg_attribute a
  JOIN pg_type t ON t.oid = a.atttypid
  JOIN pg_type b ON b.oid = CASE WHEN t.typtype = 'd' THEN t.typbasetype ELSE t.oid END
  WHERE a.attrelid = p_view::regclass AND a.attnum > 0 AND NOT a.attisdropped
    AND a.attname <> ALL (ARRAY['version', 'updated_at', 'updated_by', 'created_by', 'effective_revision_id', 'effective_version', 'revision_status'])
    AND (p_previous IS NULL OR p_previous ? a.attname)
    AND CASE
      WHEN p_previous IS NULL THEN true
      WHEN jsonb_typeof(p_snapshot -> a.attname) = 'null' OR jsonb_typeof(p_previous -> a.attname) = 'null'
        THEN jsonb_typeof(p_snapshot -> a.attname) IS DISTINCT FROM jsonb_typeof(p_previous -> a.attname)
      WHEN b.typname IN ('timestamptz', 'timestamp', 'date')
        THEN (p_snapshot ->> a.attname)::timestamptz IS DISTINCT FROM (p_previous ->> a.attname)::timestamptz
      WHEN b.typname = 'numeric'
        THEN (p_snapshot ->> a.attname)::numeric IS DISTINCT FROM (p_previous ->> a.attname)::numeric
      ELSE p_snapshot -> a.attname IS DISTINCT FROM p_previous -> a.attname
    END
$$;
