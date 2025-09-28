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

create table auth.permissions
(
    id          bigserial
        primary key,
    status      varchar(15)              default 'ACTIVE'::character varying not null,
    guid        uuid                     default gen_random_uuid()           not null,
    created_at  timestamp with time zone default CURRENT_TIMESTAMP,
    updated_at  timestamp with time zone default CURRENT_TIMESTAMP,
    code        varchar(30)                                                  not null
        constraint code
            unique,
    name        varchar(50)                                                  not null,
    description text                                                         not null
);

alter table auth.permissions
    owner to mooi_user;

create table auth.profiles
(
    id                      bigserial
        primary key,
    first_name              varchar(68)                                                  not null,
    last_name               varchar(68)                                                  not null,
    profile_image           text,
    identity_document       varchar(18),
    identity_document_image text,
    fodiee                  varchar(20),
    phone                   varchar(18),
    country                 varchar(100),
    country_code            varchar(3),
    dial_code               varchar(10),
    region                  varchar(100),
    city                    varchar(100),
    address                 text,
    status                  varchar(15)              default 'ACTIVE'::character varying not null,
    guid                    uuid                     default gen_random_uuid()           not null,
    created_at              timestamp with time zone default CURRENT_TIMESTAMP,
    updated_at              timestamp with time zone default CURRENT_TIMESTAMP
);

alter table auth.profiles
    owner to mooi_user;

create table auth.roles
(
    id            bigserial
        primary key,
    name          varchar(18)                                                  not null
        unique,
    description   text,
    status        varchar(15)              default 'ACTIVE'::character varying not null,
    guid          uuid                     default gen_random_uuid()           not null,
    created_at    timestamp with time zone default CURRENT_TIMESTAMP,
    updated_at    timestamp with time zone default CURRENT_TIMESTAMP,
    is_manageable boolean                  default true                        not null,
    super_admin   boolean                  default false
);

alter table auth.roles
    owner to mooi_user;

create table auth.users
(
    id         bigserial
        primary key,
    profile_id bigint                                                        not null
        references auth.profiles
            on delete cascade,
    username   varchar(18)                                                   not null,
    password   text                                                          not null,
    email      text                                                          not null
        unique,
    attributes jsonb                    default '{}'::jsonb,
    status     varchar(15)              default 'PENDING'::character varying not null,
    guid       uuid                     default gen_random_uuid()            not null,
    created_at timestamp with time zone default CURRENT_TIMESTAMP,
    updated_at timestamp with time zone default CURRENT_TIMESTAMP
);

alter table auth.users
    owner to mooi_user;

create table auth.email_verification_codes
(
    id         bigserial
        primary key,
    user_id    bigint                                             not null
        references auth.users
            on delete cascade,
    code       text                                               not null,
    expires_at timestamp with time zone default (now() + '00:10:00'::interval),
    used       boolean                  default false,
    guid       uuid                     default gen_random_uuid() not null,
    created_at timestamp with time zone default CURRENT_TIMESTAMP,
    updated_at timestamp with time zone default CURRENT_TIMESTAMP
);

alter table auth.email_verification_codes
    owner to mooi_user;

create table auth.user_role
(
    user_id    bigint                not null
        references auth.users
            on delete cascade,
    role_id    bigint                not null
        references auth.roles
            on delete cascade,
    is_default boolean default false not null,
    primary key (user_id, role_id)
);

alter table auth.user_role
    owner to mooi_user;

create table business.businesses
(
    id                   bigserial
        primary key,
    owner_id             bigint                                                       not null
        references auth.users
            on delete cascade,
    name                 text                                                         not null,
    description          text,
    contact_info         text,
    identity_document    text
        unique,
    category             text,
    category_description text,
    has_app_delivery     boolean,
    payment_methods      text,
    accepts_reservations boolean,
    age_range            text,
    target_population    text,
    low_client_days      text,
    cuisine_type         text,
    average_ticket       text,
    amenities            text,
    alcohol_type         text,
    customer_type        text,
    event_types          text,
    ambiance_type        text,
    promotions           text,
    subscription_type    text                     default 'Freemium'::text,
    status               varchar(15)              default 'ACTIVE'::character varying not null
        constraint businesses_status_check
            check ((status)::text = ANY
                   (ARRAY [('ACTIVE'::character varying)::text, ('INACTIVE'::character varying)::text, ('SUSPENDED'::character varying)::text])),
    guid                 uuid                     default gen_random_uuid()           not null,
    created_at           timestamp with time zone default CURRENT_TIMESTAMP           not null,
    updated_at           timestamp with time zone default CURRENT_TIMESTAMP           not null
);

alter table business.businesses
    owner to mooi_user;

create table business.business_branches
(
    id           bigserial
        primary key,
    business_id  bigint                                                       not null
        references business.businesses
            on delete cascade,
    name         varchar(150)                                                 not null,
    address      varchar(255),
    phone        varchar(30),
    country_id   bigint,
    region_id    bigint,
    latitude     numeric(10, 6),
    longitude    numeric(10, 6),
    opening_time time,
    closing_time time,
    status       varchar(15)              default 'ACTIVE'::character varying not null,
    guid         uuid                     default gen_random_uuid()           not null,
    created_at   timestamp with time zone default CURRENT_TIMESTAMP           not null,
    updated_at   timestamp with time zone default CURRENT_TIMESTAMP           not null
);

alter table business.business_branches
    owner to mooi_user;

