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

