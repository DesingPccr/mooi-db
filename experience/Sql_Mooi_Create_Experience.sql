create sequence experience.experience_config_image_id_experiende_image_seq
    as integer;

alter sequence experience.experience_config_image_id_experiende_image_seq owner to mooi_user;

create table experience.experience
(
    id_experience           bigserial
        constraint pk_experience_id
            primary key,
    id_brach                bigint                not null,
    id_status               integer               not null
        constraint fk_experience_id_status
            references promotions.promotions_status,
    guid                    uuid                  not null,
    creation_date           date                  not null,
    modification_date       date,
    programation_experience boolean,
    ind_repeat_monthly      boolean default false not null,
    ind_accept_terms        boolean,
    experiences_date        date,
    end_day                 date
);

alter table experience.experience
    owner to mooi_user;

create table experience.experience_category
(
    id_experience_category bigserial
        constraint pk_experience_category_id
            primary key,
    desc_category          varchar(200) not null,
    ind_active             boolean      not null,
    creation_date          date         not null,
    modification_date      date,
    end_date               date
);

alter table experience.experience_category
    owner to mooi_user;

create table experience.experience_detail
(
    id_experience              integer      not null
        constraint fk_experience_id_detail
            references experience.experience,
    schedule_date              date,
    experience_title           varchar(200) not null,
    experience_desc            varchar(500),
    id_experience_category     bigint       not null
        constraint fk_experience_id_category
            references experience.experience_category,
    experie_cost               double precision,
    experience_guests_customer bigint,
    experience_limit_customer  boolean      not null,
    experience_member_number   bigint,
    start_time                 time         not null,
    end_time                   time         not null,
    id_experience_detail       bigserial
        constraint pk_experience_id_detail
            primary key,
    ind_schedule               boolean default false
);

alter table experience.experience_detail
    owner to mooi_user;

create table experience.experience_config_day
(
    id_type_config_day   bigint  not null
        constraint fk_experience_config_day_business_id
            references promotions.promotions_config_day,
    id_experience_detail integer not null
        constraint fk_experience_config_day_id_detail
            references experience.experience_detail,
    ind_active           boolean not null,
    creation_day         date    not null,
    end_day              date
);

alter table experience.experience_config_day
    owner to mooi_user;

create table experience.experience_config_image
(
    id_maestro           bigint                                                                                          not null
        constraint fk_experience_config_id_maestro
            references catalog.maestro,
    id_maestro_detalle   bigint                                                                                          not null
        constraint fk_experience_config_id_maestro_det
            references catalog.maestro_det,
    id_experience_detail bigint                                                                                          not null
        constraint fk_experience_config_id_image
            references experience.experience_detail,
    ind_active           boolean default true                                                                            not null,
    creation_date        date                                                                                            not null,
    end_day              date,
    id_experience_image  integer default nextval('experience.experience_config_image_id_experiende_image_seq'::regclass) not null
        constraint pk_experience_config_image_id
            primary key
);

alter table experience.experience_config_image
    owner to mooi_user;

alter sequence experience.experience_config_image_id_experiende_image_seq owned by experience.experience_config_image.id_experience_image;

