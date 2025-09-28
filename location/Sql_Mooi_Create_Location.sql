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

create trigger trg_audit_countries
    after insert or update or delete
    on location.countries
    for each row
execute procedure audit.fn_audit_trigger();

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

create trigger trg_audit_regions
    after insert or update or delete
    on location.regions
    for each row
execute procedure audit.fn_audit_trigger();

