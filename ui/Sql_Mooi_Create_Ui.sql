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