create table business.business_images
(
    id          bigserial
        primary key,
    business_id bigint                                                       not null
        references business.businesses
            on delete cascade,
    image_url   text                                                         not null,
    image_type  varchar(20),
    status      varchar(15)              default 'ACTIVE'::character varying not null,
    guid        uuid                     default gen_random_uuid()           not null,
    created_at  timestamp with time zone default CURRENT_TIMESTAMP           not null,
    updated_at  timestamp with time zone default CURRENT_TIMESTAMP           not null
);

alter table business.business_images
    owner to mooi_user;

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
    updated_at  timestamp with time zone default CURRENT_TIMESTAMP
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

create table business.business_preferencia
(
    id             bigserial
        constraint business_preferencia_id
            primary key,
    business_id    bigint                                                       not null
        constraint business_preferencia_fk_01
            references business.businesses
            on delete set null,
    preferencia_id bigint                                                       not null
        constraint business_preferencia_fk_02
            references catalog.preferencia
            on delete set null,
    respuesta      text                                                         not null,
    status         varchar(15)              default 'ACTIVE'::character varying not null,
    created_at     timestamp with time zone default CURRENT_TIMESTAMP           not null,
    updated_at     timestamp with time zone
);

alter table business.business_preferencia
    owner to mooi_user;

create table location.countries
(
    id              bigserial
        primary key,
    name            varchar(55)                                                    not null
        unique,
    locale_name     varchar(2),
    abbreviation    varchar(3),
    currency        varchar(5),
    currency_symbol varchar(5),
    phone_code      varchar(6),
    nationality     varchar(35),
    launch_status   boolean                  default false                         not null,
    status          varchar(15)              default 'INACTIVE'::character varying not null,
    guid            uuid                     default gen_random_uuid()             not null,
    created_at      timestamp with time zone default CURRENT_TIMESTAMP,
    updated_at      timestamp with time zone default CURRENT_TIMESTAMP
);

alter table location.countries
    owner to mooi_user;

create table location.regions
(
    id         bigserial
        primary key,
    country_id bigint                                                       not null
        references location.countries
            on delete cascade,
    name       varchar(55)                                                  not null,
    code       varchar(5)                                                   not null,
    zip_code   varchar(8)                                                   not null,
    status     varchar(15)              default 'ACTIVE'::character varying not null,
    guid       uuid                     default gen_random_uuid()           not null,
    created_at timestamp with time zone default CURRENT_TIMESTAMP,
    updated_at timestamp with time zone default CURRENT_TIMESTAMP
);

alter table location.regions
    owner to mooi_user;

create table shared.notifications
(
    id               bigserial
        primary key,
    guid             uuid        default gen_random_uuid() not null
        constraint notifications_uuid_key
            unique,
    user_id          bigint
                                                           references auth.users
                                                               on delete set null,
    type             varchar(50)                           not null
        constraint notifications_type_check
            check ((type)::text = ANY
                   (ARRAY [('WELCOME'::character varying)::text, ('ACCOUNT_ACTIVATION'::character varying)::text, ('ACCOUNT_RECOVERY'::character varying)::text, ('TABLE_RESERVATION'::character varying)::text, ('BUSINESS_EVENT'::character varying)::text, ('OTHER'::character varying)::text])),
    subject          text                                  not null,
    message          text                                  not null,
    token            text,
    token_expiration timestamp,
    is_read          boolean     default false,
    is_sent          boolean     default false,
    channel          varchar(20) default 'EMAIL'::character varying
        constraint notifications_channel_check
            check ((channel)::text = ANY
                   (ARRAY [('EMAIL'::character varying)::text, ('SMS'::character varying)::text, ('PUSH'::character varying)::text])),
    created_at       timestamp   default now()
);

alter table shared.notifications
    owner to mooi_user;

create index idx_notifications_user_type
    on shared.notifications (user_id, type);

create table ui.menus
(
    id          bigserial
        primary key,
    parent_id   bigint
                                                                             references ui.menus
                                                                                 on delete set null,
    name        varchar(100)                                                 not null
        unique,
    description text,
    icon        varchar(20),
    link        varchar(200)                                                 not null,
    menu_order  integer                  default 0                           not null,
    status      varchar(15)              default 'ACTIVE'::character varying not null,
    guid        uuid                     default gen_random_uuid()           not null,
    created_at  timestamp with time zone default CURRENT_TIMESTAMP,
    updated_at  timestamp with time zone default CURRENT_TIMESTAMP
);

alter table ui.menus
    owner to mooi_user;

create table auth.role_menu_permission
(
    role_id       bigint not null
        constraint fk_role
            references auth.roles
            on delete cascade,
    menu_id       bigint not null
        constraint fk_menu
            references ui.menus
            on delete cascade,
    permission_id bigint not null
        constraint fk_permission
            references auth.permissions
            on delete cascade,
    created_at    timestamp with time zone default now(),
    updated_at    timestamp with time zone default now(),
    primary key (role_id, menu_id, permission_id)
);

alter table auth.role_menu_permission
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

create trigger trg_audit_profiles
    after insert or update or delete
    on auth.profiles
    for each row
execute procedure audit.fn_audit_trigger();

create trigger trg_audit_roles
    after insert or update or delete
    on auth.roles
    for each row
execute procedure audit.fn_audit_trigger();

create trigger trg_audit_users
    after insert or update or delete
    on auth.users
    for each row
execute procedure audit.fn_audit_trigger();

create trigger trg_audit_countries
    after insert or update or delete
    on location.countries
    for each row
execute procedure audit.fn_audit_trigger();

create trigger trg_audit_regions
    after insert or update or delete
    on location.regions
    for each row
execute procedure audit.fn_audit_trigger();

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

