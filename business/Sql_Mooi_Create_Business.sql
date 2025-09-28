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
    category_id          integer,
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
    updated_at           timestamp with time zone default CURRENT_TIMESTAMP           not null,
    giro_comercial_id    integer
);

alter table business.businesses
    owner to mooi_user;

create table business.business_branches
(
    id           bigserial
        primary key,
    business_id  bigint                                                       not null
        constraint business_branches_fk01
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

create table business.business_branch_days
(
    id        bigserial
        primary key,
    branch_id bigint  not null
        references business.business_branches,
    day_id    integer not null,
    unique (branch_id, day_id)
);

alter table business.business_branch_days
    owner to mooi_user;

create table business.business_images
(
    id                bigserial
        primary key,
    business_id       bigint
        references business.businesses
            on delete cascade,
    image_url         text                                                         not null,
    image_type        varchar(20),
    status            varchar(15)              default 'ACTIVE'::character varying not null,
    guid              uuid                     default gen_random_uuid()           not null,
    created_at        timestamp with time zone default CURRENT_TIMESTAMP           not null,
    updated_at        timestamp with time zone default CURRENT_TIMESTAMP           not null,
    image_location    text,
    user_id           bigint,
    categoria_file_id integer
);

alter table business.business_images
    owner to mooi_user;

create table business.business_menu
(
    id                     bigserial
        constraint id
            primary key,
    business_id            bigint                                                       not null
        constraint business_menu_fk01
            references business.businesses
            on delete set null,
    nombre_platillo        varchar(50)                                                  not null,
    imagen_platillo        text                                                         not null,
    precio                 numeric(8, 2)                                                not null,
    categoria_menu_id      integer                                                      not null,
    descripcion            text,
    disponible_desde       timestamp,
    disponible_hasta       timestamp,
    tiempo_preparacion_min integer,
    cantidad_personas      integer,
    cantidad_calorias      integer,
    ingradientes           jsonb                                                        not null,
    status                 varchar(15)              default 'ACTIVE'::character varying not null,
    guid                   uuid                     default gen_random_uuid()           not null,
    created_at             timestamp with time zone default CURRENT_TIMESTAMP,
    updated_at             timestamp with time zone default CURRENT_TIMESTAMP,
    dias_disponibles       jsonb
);

alter table business.business_menu
    owner to mooi_user;

create table business.business_menu_branch
(
    id                   bigserial
        primary key,
    business_branches_id bigint                                                       not null
        constraint business_menu_branch_fk01
            references business.business_branches
            on delete set null,
    business_menu_id     bigint                                                       not null
        constraint business_menu_branch_fk02
            references business.business_menu
            on delete set null,
    status               varchar(15)              default 'ACTIVE'::character varying not null,
    guid                 uuid                     default gen_random_uuid()           not null,
    created_at           timestamp with time zone default CURRENT_TIMESTAMP,
    updated_at           timestamp with time zone default CURRENT_TIMESTAMP
);

alter table business.business_menu_branch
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

