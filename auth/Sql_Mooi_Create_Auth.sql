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

create trigger trg_audit_profiles
    after insert or update or delete
    on auth.profiles
    for each row
execute procedure audit.fn_audit_trigger();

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

create trigger trg_audit_roles
    after insert or update or delete
    on auth.roles
    for each row
execute procedure audit.fn_audit_trigger();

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

create trigger trg_audit_users
    after insert or update or delete
    on auth.users
    for each row
execute procedure audit.fn_audit_trigger();

