create table audit.audit_log
(
    id         bigserial
        primary key,
    table_name text not null,
    operation  text not null,
    record_id  text,
    user_id    uuid,
    old_data   jsonb,
    new_data   jsonb,
    created_at timestamp with time zone default CURRENT_TIMESTAMP
);

alter table audit.audit_log
    owner to mooi_user;

create function audit.fn_audit_trigger() returns trigger
    language plpgsql
as
$$
DECLARE
  record_id text := null;
  user_id uuid := null;
BEGIN
  record_id := coalesce(
    (CASE WHEN TG_OP = 'INSERT' THEN NEW.id
          WHEN TG_OP = 'UPDATE' THEN coalesce(NEW.id, OLD.id)
          WHEN TG_OP = 'DELETE' THEN OLD.id
     END)::text,
    gen_random_uuid()::text
  );

  user_id := current_setting('app.current_user', true)::uuid;

  INSERT INTO audit.audit_log(table_name, operation, record_id, user_id, old_data, new_data)
  VALUES (
    TG_TABLE_NAME,
    TG_OP,
    record_id,
    user_id,
    CASE WHEN TG_OP = 'INSERT' THEN null ELSE to_jsonb(OLD) END,
    CASE WHEN TG_OP = 'DELETE' THEN null ELSE to_jsonb(NEW) END
  );

  RETURN CASE
    WHEN TG_OP = 'DELETE' THEN OLD
    ELSE NEW
  END;
END;
$$;

alter function audit.fn_audit_trigger() owner to mooi_user;

