create table media.config_files
(
    id            bigserial
        primary key,
    businesses_id bigint
        constraint config_files_fk01
            references business.businesses
            on delete set null,
    users_id      bigint
        constraint config_files_fk02
            references auth.users
            on delete set null,
    type_file_id  integer                                                      not null
        constraint config_files_fk03
            references catalog.maestro_det
            on delete set null,
    image_url     text                                                         not null,
    status        varchar(15)              default 'ACTIVE'::character varying not null,
    guid          uuid                     default gen_random_uuid()           not null,
    created_at    timestamp with time zone default CURRENT_TIMESTAMP           not null,
    updated_at    timestamp with time zone default CURRENT_TIMESTAMP           not null
);

alter table media.config_files
    owner to mooi_user;

