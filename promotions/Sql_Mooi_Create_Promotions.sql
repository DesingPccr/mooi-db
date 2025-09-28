create table promotions.promotions_type_customer
(
    id_type_customer  bigint       not null
        constraint pk_id_customer
            primary key,
    desc_customer     varchar(100) not null,
    ind_activo        integer      not null,
    modification_date date,
    creation_date     date         not null,
    end_date          date
);

alter table promotions.promotions_type_customer
    owner to mooi_user;

create table promotions.promotions_config_day
(
    id_type_config_day bigint       not null
        constraint pk_media_id_config
            primary key,
    desc_config_day    varchar(100) not null,
    ind_active         boolean      not null,
    creation_date      date         not null,
    modification_date  date,
    end_date           date
);

alter table promotions.promotions_config_day
    owner to mooi_user;

create table promotions.promotions_status
(
    desc_status       varchar(200) not null,
    ind_active        boolean      not null,
    creation_date     date         not null,
    modification_date date,
    end_date          date,
    id_status         bigserial
        constraint pk_promotions_status_id
            primary key
);

alter table promotions.promotions_status
    owner to mooi_user;

create table promotions.promotions
(
    id_promotions      bigserial
        constraint te_mooiapi_promotions_pk
            primary key,
    modification_date  date,
    id_branch          bigint not null,
    id_status          bigint not null
        constraint fk_promotions_id_status
            references promotions.promotions_status,
    guid               uuid,
    id_images          bigint
        constraint fk_promotions_id_media_images
            references media.config_files,
    creation_date      date   not null,
    ind_active         boolean default true,
    ind_repeat_monthly boolean
);

alter table promotions.promotions
    owner to mooi_user;

create table promotions.promotions_detalle
(
    id_promotions    bigint       not null
        constraint pk_promotions_id
            references promotions.promotions,
    promotions_title varchar(200) not null,
    promotions_desc  varchar(500) not null,
    id_type_customer bigint       not null
        constraint fk_promotions_id_det
            references promotions.promotions_type_customer,
    start_day        date         not null,
    end_day          date         not null,
    end_time         time         not null,
    start_time       time         not null
);

alter table promotions.promotions_detalle
    owner to mooi_user;

create table promotions.promotions_config_day_business
(
    id_type_config_day     bigint                    not null
        constraint fk_promotions_config_day_business_id
            references promotions.promotions_config_day,
    id_promotions          integer                   not null
        constraint fk_promotions_config_day_business_id_pro
            references promotions.promotions,
    id_config_day_business bigserial
        constraint pk_promotions_config_day_business_id
            primary key,
    creation_date          date default CURRENT_DATE not null
);

alter table promotions.promotions_config_day_business
    owner to mooi_user;

