create table catalog.maestro
(
    id         bigserial
        primary key,
    name       varchar(45)                                                  not null
        unique,
    is_profile boolean                  default false                       not null,
    status     varchar(15)              default 'ACTIVE'::character varying not null,
    guid       uuid                     default gen_random_uuid()           not null,
    created_at timestamp with time zone default CURRENT_TIMESTAMP,
    updated_at timestamp with time zone default CURRENT_TIMESTAMP
);

alter table catalog.maestro
    owner to mooi_user;

create table catalog.maestro_det
(
    id          bigserial
        primary key,
    maestro_id  bigint                                                       not null
        constraint maestro_det_fk01
            references catalog.maestro,
    name        text                                                         not null,
    description text,
    status      varchar(15)              default 'ACTIVE'::character varying not null,
    guid        uuid                     default gen_random_uuid()           not null,
    created_at  timestamp with time zone default CURRENT_TIMESTAMP,
    updated_at  timestamp with time zone default CURRENT_TIMESTAMP,
    parent_id   bigint
);

alter table catalog.maestro_det
    owner to mooi_user;

create table catalog.preferencia
(
    id                 bigserial
        primary key,
    maestro_id         bigint                                                       not null
        constraint preferencia_fk01
            references catalog.maestro,
    question           varchar(125)                                                 not null,
    profile_status     char                     default 'U'::text                   not null,
    multiple_selection boolean                  default false                       not null,
    status             varchar(15)              default 'ACTIVE'::character varying not null,
    guid               uuid                     default gen_random_uuid()           not null,
    created_at         timestamp with time zone default CURRENT_TIMESTAMP,
    updated_at         timestamp with time zone default CURRENT_TIMESTAMP
);

alter table catalog.preferencia
    owner to mooi_user;

create function catalog.insert_preferencias_on_profile() returns trigger
    language plpgsql
as
$$
BEGIN
  IF NEW.is_profile THEN
    INSERT INTO catalog.preferencia (
      maestro_id,
      question,
      profile_status,
      multiple_selection,
      status
    ) VALUES
      (NEW.id, 'Question 1', 'U', FALSE, 'ACTIVE'),
      (NEW.id, 'Question 2', 'N', FALSE, 'ACTIVE');
  END IF;

  RETURN NEW;
END;
$$;

alter function catalog.insert_preferencias_on_profile() owner to mooi_user;

create trigger trigger_insert_preferencias
    after insert
    on catalog.maestro
    for each row
execute procedure catalog.insert_preferencias_on_profile();

create function catalog.update_preferencias_on_profile_change() returns trigger
    language plpgsql
as
$$
DECLARE
  prefs_count INTEGER;
BEGIN
  -- Caso 1: de true → false → marcar preferencias como DELETE
  IF OLD.is_profile AND NOT NEW.is_profile THEN
    UPDATE catalog.preferencia
    SET status = 'DELETED'
    WHERE maestro_id = NEW.id;

  -- Caso 2: de false → true
  ELSIF NOT OLD.is_profile AND NEW.is_profile THEN
    SELECT COUNT(*) INTO prefs_count
    FROM catalog.preferencia
    WHERE maestro_id = NEW.id;

    IF prefs_count > 0 THEN
      -- Activar preferencias existentes
      UPDATE catalog.preferencia
      SET status = 'ACTIVE'
      WHERE maestro_id = NEW.id;
    ELSE
      -- Insertar nuevas preferencias
      INSERT INTO catalog.preferencia (
        maestro_id, question, profile_status, multiple_selection, status
      ) VALUES
        (NEW.id, 'Question 1', 'U', FALSE, 'ACTIVE'),
        (NEW.id, 'Question 2', 'N', FALSE, 'ACTIVE');
    END IF;
  END IF;

  RETURN NEW;
END;
$$;

alter function catalog.update_preferencias_on_profile_change() owner to mooi_user;

create trigger trigger_update_preferencias_on_profile_change
    after update
    on catalog.maestro
    for each row
    when (old.is_profile IS DISTINCT FROM new.is_profile)
execute procedure catalog.update_preferencias_on_profile_change();

