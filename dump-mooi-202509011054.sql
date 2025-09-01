--
-- PostgreSQL database cluster dump
--

-- Started on 2025-09-01 10:54:03 -05

SET default_transaction_read_only = off;

SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;

--
-- Roles
--

CREATE ROLE mooi_user;
ALTER ROLE mooi_user WITH SUPERUSER INHERIT CREATEROLE CREATEDB LOGIN REPLICATION BYPASSRLS;

--
-- User Configurations
--








--
-- Databases
--

--
-- Database "template1" dump
--

\connect template1

--
-- PostgreSQL database dump
--

-- Dumped from database version 15.14 (Debian 15.14-1.pgdg13+1)
-- Dumped by pg_dump version 17.4

-- Started on 2025-09-01 10:54:03 -05

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

-- Completed on 2025-09-01 10:54:03 -05

--
-- PostgreSQL database dump complete
--

--
-- Database "mooi" dump
--

--
-- PostgreSQL database dump
--

-- Dumped from database version 15.14 (Debian 15.14-1.pgdg13+1)
-- Dumped by pg_dump version 17.4

-- Started on 2025-09-01 10:54:03 -05

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- TOC entry 3658 (class 1262 OID 16384)
-- Name: mooi; Type: DATABASE; Schema: -; Owner: mooi_user
--

CREATE DATABASE mooi WITH TEMPLATE = template0 ENCODING = 'UTF8' LOCALE_PROVIDER = libc LOCALE = 'en_US.utf8';


ALTER DATABASE mooi OWNER TO mooi_user;

\connect mooi

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- TOC entry 6 (class 2615 OID 24577)
-- Name: audit; Type: SCHEMA; Schema: -; Owner: mooi_user
--

CREATE SCHEMA audit;


ALTER SCHEMA audit OWNER TO mooi_user;

--
-- TOC entry 7 (class 2615 OID 24578)
-- Name: auth; Type: SCHEMA; Schema: -; Owner: mooi_user
--

CREATE SCHEMA auth;


ALTER SCHEMA auth OWNER TO mooi_user;

--
-- TOC entry 8 (class 2615 OID 24579)
-- Name: business; Type: SCHEMA; Schema: -; Owner: mooi_user
--

CREATE SCHEMA business;


ALTER SCHEMA business OWNER TO mooi_user;

--
-- TOC entry 9 (class 2615 OID 24580)
-- Name: catalog; Type: SCHEMA; Schema: -; Owner: mooi_user
--

CREATE SCHEMA catalog;


ALTER SCHEMA catalog OWNER TO mooi_user;

--
-- TOC entry 10 (class 2615 OID 24581)
-- Name: location; Type: SCHEMA; Schema: -; Owner: mooi_user
--

CREATE SCHEMA location;


ALTER SCHEMA location OWNER TO mooi_user;

--
-- TOC entry 11 (class 2615 OID 24582)
-- Name: shared; Type: SCHEMA; Schema: -; Owner: mooi_user
--

CREATE SCHEMA shared;


ALTER SCHEMA shared OWNER TO mooi_user;

--
-- TOC entry 12 (class 2615 OID 24583)
-- Name: social; Type: SCHEMA; Schema: -; Owner: mooi_user
--

CREATE SCHEMA social;


ALTER SCHEMA social OWNER TO mooi_user;

--
-- TOC entry 13 (class 2615 OID 24584)
-- Name: subscription; Type: SCHEMA; Schema: -; Owner: mooi_user
--

CREATE SCHEMA subscription;


ALTER SCHEMA subscription OWNER TO mooi_user;

--
-- TOC entry 14 (class 2615 OID 24585)
-- Name: ui; Type: SCHEMA; Schema: -; Owner: mooi_user
--

CREATE SCHEMA ui;


ALTER SCHEMA ui OWNER TO mooi_user;

--
-- TOC entry 259 (class 1255 OID 24610)
-- Name: fn_audit_trigger(); Type: FUNCTION; Schema: audit; Owner: mooi_user
--

CREATE FUNCTION audit.fn_audit_trigger() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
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


ALTER FUNCTION audit.fn_audit_trigger() OWNER TO mooi_user;

--
-- TOC entry 260 (class 1255 OID 73729)
-- Name: insert_preferencias_on_profile(); Type: FUNCTION; Schema: catalog; Owner: mooi_user
--

CREATE FUNCTION catalog.insert_preferencias_on_profile() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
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


ALTER FUNCTION catalog.insert_preferencias_on_profile() OWNER TO mooi_user;

--
-- TOC entry 272 (class 1255 OID 73731)
-- Name: update_preferencias_on_profile_change(); Type: FUNCTION; Schema: catalog; Owner: mooi_user
--

CREATE FUNCTION catalog.update_preferencias_on_profile_change() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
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


ALTER FUNCTION catalog.update_preferencias_on_profile_change() OWNER TO mooi_user;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 224 (class 1259 OID 24587)
-- Name: audit_log; Type: TABLE; Schema: audit; Owner: mooi_user
--

CREATE TABLE audit.audit_log (
    id bigint NOT NULL,
    table_name text NOT NULL,
    operation text NOT NULL,
    record_id text,
    user_id uuid,
    old_data jsonb,
    new_data jsonb,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE audit.audit_log OWNER TO mooi_user;

--
-- TOC entry 223 (class 1259 OID 24586)
-- Name: audit_log_id_seq; Type: SEQUENCE; Schema: audit; Owner: mooi_user
--

CREATE SEQUENCE audit.audit_log_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE audit.audit_log_id_seq OWNER TO mooi_user;

--
-- TOC entry 3659 (class 0 OID 0)
-- Dependencies: 223
-- Name: audit_log_id_seq; Type: SEQUENCE OWNED BY; Schema: audit; Owner: mooi_user
--

ALTER SEQUENCE audit.audit_log_id_seq OWNED BY audit.audit_log.id;


--
-- TOC entry 249 (class 1259 OID 49171)
-- Name: email_verification_codes; Type: TABLE; Schema: auth; Owner: mooi_user
--

CREATE TABLE auth.email_verification_codes (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    code text NOT NULL,
    expires_at timestamp with time zone DEFAULT (now() + '00:10:00'::interval),
    used boolean DEFAULT false,
    guid uuid DEFAULT gen_random_uuid() NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE auth.email_verification_codes OWNER TO mooi_user;

--
-- TOC entry 248 (class 1259 OID 49170)
-- Name: email_verification_codes_id_seq; Type: SEQUENCE; Schema: auth; Owner: mooi_user
--

CREATE SEQUENCE auth.email_verification_codes_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE auth.email_verification_codes_id_seq OWNER TO mooi_user;

--
-- TOC entry 3660 (class 0 OID 0)
-- Dependencies: 248
-- Name: email_verification_codes_id_seq; Type: SEQUENCE OWNED BY; Schema: auth; Owner: mooi_user
--

ALTER SEQUENCE auth.email_verification_codes_id_seq OWNED BY auth.email_verification_codes.id;


--
-- TOC entry 236 (class 1259 OID 24687)
-- Name: permissions; Type: TABLE; Schema: auth; Owner: mooi_user
--

CREATE TABLE auth.permissions (
    id bigint NOT NULL,
    status character varying(15) DEFAULT 'ACTIVE'::character varying NOT NULL,
    guid uuid DEFAULT gen_random_uuid() NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    code character varying(30) NOT NULL,
    name character varying(50) NOT NULL,
    description text NOT NULL
);


ALTER TABLE auth.permissions OWNER TO mooi_user;

--
-- TOC entry 235 (class 1259 OID 24686)
-- Name: permissions_id_seq; Type: SEQUENCE; Schema: auth; Owner: mooi_user
--

CREATE SEQUENCE auth.permissions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE auth.permissions_id_seq OWNER TO mooi_user;

--
-- TOC entry 3661 (class 0 OID 0)
-- Dependencies: 235
-- Name: permissions_id_seq; Type: SEQUENCE OWNED BY; Schema: auth; Owner: mooi_user
--

ALTER SEQUENCE auth.permissions_id_seq OWNED BY auth.permissions.id;


--
-- TOC entry 240 (class 1259 OID 24732)
-- Name: profiles; Type: TABLE; Schema: auth; Owner: mooi_user
--

CREATE TABLE auth.profiles (
    id bigint NOT NULL,
    first_name character varying(68) NOT NULL,
    last_name character varying(68) NOT NULL,
    profile_image text,
    identity_document character varying(18),
    identity_document_image text,
    fodiee character varying(20),
    phone character varying(18),
    country character varying(100),
    country_code character varying(3),
    dial_code character varying(10),
    region character varying(100),
    city character varying(100),
    address text,
    status character varying(15) DEFAULT 'ACTIVE'::character varying NOT NULL,
    guid uuid DEFAULT gen_random_uuid() NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE auth.profiles OWNER TO mooi_user;

--
-- TOC entry 239 (class 1259 OID 24731)
-- Name: profiles_id_seq; Type: SEQUENCE; Schema: auth; Owner: mooi_user
--

CREATE SEQUENCE auth.profiles_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE auth.profiles_id_seq OWNER TO mooi_user;

--
-- TOC entry 3662 (class 0 OID 0)
-- Dependencies: 239
-- Name: profiles_id_seq; Type: SEQUENCE OWNED BY; Schema: auth; Owner: mooi_user
--

ALTER SEQUENCE auth.profiles_id_seq OWNED BY auth.profiles.id;


--
-- TOC entry 256 (class 1259 OID 98336)
-- Name: role_menu_permission; Type: TABLE; Schema: auth; Owner: mooi_user
--

CREATE TABLE auth.role_menu_permission (
    role_id bigint NOT NULL,
    menu_id bigint NOT NULL,
    permission_id bigint NOT NULL,
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now()
);


ALTER TABLE auth.role_menu_permission OWNER TO mooi_user;

--
-- TOC entry 238 (class 1259 OID 24701)
-- Name: roles; Type: TABLE; Schema: auth; Owner: mooi_user
--

CREATE TABLE auth.roles (
    id bigint NOT NULL,
    name character varying(18) NOT NULL,
    description text,
    status character varying(15) DEFAULT 'ACTIVE'::character varying NOT NULL,
    guid uuid DEFAULT gen_random_uuid() NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    is_manageable boolean DEFAULT true NOT NULL,
    super_admin boolean DEFAULT false
);


ALTER TABLE auth.roles OWNER TO mooi_user;

--
-- TOC entry 237 (class 1259 OID 24700)
-- Name: roles_id_seq; Type: SEQUENCE; Schema: auth; Owner: mooi_user
--

CREATE SEQUENCE auth.roles_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE auth.roles_id_seq OWNER TO mooi_user;

--
-- TOC entry 3663 (class 0 OID 0)
-- Dependencies: 237
-- Name: roles_id_seq; Type: SEQUENCE OWNED BY; Schema: auth; Owner: mooi_user
--

ALTER SEQUENCE auth.roles_id_seq OWNED BY auth.roles.id;


--
-- TOC entry 243 (class 1259 OID 24767)
-- Name: user_role; Type: TABLE; Schema: auth; Owner: mooi_user
--

CREATE TABLE auth.user_role (
    user_id bigint NOT NULL,
    role_id bigint NOT NULL,
    is_default boolean DEFAULT false NOT NULL
);


ALTER TABLE auth.user_role OWNER TO mooi_user;

--
-- TOC entry 242 (class 1259 OID 24746)
-- Name: users; Type: TABLE; Schema: auth; Owner: mooi_user
--

CREATE TABLE auth.users (
    id bigint NOT NULL,
    profile_id bigint NOT NULL,
    username character varying(18) NOT NULL,
    password text NOT NULL,
    email text NOT NULL,
    attributes jsonb DEFAULT '{}'::jsonb,
    status character varying(15) DEFAULT 'PENDING'::character varying NOT NULL,
    guid uuid DEFAULT gen_random_uuid() NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE auth.users OWNER TO mooi_user;

--
-- TOC entry 241 (class 1259 OID 24745)
-- Name: users_id_seq; Type: SEQUENCE; Schema: auth; Owner: mooi_user
--

CREATE SEQUENCE auth.users_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE auth.users_id_seq OWNER TO mooi_user;

--
-- TOC entry 3664 (class 0 OID 0)
-- Dependencies: 241
-- Name: users_id_seq; Type: SEQUENCE OWNED BY; Schema: auth; Owner: mooi_user
--

ALTER SEQUENCE auth.users_id_seq OWNED BY auth.users.id;


--
-- TOC entry 253 (class 1259 OID 81963)
-- Name: business_branches; Type: TABLE; Schema: business; Owner: mooi_user
--

CREATE TABLE business.business_branches (
    id bigint NOT NULL,
    business_id bigint NOT NULL,
    name character varying(150) NOT NULL,
    address character varying(255),
    phone character varying(30),
    country_id bigint,
    region_id bigint,
    latitude numeric(10,6),
    longitude numeric(10,6),
    opening_time time without time zone,
    closing_time time without time zone,
    status character varying(15) DEFAULT 'ACTIVE'::character varying NOT NULL,
    guid uuid DEFAULT gen_random_uuid() NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE business.business_branches OWNER TO mooi_user;

--
-- TOC entry 252 (class 1259 OID 81962)
-- Name: business_branches_id_seq; Type: SEQUENCE; Schema: business; Owner: mooi_user
--

CREATE SEQUENCE business.business_branches_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE business.business_branches_id_seq OWNER TO mooi_user;

--
-- TOC entry 3665 (class 0 OID 0)
-- Dependencies: 252
-- Name: business_branches_id_seq; Type: SEQUENCE OWNED BY; Schema: business; Owner: mooi_user
--

ALTER SEQUENCE business.business_branches_id_seq OWNED BY business.business_branches.id;


--
-- TOC entry 255 (class 1259 OID 81996)
-- Name: business_images; Type: TABLE; Schema: business; Owner: mooi_user
--

CREATE TABLE business.business_images (
    id bigint NOT NULL,
    business_id bigint NOT NULL,
    image_url text NOT NULL,
    image_type character varying(20),
    status character varying(15) DEFAULT 'ACTIVE'::character varying NOT NULL,
    guid uuid DEFAULT gen_random_uuid() NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE business.business_images OWNER TO mooi_user;

--
-- TOC entry 254 (class 1259 OID 81995)
-- Name: business_images_id_seq; Type: SEQUENCE; Schema: business; Owner: mooi_user
--

CREATE SEQUENCE business.business_images_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE business.business_images_id_seq OWNER TO mooi_user;

--
-- TOC entry 3666 (class 0 OID 0)
-- Dependencies: 254
-- Name: business_images_id_seq; Type: SEQUENCE OWNED BY; Schema: business; Owner: mooi_user
--

ALTER SEQUENCE business.business_images_id_seq OWNED BY business.business_images.id;


--
-- TOC entry 258 (class 1259 OID 114690)
-- Name: business_preferencia; Type: TABLE; Schema: business; Owner: mooi_user
--

CREATE TABLE business.business_preferencia (
    id bigint NOT NULL,
    business_id bigint NOT NULL,
    preferencia_id bigint NOT NULL,
    respuesta text NOT NULL,
    status character varying(15) DEFAULT 'ACTIVE'::character varying NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone
);


ALTER TABLE business.business_preferencia OWNER TO mooi_user;

--
-- TOC entry 257 (class 1259 OID 114689)
-- Name: business_preferencia_id_seq; Type: SEQUENCE; Schema: business; Owner: mooi_user
--

CREATE SEQUENCE business.business_preferencia_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE business.business_preferencia_id_seq OWNER TO mooi_user;

--
-- TOC entry 3667 (class 0 OID 0)
-- Dependencies: 257
-- Name: business_preferencia_id_seq; Type: SEQUENCE OWNED BY; Schema: business; Owner: mooi_user
--

ALTER SEQUENCE business.business_preferencia_id_seq OWNED BY business.business_preferencia.id;


--
-- TOC entry 251 (class 1259 OID 81941)
-- Name: businesses; Type: TABLE; Schema: business; Owner: mooi_user
--

CREATE TABLE business.businesses (
    id bigint NOT NULL,
    owner_id bigint NOT NULL,
    name text NOT NULL,
    description text,
    contact_info text,
    identity_document text,
    category text,
    category_description text,
    has_app_delivery boolean,
    payment_methods text,
    accepts_reservations boolean,
    age_range text,
    target_population text,
    low_client_days text,
    cuisine_type text,
    average_ticket text,
    amenities text,
    alcohol_type text,
    customer_type text,
    event_types text,
    ambiance_type text,
    promotions text,
    subscription_type text DEFAULT 'Freemium'::text,
    status character varying(15) DEFAULT 'ACTIVE'::character varying NOT NULL,
    guid uuid DEFAULT gen_random_uuid() NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT businesses_status_check CHECK (((status)::text = ANY ((ARRAY['ACTIVE'::character varying, 'INACTIVE'::character varying, 'SUSPENDED'::character varying])::text[])))
);


ALTER TABLE business.businesses OWNER TO mooi_user;

--
-- TOC entry 250 (class 1259 OID 81940)
-- Name: businesses_id_seq; Type: SEQUENCE; Schema: business; Owner: mooi_user
--

CREATE SEQUENCE business.businesses_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE business.businesses_id_seq OWNER TO mooi_user;

--
-- TOC entry 3668 (class 0 OID 0)
-- Dependencies: 250
-- Name: businesses_id_seq; Type: SEQUENCE OWNED BY; Schema: business; Owner: mooi_user
--

ALTER SEQUENCE business.businesses_id_seq OWNED BY business.businesses.id;


--
-- TOC entry 226 (class 1259 OID 24597)
-- Name: maestro; Type: TABLE; Schema: catalog; Owner: mooi_user
--

CREATE TABLE catalog.maestro (
    id bigint NOT NULL,
    name character varying(45) NOT NULL,
    is_profile boolean DEFAULT false NOT NULL,
    status character varying(15) DEFAULT 'ACTIVE'::character varying NOT NULL,
    guid uuid DEFAULT gen_random_uuid() NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE catalog.maestro OWNER TO mooi_user;

--
-- TOC entry 228 (class 1259 OID 24614)
-- Name: maestro_det; Type: TABLE; Schema: catalog; Owner: mooi_user
--

CREATE TABLE catalog.maestro_det (
    id bigint NOT NULL,
    maestro_id bigint NOT NULL,
    name text NOT NULL,
    description text,
    status character varying(15) DEFAULT 'ACTIVE'::character varying NOT NULL,
    guid uuid DEFAULT gen_random_uuid() NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE catalog.maestro_det OWNER TO mooi_user;

--
-- TOC entry 227 (class 1259 OID 24613)
-- Name: maestro_det_id_seq; Type: SEQUENCE; Schema: catalog; Owner: mooi_user
--

CREATE SEQUENCE catalog.maestro_det_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE catalog.maestro_det_id_seq OWNER TO mooi_user;

--
-- TOC entry 3669 (class 0 OID 0)
-- Dependencies: 227
-- Name: maestro_det_id_seq; Type: SEQUENCE OWNED BY; Schema: catalog; Owner: mooi_user
--

ALTER SEQUENCE catalog.maestro_det_id_seq OWNED BY catalog.maestro_det.id;


--
-- TOC entry 225 (class 1259 OID 24596)
-- Name: maestro_id_seq; Type: SEQUENCE; Schema: catalog; Owner: mooi_user
--

CREATE SEQUENCE catalog.maestro_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE catalog.maestro_id_seq OWNER TO mooi_user;

--
-- TOC entry 3670 (class 0 OID 0)
-- Dependencies: 225
-- Name: maestro_id_seq; Type: SEQUENCE OWNED BY; Schema: catalog; Owner: mooi_user
--

ALTER SEQUENCE catalog.maestro_id_seq OWNED BY catalog.maestro.id;


--
-- TOC entry 230 (class 1259 OID 24633)
-- Name: preferencia; Type: TABLE; Schema: catalog; Owner: mooi_user
--

CREATE TABLE catalog.preferencia (
    id bigint NOT NULL,
    maestro_id bigint NOT NULL,
    question character varying(125) NOT NULL,
    profile_status character(1) DEFAULT 'U'::text NOT NULL,
    multiple_selection boolean DEFAULT false NOT NULL,
    status character varying(15) DEFAULT 'ACTIVE'::character varying NOT NULL,
    guid uuid DEFAULT gen_random_uuid() NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE catalog.preferencia OWNER TO mooi_user;

--
-- TOC entry 229 (class 1259 OID 24632)
-- Name: preferencia_id_seq; Type: SEQUENCE; Schema: catalog; Owner: mooi_user
--

CREATE SEQUENCE catalog.preferencia_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE catalog.preferencia_id_seq OWNER TO mooi_user;

--
-- TOC entry 3671 (class 0 OID 0)
-- Dependencies: 229
-- Name: preferencia_id_seq; Type: SEQUENCE OWNED BY; Schema: catalog; Owner: mooi_user
--

ALTER SEQUENCE catalog.preferencia_id_seq OWNED BY catalog.preferencia.id;


--
-- TOC entry 232 (class 1259 OID 24653)
-- Name: countries; Type: TABLE; Schema: location; Owner: mooi_user
--

CREATE TABLE location.countries (
    id bigint NOT NULL,
    name character varying(55) NOT NULL,
    locale_name character varying(2),
    abbreviation character varying(3),
    currency character varying(5),
    currency_symbol character varying(5),
    phone_code character varying(6),
    nationality character varying(35),
    launch_status boolean DEFAULT false NOT NULL,
    status character varying(15) DEFAULT 'INACTIVE'::character varying NOT NULL,
    guid uuid DEFAULT gen_random_uuid() NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE location.countries OWNER TO mooi_user;

--
-- TOC entry 231 (class 1259 OID 24652)
-- Name: countries_id_seq; Type: SEQUENCE; Schema: location; Owner: mooi_user
--

CREATE SEQUENCE location.countries_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE location.countries_id_seq OWNER TO mooi_user;

--
-- TOC entry 3672 (class 0 OID 0)
-- Dependencies: 231
-- Name: countries_id_seq; Type: SEQUENCE OWNED BY; Schema: location; Owner: mooi_user
--

ALTER SEQUENCE location.countries_id_seq OWNED BY location.countries.id;


--
-- TOC entry 234 (class 1259 OID 24670)
-- Name: regions; Type: TABLE; Schema: location; Owner: mooi_user
--

CREATE TABLE location.regions (
    id bigint NOT NULL,
    country_id bigint NOT NULL,
    name character varying(55) NOT NULL,
    code character varying(5) NOT NULL,
    zip_code character varying(8) NOT NULL,
    status character varying(15) DEFAULT 'ACTIVE'::character varying NOT NULL,
    guid uuid DEFAULT gen_random_uuid() NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE location.regions OWNER TO mooi_user;

--
-- TOC entry 233 (class 1259 OID 24669)
-- Name: regions_id_seq; Type: SEQUENCE; Schema: location; Owner: mooi_user
--

CREATE SEQUENCE location.regions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE location.regions_id_seq OWNER TO mooi_user;

--
-- TOC entry 3673 (class 0 OID 0)
-- Dependencies: 233
-- Name: regions_id_seq; Type: SEQUENCE OWNED BY; Schema: location; Owner: mooi_user
--

ALTER SEQUENCE location.regions_id_seq OWNED BY location.regions.id;


--
-- TOC entry 247 (class 1259 OID 40980)
-- Name: notifications; Type: TABLE; Schema: shared; Owner: mooi_user
--

CREATE TABLE shared.notifications (
    id bigint NOT NULL,
    guid uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id bigint,
    type character varying(50) NOT NULL,
    subject text NOT NULL,
    message text NOT NULL,
    token text,
    token_expiration timestamp without time zone,
    is_read boolean DEFAULT false,
    is_sent boolean DEFAULT false,
    channel character varying(20) DEFAULT 'EMAIL'::character varying,
    created_at timestamp without time zone DEFAULT now(),
    CONSTRAINT notifications_channel_check CHECK (((channel)::text = ANY ((ARRAY['EMAIL'::character varying, 'SMS'::character varying, 'PUSH'::character varying])::text[]))),
    CONSTRAINT notifications_type_check CHECK (((type)::text = ANY ((ARRAY['WELCOME'::character varying, 'ACCOUNT_ACTIVATION'::character varying, 'ACCOUNT_RECOVERY'::character varying, 'TABLE_RESERVATION'::character varying, 'BUSINESS_EVENT'::character varying, 'OTHER'::character varying])::text[])))
);


ALTER TABLE shared.notifications OWNER TO mooi_user;

--
-- TOC entry 246 (class 1259 OID 40979)
-- Name: notifications_id_seq; Type: SEQUENCE; Schema: shared; Owner: mooi_user
--

CREATE SEQUENCE shared.notifications_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE shared.notifications_id_seq OWNER TO mooi_user;

--
-- TOC entry 3674 (class 0 OID 0)
-- Dependencies: 246
-- Name: notifications_id_seq; Type: SEQUENCE OWNED BY; Schema: shared; Owner: mooi_user
--

ALTER SEQUENCE shared.notifications_id_seq OWNED BY shared.notifications.id;


--
-- TOC entry 245 (class 1259 OID 24785)
-- Name: menus; Type: TABLE; Schema: ui; Owner: mooi_user
--

CREATE TABLE ui.menus (
    id bigint NOT NULL,
    parent_id bigint,
    name character varying(100) NOT NULL,
    description text,
    icon character varying(20),
    link character varying(200) NOT NULL,
    menu_order integer DEFAULT 0 NOT NULL,
    status character varying(15) DEFAULT 'ACTIVE'::character varying NOT NULL,
    guid uuid DEFAULT gen_random_uuid() NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE ui.menus OWNER TO mooi_user;

--
-- TOC entry 244 (class 1259 OID 24784)
-- Name: menus_id_seq; Type: SEQUENCE; Schema: ui; Owner: mooi_user
--

CREATE SEQUENCE ui.menus_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ui.menus_id_seq OWNER TO mooi_user;

--
-- TOC entry 3675 (class 0 OID 0)
-- Dependencies: 244
-- Name: menus_id_seq; Type: SEQUENCE OWNED BY; Schema: ui; Owner: mooi_user
--

ALTER SEQUENCE ui.menus_id_seq OWNED BY ui.menus.id;


--
-- TOC entry 3299 (class 2604 OID 24590)
-- Name: audit_log id; Type: DEFAULT; Schema: audit; Owner: mooi_user
--

ALTER TABLE ONLY audit.audit_log ALTER COLUMN id SET DEFAULT nextval('audit.audit_log_id_seq'::regclass);


--
-- TOC entry 3366 (class 2604 OID 49174)
-- Name: email_verification_codes id; Type: DEFAULT; Schema: auth; Owner: mooi_user
--

ALTER TABLE ONLY auth.email_verification_codes ALTER COLUMN id SET DEFAULT nextval('auth.email_verification_codes_id_seq'::regclass);


--
-- TOC entry 3330 (class 2604 OID 24690)
-- Name: permissions id; Type: DEFAULT; Schema: auth; Owner: mooi_user
--

ALTER TABLE ONLY auth.permissions ALTER COLUMN id SET DEFAULT nextval('auth.permissions_id_seq'::regclass);


--
-- TOC entry 3342 (class 2604 OID 24735)
-- Name: profiles id; Type: DEFAULT; Schema: auth; Owner: mooi_user
--

ALTER TABLE ONLY auth.profiles ALTER COLUMN id SET DEFAULT nextval('auth.profiles_id_seq'::regclass);


--
-- TOC entry 3335 (class 2604 OID 24704)
-- Name: roles id; Type: DEFAULT; Schema: auth; Owner: mooi_user
--

ALTER TABLE ONLY auth.roles ALTER COLUMN id SET DEFAULT nextval('auth.roles_id_seq'::regclass);


--
-- TOC entry 3347 (class 2604 OID 24749)
-- Name: users id; Type: DEFAULT; Schema: auth; Owner: mooi_user
--

ALTER TABLE ONLY auth.users ALTER COLUMN id SET DEFAULT nextval('auth.users_id_seq'::regclass);


--
-- TOC entry 3378 (class 2604 OID 81966)
-- Name: business_branches id; Type: DEFAULT; Schema: business; Owner: mooi_user
--

ALTER TABLE ONLY business.business_branches ALTER COLUMN id SET DEFAULT nextval('business.business_branches_id_seq'::regclass);


--
-- TOC entry 3383 (class 2604 OID 81999)
-- Name: business_images id; Type: DEFAULT; Schema: business; Owner: mooi_user
--

ALTER TABLE ONLY business.business_images ALTER COLUMN id SET DEFAULT nextval('business.business_images_id_seq'::regclass);


--
-- TOC entry 3390 (class 2604 OID 114693)
-- Name: business_preferencia id; Type: DEFAULT; Schema: business; Owner: mooi_user
--

ALTER TABLE ONLY business.business_preferencia ALTER COLUMN id SET DEFAULT nextval('business.business_preferencia_id_seq'::regclass);


--
-- TOC entry 3372 (class 2604 OID 81944)
-- Name: businesses id; Type: DEFAULT; Schema: business; Owner: mooi_user
--

ALTER TABLE ONLY business.businesses ALTER COLUMN id SET DEFAULT nextval('business.businesses_id_seq'::regclass);


--
-- TOC entry 3301 (class 2604 OID 24600)
-- Name: maestro id; Type: DEFAULT; Schema: catalog; Owner: mooi_user
--

ALTER TABLE ONLY catalog.maestro ALTER COLUMN id SET DEFAULT nextval('catalog.maestro_id_seq'::regclass);


--
-- TOC entry 3307 (class 2604 OID 24617)
-- Name: maestro_det id; Type: DEFAULT; Schema: catalog; Owner: mooi_user
--

ALTER TABLE ONLY catalog.maestro_det ALTER COLUMN id SET DEFAULT nextval('catalog.maestro_det_id_seq'::regclass);


--
-- TOC entry 3312 (class 2604 OID 24636)
-- Name: preferencia id; Type: DEFAULT; Schema: catalog; Owner: mooi_user
--

ALTER TABLE ONLY catalog.preferencia ALTER COLUMN id SET DEFAULT nextval('catalog.preferencia_id_seq'::regclass);


--
-- TOC entry 3319 (class 2604 OID 24656)
-- Name: countries id; Type: DEFAULT; Schema: location; Owner: mooi_user
--

ALTER TABLE ONLY location.countries ALTER COLUMN id SET DEFAULT nextval('location.countries_id_seq'::regclass);


--
-- TOC entry 3325 (class 2604 OID 24673)
-- Name: regions id; Type: DEFAULT; Schema: location; Owner: mooi_user
--

ALTER TABLE ONLY location.regions ALTER COLUMN id SET DEFAULT nextval('location.regions_id_seq'::regclass);


--
-- TOC entry 3360 (class 2604 OID 40983)
-- Name: notifications id; Type: DEFAULT; Schema: shared; Owner: mooi_user
--

ALTER TABLE ONLY shared.notifications ALTER COLUMN id SET DEFAULT nextval('shared.notifications_id_seq'::regclass);


--
-- TOC entry 3354 (class 2604 OID 24788)
-- Name: menus id; Type: DEFAULT; Schema: ui; Owner: mooi_user
--

ALTER TABLE ONLY ui.menus ALTER COLUMN id SET DEFAULT nextval('ui.menus_id_seq'::regclass);


--
-- TOC entry 3618 (class 0 OID 24587)
-- Dependencies: 224
-- Data for Name: audit_log; Type: TABLE DATA; Schema: audit; Owner: mooi_user
--

COPY audit.audit_log (id, table_name, operation, record_id, user_id, old_data, new_data, created_at) FROM stdin;
1	roles	INSERT	1	\N	\N	{"id": 1, "guid": "af9d17a8-41f7-4c62-a8b1-0a51fbfee734", "name": "admin", "status": "ACTIVE", "created_at": "2025-06-29T22:57:13.581618-05:00", "updated_at": "2025-06-29T22:57:13.581618-05:00", "description": "Administrador del sistema"}	2025-06-30 03:57:13.581618+00
2	roles	INSERT	2	\N	\N	{"id": 2, "guid": "9037a32c-1fd0-470c-b1e5-e44f7f36d569", "name": "user", "status": "ACTIVE", "created_at": "2025-06-29T22:57:13.588967-05:00", "updated_at": "2025-06-29T22:57:13.588967-05:00", "description": "Usuarios de la aplicación móvil"}	2025-06-30 03:57:13.588967+00
3	roles	INSERT	3	\N	\N	{"id": 3, "guid": "4dfecc64-ed41-4e6c-b725-eb6f98f7f0bd", "name": "moderador", "status": "ACTIVE", "created_at": "2025-06-29T22:57:13.590173-05:00", "updated_at": "2025-06-29T22:57:13.590173-05:00", "description": "Ayudante de un dueño de negocio"}	2025-06-30 03:57:13.590173+00
4	roles	INSERT	4	\N	\N	{"id": 4, "guid": "9ee38aac-7e79-4e82-9763-2732b707d8f8", "name": "developer", "status": "ACTIVE", "created_at": "2025-06-29T22:57:13.59125-05:00", "updated_at": "2025-06-29T22:57:13.59125-05:00", "description": "Desarrollador del sistema"}	2025-06-30 03:57:13.59125+00
5	roles	INSERT	5	\N	\N	{"id": 5, "guid": "ab836e3e-70d8-4778-85d5-e187cc90172f", "name": "business_owner", "status": "ACTIVE", "created_at": "2025-06-29T22:57:13.592426-05:00", "updated_at": "2025-06-29T22:57:13.592426-05:00", "description": "Usuarios que tienen 1 o más negocios"}	2025-06-30 03:57:13.592426+00
6	profiles	INSERT	1	\N	\N	{"id": 1, "city": "Lima", "guid": "d27a8d86-0bd8-46a9-a2a2-f043b964c909", "phone": "904542104", "fodiee": null, "region": "LMA", "status": "ACTIVE", "address": null, "country": "Peru", "dial_code": null, "last_name": "lopez quito", "created_at": "2025-06-30T04:40:05.873723+00:00", "first_name": "Victor Augusto", "updated_at": "2025-06-30T04:40:05.873723+00:00", "country_code": "PE", "profile_image": null, "identity_document": null, "identity_document_image": null}	2025-06-30 04:40:05.873723+00
7	users	INSERT	1	\N	\N	{"id": 1, "guid": "7e27b167-1f31-4c41-b53b-fd2cde493b93", "email": "augustolopezquito@gmail.com", "status": "ACTIVE", "password": "$2a$10$v2ekk7xP4wOTA4Zm9Qcip.A0NVeg.llGC7bX9RmIaTw071R/wksfC", "username": "user-23737", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-06-30T04:40:05.873723+00:00", "profile_id": 1, "updated_at": "2025-06-30T04:40:05.873723+00:00"}	2025-06-30 04:40:05.873723+00
8	permissions	INSERT	1	\N	\N	{"id": 1, "guid": "6378d978-cab2-421f-971c-8cd5820ad866", "name": "SEGURIDAD_VIEW", "status": "ACTIVE", "created_at": "2025-06-30T00:12:18.819558-05:00", "updated_at": "2025-06-30T00:12:18.819558-05:00"}	2025-06-30 05:12:18.819558+00
9	permissions	INSERT	2	\N	\N	{"id": 2, "guid": "3634d210-bf73-46c5-bb7c-6ab13a4ad6a8", "name": "GESTIONAR_PERMISOS_VIEW", "status": "ACTIVE", "created_at": "2025-06-30T00:12:18.822692-05:00", "updated_at": "2025-06-30T00:12:18.822692-05:00"}	2025-06-30 05:12:18.822692+00
10	roles	UPDATE	1	\N	{"id": 1, "guid": "af9d17a8-41f7-4c62-a8b1-0a51fbfee734", "name": "admin", "status": "ACTIVE", "created_at": "2025-06-29T22:57:13.581618-05:00", "updated_at": "2025-06-29T22:57:13.581618-05:00", "description": "Administrador del sistema", "is_editable": true, "super_admin": false}	{"id": 1, "guid": "af9d17a8-41f7-4c62-a8b1-0a51fbfee734", "name": "admin", "status": "ACTIVE", "created_at": "2025-06-29T22:57:13.581618-05:00", "updated_at": "2025-06-29T22:57:13.581618-05:00", "description": "Administrador del sistema", "is_editable": false, "super_admin": false}	2025-07-02 00:28:07.982324+00
11	roles	UPDATE	4	\N	{"id": 4, "guid": "9ee38aac-7e79-4e82-9763-2732b707d8f8", "name": "developer", "status": "ACTIVE", "created_at": "2025-06-29T22:57:13.59125-05:00", "updated_at": "2025-06-29T22:57:13.59125-05:00", "description": "Desarrollador del sistema", "is_editable": true, "super_admin": false}	{"id": 4, "guid": "9ee38aac-7e79-4e82-9763-2732b707d8f8", "name": "developer", "status": "ACTIVE", "created_at": "2025-06-29T22:57:13.59125-05:00", "updated_at": "2025-06-29T22:57:13.59125-05:00", "description": "Desarrollador del sistema", "is_editable": false, "super_admin": true}	2025-07-02 00:28:07.98874+00
12	roles	UPDATE	1	\N	{"id": 1, "guid": "af9d17a8-41f7-4c62-a8b1-0a51fbfee734", "name": "admin", "status": "ACTIVE", "created_at": "2025-06-29T22:57:13.581618-05:00", "updated_at": "2025-06-29T22:57:13.581618-05:00", "description": "Administrador del sistema", "is_editable": false, "super_admin": false}	{"id": 1, "guid": "af9d17a8-41f7-4c62-a8b1-0a51fbfee734", "name": "admin", "status": "ACTIVE", "created_at": "2025-06-29T22:57:13.581618-05:00", "updated_at": "2025-06-29T22:57:13.581618-05:00", "description": "Administrador del sistema", "is_editable": true, "super_admin": false}	2025-07-02 00:28:20.346906+00
48	profiles	INSERT	36	\N	\N	{"id": 36, "city": "Lima", "guid": "cfd31046-a2b7-4763-80e7-f1e02e6e7046", "phone": "987456554", "fodiee": null, "region": "LMA", "status": "ACTIVE", "address": null, "country": "Peru", "dial_code": null, "last_name": "Perez", "created_at": "2025-07-03T17:32:13.172482+00:00", "first_name": "Juan", "updated_at": "2025-07-03T17:32:13.172482+00:00", "country_code": "PE", "profile_image": null, "identity_document": null, "identity_document_image": null}	2025-07-03 17:32:13.172482+00
356	permissions	INSERT	20	\N	\N	{"id": 20, "guid": "29f7f95a-d248-4c32-989f-f2344d82df39", "name": "RESERVACIONES_VIEW", "status": "ACTIVE", "created_at": "2025-08-12T07:59:40.710148-05:00", "updated_at": "2025-08-12T07:59:40.710148-05:00"}	2025-08-12 12:59:40.710148+00
49	users	INSERT	36	\N	\N	{"id": 36, "guid": "6606a0a9-87b0-4b95-b01e-f429c1442323", "email": "augustolopezquito1@gmail.com", "status": "ACTIVE", "password": "$2a$10$ZgG2EwvZmLUIhYiAcahOFuJw7Qkuo8LmCLv5JcP7EWmk8wh7yRzAa", "username": "user-97071", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-07-03T17:32:13.172482+00:00", "profile_id": 36, "updated_at": "2025-07-03T17:32:13.172482+00:00"}	2025-07-03 17:32:13.172482+00
357	permissions	INSERT	21	\N	\N	{"id": 21, "guid": "728cb53c-542d-4da4-9b2a-f537085b6738", "name": "MINEGOCCIO_VIEW", "status": "ACTIVE", "created_at": "2025-08-12T07:59:46.039759-05:00", "updated_at": "2025-08-12T07:59:46.039759-05:00"}	2025-08-12 12:59:46.039759+00
158	profiles	INSERT	141	\N	\N	{"id": 141, "city": "Lima", "guid": "66f29f52-2c1c-4bb6-9d2e-dde6633a3bee", "phone": "904542104", "fodiee": null, "region": "LMA", "status": "ACTIVE", "address": null, "country": "Peru", "dial_code": null, "last_name": "lopez quito", "created_at": "2025-07-13T05:56:44.709371+00:00", "first_name": "Victor Augusto", "updated_at": "2025-07-13T05:56:44.709371+00:00", "country_code": "PE", "profile_image": null, "identity_document": null, "identity_document_image": null}	2025-07-13 05:56:44.709371+00
159	users	INSERT	141	\N	\N	{"id": 141, "guid": "4ab19a61-a85a-49e5-bb97-cdda5de2e484", "email": "victorlopezquito@gmail.com", "status": "ACTIVE", "password": "$2a$10$2rrwmYss7Ug6wozyTiE1Fu8P7VuIWqucJUp5zvdBtFTt0wf6uXJsi", "username": "user-25610", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-07-13T05:56:44.709371+00:00", "profile_id": 141, "updated_at": "2025-07-13T05:56:44.709371+00:00"}	2025-07-13 05:56:44.709371+00
160	users	DELETE	141	\N	{"id": 141, "guid": "4ab19a61-a85a-49e5-bb97-cdda5de2e484", "email": "victorlopezquito@gmail.com", "status": "ACTIVE", "password": "$2a$10$2rrwmYss7Ug6wozyTiE1Fu8P7VuIWqucJUp5zvdBtFTt0wf6uXJsi", "username": "user-25610", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-07-13T00:56:44.709371-05:00", "profile_id": 141, "updated_at": "2025-07-13T00:56:44.709371-05:00"}	\N	2025-07-13 06:49:23.169773+00
161	profiles	DELETE	141	\N	{"id": 141, "city": "Lima", "guid": "66f29f52-2c1c-4bb6-9d2e-dde6633a3bee", "phone": "904542104", "fodiee": null, "region": "LMA", "status": "ACTIVE", "address": null, "country": "Peru", "dial_code": null, "last_name": "lopez quito", "created_at": "2025-07-13T00:56:44.709371-05:00", "first_name": "Victor Augusto", "updated_at": "2025-07-13T00:56:44.709371-05:00", "country_code": "PE", "profile_image": null, "identity_document": null, "identity_document_image": null}	\N	2025-07-13 06:49:36.236056+00
162	profiles	INSERT	142	\N	\N	{"id": 142, "city": "Lima", "guid": "51b1d0ba-b5e0-40c6-9bd2-c10acf7a5e1d", "phone": "904542104", "fodiee": null, "region": "LMA", "status": "ACTIVE", "address": null, "country": "Peru", "dial_code": null, "last_name": "lopez quito", "created_at": "2025-07-13T06:50:19.699411+00:00", "first_name": "Victor Augusto", "updated_at": "2025-07-13T06:50:19.699411+00:00", "country_code": "PE", "profile_image": null, "identity_document": null, "identity_document_image": null}	2025-07-13 06:50:19.699411+00
163	users	INSERT	142	\N	\N	{"id": 142, "guid": "9ab602fe-4b7e-4bfc-8afe-faccd81c7f7b", "email": "victorlopezquito@gmail.com", "status": "ACTIVE", "password": "$2a$10$BaYP7AF2GtBQusToDfTw5uKFm3RwSh0RzaUn0uyGrXj2PSd0IV87y", "username": "user-57619", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-07-13T06:50:19.699411+00:00", "profile_id": 142, "updated_at": "2025-07-13T06:50:19.699411+00:00"}	2025-07-13 06:50:19.699411+00
195	users	UPDATE	1	\N	{"id": 1, "guid": "7e27b167-1f31-4c41-b53b-fd2cde493b93", "email": "augustolopezquito@gmail.com", "status": "ACTIVE", "password": "$2a$10$v2ekk7xP4wOTA4Zm9Qcip.A0NVeg.llGC7bX9RmIaTw071R/wksfC", "username": "user-23737", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-06-29T23:40:05.873723-05:00", "profile_id": 1, "updated_at": "2025-06-29T23:40:05.873723-05:00"}	{"id": 1, "guid": "7e27b167-1f31-4c41-b53b-fd2cde493b93", "email": "augustolopezquito2@gmail.com", "status": "ACTIVE", "password": "$2a$10$v2ekk7xP4wOTA4Zm9Qcip.A0NVeg.llGC7bX9RmIaTw071R/wksfC", "username": "user-23737", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-06-29T23:40:05.873723-05:00", "profile_id": 1, "updated_at": "2025-06-29T23:40:05.873723-05:00"}	2025-07-13 07:02:41.415149+00
196	users	UPDATE	142	\N	{"id": 142, "guid": "9ab602fe-4b7e-4bfc-8afe-faccd81c7f7b", "email": "victorlopezquito@gmail.com", "status": "ACTIVE", "password": "$2a$10$BaYP7AF2GtBQusToDfTw5uKFm3RwSh0RzaUn0uyGrXj2PSd0IV87y", "username": "user-57619", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-07-13T01:50:19.699411-05:00", "profile_id": 142, "updated_at": "2025-07-13T01:50:19.699411-05:00"}	{"id": 142, "guid": "9ab602fe-4b7e-4bfc-8afe-faccd81c7f7b", "email": "victorlopezquito1@gmail.com", "status": "ACTIVE", "password": "$2a$10$BaYP7AF2GtBQusToDfTw5uKFm3RwSh0RzaUn0uyGrXj2PSd0IV87y", "username": "user-57619", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-07-13T01:50:19.699411-05:00", "profile_id": 142, "updated_at": "2025-07-13T01:50:19.699411-05:00"}	2025-07-13 07:02:41.418792+00
197	profiles	INSERT	175	\N	\N	{"id": 175, "city": "Lima", "guid": "dc052b66-4a6e-4406-b253-ac1ee7f60aad", "phone": "904542104", "fodiee": null, "region": "LMA", "status": "ACTIVE", "address": null, "country": "Peru", "dial_code": null, "last_name": "lopez quito", "created_at": "2025-07-13T07:03:04.653131+00:00", "first_name": "Victor Augusto", "updated_at": "2025-07-13T07:03:04.653131+00:00", "country_code": "PE", "profile_image": null, "identity_document": null, "identity_document_image": null}	2025-07-13 07:03:04.653131+00
198	users	INSERT	175	\N	\N	{"id": 175, "guid": "83a403c6-8bcd-43a3-b69f-572b3463d459", "email": "augustolopezquito@gmail.com", "status": "ACTIVE", "password": "$2a$10$tMRu28RxFRd//L1I23GX8.8XwpPc7y/s18Df63YEVp7NzXrlzCH/.", "username": "user-58421", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-07-13T07:03:04.653131+00:00", "profile_id": 175, "updated_at": "2025-07-13T07:03:04.653131+00:00"}	2025-07-13 07:03:04.653131+00
199	users	UPDATE	175	\N	{"id": 175, "guid": "83a403c6-8bcd-43a3-b69f-572b3463d459", "email": "augustolopezquito@gmail.com", "status": "ACTIVE", "password": "$2a$10$tMRu28RxFRd//L1I23GX8.8XwpPc7y/s18Df63YEVp7NzXrlzCH/.", "username": "user-58421", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-07-13T02:03:04.653131-05:00", "profile_id": 175, "updated_at": "2025-07-13T02:03:04.653131-05:00"}	{"id": 175, "guid": "83a403c6-8bcd-43a3-b69f-572b3463d459", "email": "augustolopezquito3@gmail.com", "status": "ACTIVE", "password": "$2a$10$tMRu28RxFRd//L1I23GX8.8XwpPc7y/s18Df63YEVp7NzXrlzCH/.", "username": "user-58421", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-07-13T02:03:04.653131-05:00", "profile_id": 175, "updated_at": "2025-07-13T02:03:04.653131-05:00"}	2025-07-13 07:22:04.316748+00
358	permissions	INSERT	22	\N	\N	{"id": 22, "guid": "2958d4af-d2f5-4ff3-8bbb-65e2ec08509a", "name": "SUCURSALES_VIEW", "status": "ACTIVE", "created_at": "2025-08-12T07:59:47.052957-05:00", "updated_at": "2025-08-12T07:59:47.052957-05:00"}	2025-08-12 12:59:47.052957+00
200	profiles	INSERT	176	\N	\N	{"id": 176, "city": "Lima", "guid": "570d8ea8-3670-4979-889f-77b7bad913b6", "phone": "904542104", "fodiee": null, "region": "LMA", "status": "ACTIVE", "address": null, "country": "Peru", "dial_code": null, "last_name": "lopez quito", "created_at": "2025-07-13T07:25:23.325048+00:00", "first_name": "Victor Augusto", "updated_at": "2025-07-13T07:25:23.325048+00:00", "country_code": "PE", "profile_image": null, "identity_document": null, "identity_document_image": null}	2025-07-13 07:25:23.325048+00
201	users	INSERT	176	\N	\N	{"id": 176, "guid": "d3ab9b6e-634c-4d75-b3bb-cc73b697aaf2", "email": "augustolopezquito@gmail.com", "status": "ACTIVE", "password": "$2a$10$p9ye7ngmTXae5JXKihmR1ORGJ.ed//axWctNdYcvIYxGbuFX60zFG", "username": "user-83187", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-07-13T07:25:23.325048+00:00", "profile_id": 176, "updated_at": "2025-07-13T07:25:23.325048+00:00"}	2025-07-13 07:25:23.325048+00
202	users	UPDATE	176	\N	{"id": 176, "guid": "d3ab9b6e-634c-4d75-b3bb-cc73b697aaf2", "email": "augustolopezquito@gmail.com", "status": "ACTIVE", "password": "$2a$10$p9ye7ngmTXae5JXKihmR1ORGJ.ed//axWctNdYcvIYxGbuFX60zFG", "username": "user-83187", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-07-13T02:25:23.325048-05:00", "profile_id": 176, "updated_at": "2025-07-13T02:25:23.325048-05:00"}	{"id": 176, "guid": "d3ab9b6e-634c-4d75-b3bb-cc73b697aaf2", "email": "augustolopezquito4@gmail.com", "status": "ACTIVE", "password": "$2a$10$p9ye7ngmTXae5JXKihmR1ORGJ.ed//axWctNdYcvIYxGbuFX60zFG", "username": "user-83187", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-07-13T02:25:23.325048-05:00", "profile_id": 176, "updated_at": "2025-07-13T02:25:23.325048-05:00"}	2025-07-13 07:30:58.82799+00
235	profiles	INSERT	177	\N	\N	{"id": 177, "city": "Lima", "guid": "92e64cb2-e682-42bd-98a1-1039d760713c", "phone": "904542104", "fodiee": null, "region": "LMA", "status": "ACTIVE", "address": null, "country": "Peru", "dial_code": null, "last_name": "lopez quito", "created_at": "2025-07-13T07:32:50.373187+00:00", "first_name": "Victor Augusto", "updated_at": "2025-07-13T07:32:50.373187+00:00", "country_code": "PE", "profile_image": null, "identity_document": null, "identity_document_image": null}	2025-07-13 07:32:50.373187+00
236	users	INSERT	177	\N	\N	{"id": 177, "guid": "499a3b42-740a-4b75-9cb3-78bdbc3cec30", "email": "augustolopezquito@gmail.com", "status": "ACTIVE", "password": "$2a$10$LCVFFsi.n9MZBk9QAtjuKOW6MvpgadMjkzkhPQhA78E4F2MtG0KKa", "username": "user-35521", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-07-13T07:32:50.373187+00:00", "profile_id": 177, "updated_at": "2025-07-13T07:32:50.373187+00:00"}	2025-07-13 07:32:50.373187+00
237	users	UPDATE	177	\N	{"id": 177, "guid": "499a3b42-740a-4b75-9cb3-78bdbc3cec30", "email": "augustolopezquito@gmail.com", "status": "ACTIVE", "password": "$2a$10$LCVFFsi.n9MZBk9QAtjuKOW6MvpgadMjkzkhPQhA78E4F2MtG0KKa", "username": "user-35521", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-07-13T02:32:50.373187-05:00", "profile_id": 177, "updated_at": "2025-07-13T02:32:50.373187-05:00"}	{"id": 177, "guid": "499a3b42-740a-4b75-9cb3-78bdbc3cec30", "email": "augustolopezquito5@gmail.com", "status": "ACTIVE", "password": "$2a$10$LCVFFsi.n9MZBk9QAtjuKOW6MvpgadMjkzkhPQhA78E4F2MtG0KKa", "username": "user-35521", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-07-13T02:32:50.373187-05:00", "profile_id": 177, "updated_at": "2025-07-13T02:32:50.373187-05:00"}	2025-07-13 07:53:32.795938+00
238	profiles	INSERT	178	\N	\N	{"id": 178, "city": "Lima", "guid": "0f737ccd-b4ba-40c9-bae9-a6bab129a500", "phone": "904542104", "fodiee": null, "region": "LMA", "status": "ACTIVE", "address": null, "country": "Peru", "dial_code": null, "last_name": "lopez quito", "created_at": "2025-07-13T07:54:15.219861+00:00", "first_name": "Victor Augusto", "updated_at": "2025-07-13T07:54:15.219861+00:00", "country_code": "PE", "profile_image": null, "identity_document": null, "identity_document_image": null}	2025-07-13 07:54:15.219861+00
239	users	INSERT	178	\N	\N	{"id": 178, "guid": "0a6c18cb-d28f-4c38-9e67-fecc9ef1279d", "email": "augustolopezquito@gmail.com", "status": "ACTIVE", "password": "$2a$10$RmOCRLaFlct6LvGVcK/y.u89LozB6OcbFnZ2AaMFcSAeKwjHe89ge", "username": "user-59935", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-07-13T07:54:15.219861+00:00", "profile_id": 178, "updated_at": "2025-07-13T07:54:15.219861+00:00"}	2025-07-13 07:54:15.219861+00
270	users	UPDATE	178	\N	{"id": 178, "guid": "0a6c18cb-d28f-4c38-9e67-fecc9ef1279d", "email": "augustolopezquito@gmail.com", "status": "ACTIVE", "password": "$2a$10$RmOCRLaFlct6LvGVcK/y.u89LozB6OcbFnZ2AaMFcSAeKwjHe89ge", "username": "user-59935", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-07-13T02:54:15.219861-05:00", "profile_id": 178, "updated_at": "2025-07-13T02:54:15.219861-05:00"}	{"id": 178, "guid": "0a6c18cb-d28f-4c38-9e67-fecc9ef1279d", "email": "augustolopezquito6@gmail.com", "status": "ACTIVE", "password": "$2a$10$RmOCRLaFlct6LvGVcK/y.u89LozB6OcbFnZ2AaMFcSAeKwjHe89ge", "username": "user-59935", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-07-13T02:54:15.219861-05:00", "profile_id": 178, "updated_at": "2025-07-13T02:54:15.219861-05:00"}	2025-07-13 07:56:11.140577+00
271	profiles	INSERT	211	\N	\N	{"id": 211, "city": "Lima", "guid": "5a53471a-866f-43a2-be36-169226a6ed88", "phone": "904542104", "fodiee": null, "region": "LMA", "status": "ACTIVE", "address": null, "country": "Peru", "dial_code": null, "last_name": "lopez quito", "created_at": "2025-07-13T07:58:25.469325+00:00", "first_name": "Victor Augusto", "updated_at": "2025-07-13T07:58:25.469325+00:00", "country_code": "PE", "profile_image": null, "identity_document": null, "identity_document_image": null}	2025-07-13 07:58:25.469325+00
272	users	INSERT	211	\N	\N	{"id": 211, "guid": "6d4e7e2e-4e22-4eb8-bce0-dce8af116db1", "email": "augustolopezquito@gmail.com", "status": "ACTIVE", "password": "$2a$10$0wJnE8O4Ok6Hjj53XWUP2.H0QO/cx2JX4zCrUnlHFW.yFdDQk6h2a", "username": "user-27926", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-07-13T07:58:25.469325+00:00", "profile_id": 211, "updated_at": "2025-07-13T07:58:25.469325+00:00"}	2025-07-13 07:58:25.469325+00
273	users	UPDATE	211	\N	{"id": 211, "guid": "6d4e7e2e-4e22-4eb8-bce0-dce8af116db1", "email": "augustolopezquito@gmail.com", "status": "ACTIVE", "password": "$2a$10$0wJnE8O4Ok6Hjj53XWUP2.H0QO/cx2JX4zCrUnlHFW.yFdDQk6h2a", "username": "user-27926", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-07-13T02:58:25.469325-05:00", "profile_id": 211, "updated_at": "2025-07-13T02:58:25.469325-05:00"}	{"id": 211, "guid": "6d4e7e2e-4e22-4eb8-bce0-dce8af116db1", "email": "augustolopezquito7@gmail.com", "status": "ACTIVE", "password": "$2a$10$0wJnE8O4Ok6Hjj53XWUP2.H0QO/cx2JX4zCrUnlHFW.yFdDQk6h2a", "username": "user-27926", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-07-13T02:58:25.469325-05:00", "profile_id": 211, "updated_at": "2025-07-13T02:58:25.469325-05:00"}	2025-07-13 08:43:22.454741+00
306	profiles	INSERT	212	\N	\N	{"id": 212, "city": "Lima", "guid": "20888fb0-1a1d-47d8-be6b-5ad44f2d58e4", "phone": "904542104", "fodiee": null, "region": "LMA", "status": "ACTIVE", "address": null, "country": "Peru", "dial_code": null, "last_name": "lopez quito", "created_at": "2025-07-13T08:44:55.253597+00:00", "first_name": "Victor Augusto", "updated_at": "2025-07-13T08:44:55.253597+00:00", "country_code": "PE", "profile_image": null, "identity_document": null, "identity_document_image": null}	2025-07-13 08:44:55.253597+00
307	users	INSERT	212	\N	\N	{"id": 212, "guid": "a3077247-26d1-4d51-a809-4d36b0a4a28c", "email": "augustolopezquito@gmail.com", "status": "ACTIVE", "password": "$2a$10$jlB1H33Q21zXbhrnXmXDuuBEUBYqJsPWfg4BkdhWRqR4ahIYvcsTe", "username": "user-68293", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-07-13T08:44:55.253597+00:00", "profile_id": 212, "updated_at": "2025-07-13T08:44:55.253597+00:00"}	2025-07-13 08:44:55.253597+00
308	users	UPDATE	212	\N	{"id": 212, "guid": "a3077247-26d1-4d51-a809-4d36b0a4a28c", "email": "augustolopezquito@gmail.com", "status": "ACTIVE", "password": "$2a$10$jlB1H33Q21zXbhrnXmXDuuBEUBYqJsPWfg4BkdhWRqR4ahIYvcsTe", "username": "user-68293", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-07-13T03:44:55.253597-05:00", "profile_id": 212, "updated_at": "2025-07-13T03:44:55.253597-05:00"}	{"id": 212, "guid": "a3077247-26d1-4d51-a809-4d36b0a4a28c", "email": "augustolopezquito8@gmail.com", "status": "ACTIVE", "password": "$2a$10$jlB1H33Q21zXbhrnXmXDuuBEUBYqJsPWfg4BkdhWRqR4ahIYvcsTe", "username": "user-68293", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-07-13T03:44:55.253597-05:00", "profile_id": 212, "updated_at": "2025-07-13T03:44:55.253597-05:00"}	2025-07-13 09:48:46.390979+00
309	profiles	INSERT	213	\N	\N	{"id": 213, "city": "Lima", "guid": "ed60b826-76d2-4ad7-940d-023b1aadd23f", "phone": "904542104", "fodiee": null, "region": "LMA", "status": "ACTIVE", "address": null, "country": "Peru", "dial_code": null, "last_name": "lopez quito", "created_at": "2025-07-13T09:49:11.248351+00:00", "first_name": "Victor Augusto", "updated_at": "2025-07-13T09:49:11.248351+00:00", "country_code": "PE", "profile_image": null, "identity_document": null, "identity_document_image": null}	2025-07-13 09:49:11.248351+00
310	users	INSERT	213	\N	\N	{"id": 213, "guid": "c7d38bde-ab8b-4970-ab62-7df237da3b3c", "email": "augustolopezquito@gmail.com", "status": "ACTIVE", "password": "$2a$10$VoGhzv8C7HA48j5P9au5XuvdXQ4JUrLvTRXsCVBuReuxVajd8KE2.", "username": "user-32103", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-07-13T09:49:11.248351+00:00", "profile_id": 213, "updated_at": "2025-07-13T09:49:11.248351+00:00"}	2025-07-13 09:49:11.248351+00
311	users	UPDATE	213	\N	{"id": 213, "guid": "c7d38bde-ab8b-4970-ab62-7df237da3b3c", "email": "augustolopezquito@gmail.com", "status": "ACTIVE", "password": "$2a$10$VoGhzv8C7HA48j5P9au5XuvdXQ4JUrLvTRXsCVBuReuxVajd8KE2.", "username": "user-32103", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-07-13T04:49:11.248351-05:00", "profile_id": 213, "updated_at": "2025-07-13T04:49:11.248351-05:00"}	{"id": 213, "guid": "c7d38bde-ab8b-4970-ab62-7df237da3b3c", "email": "augustolopezquito9@gmail.com", "status": "ACTIVE", "password": "$2a$10$VoGhzv8C7HA48j5P9au5XuvdXQ4JUrLvTRXsCVBuReuxVajd8KE2.", "username": "user-32103", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-07-13T04:49:11.248351-05:00", "profile_id": 213, "updated_at": "2025-07-13T04:49:11.248351-05:00"}	2025-07-13 09:57:28.638691+00
312	profiles	INSERT	214	\N	\N	{"id": 214, "city": "Lima", "guid": "f840dd88-f7ef-40ce-93d7-6ea9b866d5f9", "phone": "904542104", "fodiee": null, "region": "LMA", "status": "ACTIVE", "address": null, "country": "Peru", "dial_code": null, "last_name": "lopez quito", "created_at": "2025-07-13T09:57:45.843027+00:00", "first_name": "Victor Augusto", "updated_at": "2025-07-13T09:57:45.843027+00:00", "country_code": "PE", "profile_image": null, "identity_document": null, "identity_document_image": null}	2025-07-13 09:57:45.843027+00
313	users	INSERT	214	\N	\N	{"id": 214, "guid": "c36c114e-690f-4a9d-81f1-481944a59ebd", "email": "augustolopezquito@gmail.com", "status": "ACTIVE", "password": "$2a$10$v3p9u.Zy.AjY1q.b1KRbHuiYy9rJRRMzEnX78I.QzCXBZq/h/qi2G", "username": "user-54227", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-07-13T09:57:45.843027+00:00", "profile_id": 214, "updated_at": "2025-07-13T09:57:45.843027+00:00"}	2025-07-13 09:57:45.843027+00
314	users	UPDATE	214	\N	{"id": 214, "guid": "c36c114e-690f-4a9d-81f1-481944a59ebd", "email": "augustolopezquito@gmail.com", "status": "ACTIVE", "password": "$2a$10$v3p9u.Zy.AjY1q.b1KRbHuiYy9rJRRMzEnX78I.QzCXBZq/h/qi2G", "username": "user-54227", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-07-13T04:57:45.843027-05:00", "profile_id": 214, "updated_at": "2025-07-13T04:57:45.843027-05:00"}	{"id": 214, "guid": "c36c114e-690f-4a9d-81f1-481944a59ebd", "email": "augustolopezquito10@gmail.com", "status": "ACTIVE", "password": "$2a$10$v3p9u.Zy.AjY1q.b1KRbHuiYy9rJRRMzEnX78I.QzCXBZq/h/qi2G", "username": "user-54227", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-07-13T04:57:45.843027-05:00", "profile_id": 214, "updated_at": "2025-07-13T04:57:45.843027-05:00"}	2025-07-13 10:03:13.432148+00
337	profiles	INSERT	215	\N	\N	{"id": 215, "city": "", "guid": "4bf02916-68af-4a5c-a222-beb75cce6373", "phone": "904542104", "fodiee": null, "region": "", "status": "ACTIVE", "address": null, "country": "", "dial_code": null, "last_name": "lopez quito", "created_at": "2025-07-19T02:26:01.100878-05:00", "first_name": "Victor Augusto", "updated_at": "2025-07-19T02:26:01.100878-05:00", "country_code": "", "profile_image": null, "identity_document": null, "identity_document_image": null}	2025-07-19 07:26:01.100878+00
315	users	UPDATE	1	\N	{"id": 1, "guid": "7e27b167-1f31-4c41-b53b-fd2cde493b93", "email": "augustolopezquito2@gmail.com", "status": "ACTIVE", "password": "$2a$10$v2ekk7xP4wOTA4Zm9Qcip.A0NVeg.llGC7bX9RmIaTw071R/wksfC", "username": "user-23737", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-06-29T23:40:05.873723-05:00", "profile_id": 1, "updated_at": "2025-06-29T23:40:05.873723-05:00"}	{"id": 1, "guid": "7e27b167-1f31-4c41-b53b-fd2cde493b93", "email": "augustolopezquito@gmail.com", "status": "ACTIVE", "password": "$2a$10$v2ekk7xP4wOTA4Zm9Qcip.A0NVeg.llGC7bX9RmIaTw071R/wksfC", "username": "user-23737", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-06-29T23:40:05.873723-05:00", "profile_id": 1, "updated_at": "2025-06-29T23:40:05.873723-05:00"}	2025-07-13 10:03:58.171256+00
316	permissions	INSERT	3	\N	\N	{"id": 3, "guid": "b8be2308-1d1b-4988-a56e-881646359a0d", "name": "DASHBOARD_VIEW", "status": "ACTIVE", "created_at": "2025-07-13T10:05:56.975634+00:00", "updated_at": "2025-07-13T10:05:56.975634+00:00"}	2025-07-13 10:05:56.975634+00
317	permissions	INSERT	4	\N	\N	{"id": 4, "guid": "5402b7c4-1dbc-45b8-81f2-d0dffb58233a", "name": "HOME_VIEW", "status": "ACTIVE", "created_at": "2025-07-13T10:05:58.834222+00:00", "updated_at": "2025-07-13T10:05:58.834222+00:00"}	2025-07-13 10:05:58.834222+00
318	permissions	INSERT	5	\N	\N	{"id": 5, "guid": "eef32325-43be-4bc3-882b-48bcdf9913bb", "name": "CONFIGURACION_VIEW", "status": "ACTIVE", "created_at": "2025-07-13T19:46:45.271784+00:00", "updated_at": "2025-07-13T19:46:45.271784+00:00"}	2025-07-13 19:46:45.271784+00
319	permissions	INSERT	6	\N	\N	{"id": 6, "guid": "54f82cc1-b7fc-44ac-a10e-d0519d270e29", "name": "PAISES_VIEW", "status": "ACTIVE", "created_at": "2025-07-13T19:46:46.530062+00:00", "updated_at": "2025-07-13T19:46:46.530062+00:00"}	2025-07-13 19:46:46.530062+00
320	permissions	INSERT	7	\N	\N	{"id": 7, "guid": "b0828d07-945a-42a1-b5a8-e30b3d1b2390", "name": "MAESTROS_VIEW", "status": "ACTIVE", "created_at": "2025-07-13T19:46:47.612406+00:00", "updated_at": "2025-07-13T19:46:47.612406+00:00"}	2025-07-13 19:46:47.612406+00
321	permissions	INSERT	8	\N	\N	{"id": 8, "guid": "bd41eff2-c4ef-458d-b6be-b73b3d30e21c", "name": "DETALLEDEMAESTRO_VIEW", "status": "ACTIVE", "created_at": "2025-07-13T19:46:48.600121+00:00", "updated_at": "2025-07-13T19:46:48.600121+00:00"}	2025-07-13 19:46:48.600121+00
322	countries	INSERT	34	\N	\N	{"id": 34, "guid": "da5bbac0-3e58-4135-89dc-334e3a34cdf3", "name": "we", "status": "INACTIVE", "currency": "we", "created_at": "2025-07-15T19:06:02.852505+00:00", "phone_code": "", "updated_at": "2025-07-15T19:06:02.852505+00:00", "locale_name": "we", "nationality": "we", "abbreviation": "we", "launch_status": false, "currency_symbol": "e"}	2025-07-15 19:06:02.852505+00
323	countries	UPDATE	34	\N	{"id": 34, "guid": "da5bbac0-3e58-4135-89dc-334e3a34cdf3", "name": "we", "status": "INACTIVE", "currency": "we", "created_at": "2025-07-15T19:06:02.852505+00:00", "phone_code": "", "updated_at": "2025-07-15T19:06:02.852505+00:00", "locale_name": "we", "nationality": "we", "abbreviation": "we", "launch_status": false, "currency_symbol": "e"}	{"id": 34, "guid": "da5bbac0-3e58-4135-89dc-334e3a34cdf3", "name": "we", "status": "INACTIVE", "currency": "we", "created_at": "2025-07-15T19:06:02.852505+00:00", "phone_code": "", "updated_at": "2025-07-15T19:06:02.852505+00:00", "locale_name": "we", "nationality": "we", "abbreviation": "we", "launch_status": true, "currency_symbol": "e"}	2025-07-15 19:07:26.768049+00
324	countries	UPDATE	34	\N	{"id": 34, "guid": "da5bbac0-3e58-4135-89dc-334e3a34cdf3", "name": "we", "status": "INACTIVE", "currency": "we", "created_at": "2025-07-15T19:06:02.852505+00:00", "phone_code": "", "updated_at": "2025-07-15T19:06:02.852505+00:00", "locale_name": "we", "nationality": "we", "abbreviation": "we", "launch_status": true, "currency_symbol": "e"}	{"id": 34, "guid": "da5bbac0-3e58-4135-89dc-334e3a34cdf3", "name": "we", "status": "INACTIVE", "currency": "we", "created_at": "2025-07-15T19:06:02.852505+00:00", "phone_code": "", "updated_at": "2025-07-15T19:06:02.852505+00:00", "locale_name": "we", "nationality": "we", "abbreviation": "we", "launch_status": false, "currency_symbol": "e"}	2025-07-15 19:07:32.376669+00
325	countries	INSERT	36	\N	\N	{"id": 36, "guid": "e1785bb5-d1fb-4201-99c7-00bdfaec9949", "name": "wew", "status": "INACTIVE", "currency": "we", "created_at": "2025-07-15T19:07:56.643391+00:00", "phone_code": "", "updated_at": "2025-07-15T19:07:56.643391+00:00", "locale_name": "we", "nationality": "we", "abbreviation": "we", "launch_status": false, "currency_symbol": "we"}	2025-07-15 19:07:56.643391+00
326	users	UPDATE	36	\N	{"id": 36, "guid": "6606a0a9-87b0-4b95-b01e-f429c1442323", "email": "augustolopezquito1@gmail.com", "status": "ACTIVE", "password": "$2a$10$ZgG2EwvZmLUIhYiAcahOFuJw7Qkuo8LmCLv5JcP7EWmk8wh7yRzAa", "username": "user-97071", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-07-03T12:32:13.172482-05:00", "profile_id": 36, "updated_at": "2025-07-03T12:32:13.172482-05:00"}	{"id": 36, "guid": "6606a0a9-87b0-4b95-b01e-f429c1442323", "email": "augustolopezquito1@gmail.com", "status": "PENDING", "password": "$2a$10$ZgG2EwvZmLUIhYiAcahOFuJw7Qkuo8LmCLv5JcP7EWmk8wh7yRzAa", "username": "user-97071", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-07-03T12:32:13.172482-05:00", "profile_id": 36, "updated_at": "2025-07-03T12:32:13.172482-05:00"}	2025-07-15 19:14:34.901922+00
327	users	UPDATE	142	\N	{"id": 142, "guid": "9ab602fe-4b7e-4bfc-8afe-faccd81c7f7b", "email": "victorlopezquito1@gmail.com", "status": "ACTIVE", "password": "$2a$10$BaYP7AF2GtBQusToDfTw5uKFm3RwSh0RzaUn0uyGrXj2PSd0IV87y", "username": "user-57619", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-07-13T01:50:19.699411-05:00", "profile_id": 142, "updated_at": "2025-07-13T01:50:19.699411-05:00"}	{"id": 142, "guid": "9ab602fe-4b7e-4bfc-8afe-faccd81c7f7b", "email": "victorlopezquito1@gmail.com", "status": "PENDING", "password": "$2a$10$BaYP7AF2GtBQusToDfTw5uKFm3RwSh0RzaUn0uyGrXj2PSd0IV87y", "username": "user-57619", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-07-13T01:50:19.699411-05:00", "profile_id": 142, "updated_at": "2025-07-13T01:50:19.699411-05:00"}	2025-07-15 19:14:34.904772+00
328	users	UPDATE	175	\N	{"id": 175, "guid": "83a403c6-8bcd-43a3-b69f-572b3463d459", "email": "augustolopezquito3@gmail.com", "status": "ACTIVE", "password": "$2a$10$tMRu28RxFRd//L1I23GX8.8XwpPc7y/s18Df63YEVp7NzXrlzCH/.", "username": "user-58421", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-07-13T02:03:04.653131-05:00", "profile_id": 175, "updated_at": "2025-07-13T02:03:04.653131-05:00"}	{"id": 175, "guid": "83a403c6-8bcd-43a3-b69f-572b3463d459", "email": "augustolopezquito3@gmail.com", "status": "PENDING", "password": "$2a$10$tMRu28RxFRd//L1I23GX8.8XwpPc7y/s18Df63YEVp7NzXrlzCH/.", "username": "user-58421", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-07-13T02:03:04.653131-05:00", "profile_id": 175, "updated_at": "2025-07-13T02:03:04.653131-05:00"}	2025-07-15 19:14:34.90559+00
329	users	UPDATE	176	\N	{"id": 176, "guid": "d3ab9b6e-634c-4d75-b3bb-cc73b697aaf2", "email": "augustolopezquito4@gmail.com", "status": "ACTIVE", "password": "$2a$10$p9ye7ngmTXae5JXKihmR1ORGJ.ed//axWctNdYcvIYxGbuFX60zFG", "username": "user-83187", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-07-13T02:25:23.325048-05:00", "profile_id": 176, "updated_at": "2025-07-13T02:25:23.325048-05:00"}	{"id": 176, "guid": "d3ab9b6e-634c-4d75-b3bb-cc73b697aaf2", "email": "augustolopezquito4@gmail.com", "status": "PENDING", "password": "$2a$10$p9ye7ngmTXae5JXKihmR1ORGJ.ed//axWctNdYcvIYxGbuFX60zFG", "username": "user-83187", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-07-13T02:25:23.325048-05:00", "profile_id": 176, "updated_at": "2025-07-13T02:25:23.325048-05:00"}	2025-07-15 19:14:34.906411+00
330	users	UPDATE	177	\N	{"id": 177, "guid": "499a3b42-740a-4b75-9cb3-78bdbc3cec30", "email": "augustolopezquito5@gmail.com", "status": "ACTIVE", "password": "$2a$10$LCVFFsi.n9MZBk9QAtjuKOW6MvpgadMjkzkhPQhA78E4F2MtG0KKa", "username": "user-35521", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-07-13T02:32:50.373187-05:00", "profile_id": 177, "updated_at": "2025-07-13T02:32:50.373187-05:00"}	{"id": 177, "guid": "499a3b42-740a-4b75-9cb3-78bdbc3cec30", "email": "augustolopezquito5@gmail.com", "status": "PENDING", "password": "$2a$10$LCVFFsi.n9MZBk9QAtjuKOW6MvpgadMjkzkhPQhA78E4F2MtG0KKa", "username": "user-35521", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-07-13T02:32:50.373187-05:00", "profile_id": 177, "updated_at": "2025-07-13T02:32:50.373187-05:00"}	2025-07-15 19:14:34.907409+00
331	users	UPDATE	178	\N	{"id": 178, "guid": "0a6c18cb-d28f-4c38-9e67-fecc9ef1279d", "email": "augustolopezquito6@gmail.com", "status": "ACTIVE", "password": "$2a$10$RmOCRLaFlct6LvGVcK/y.u89LozB6OcbFnZ2AaMFcSAeKwjHe89ge", "username": "user-59935", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-07-13T02:54:15.219861-05:00", "profile_id": 178, "updated_at": "2025-07-13T02:54:15.219861-05:00"}	{"id": 178, "guid": "0a6c18cb-d28f-4c38-9e67-fecc9ef1279d", "email": "augustolopezquito6@gmail.com", "status": "PENDING", "password": "$2a$10$RmOCRLaFlct6LvGVcK/y.u89LozB6OcbFnZ2AaMFcSAeKwjHe89ge", "username": "user-59935", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-07-13T02:54:15.219861-05:00", "profile_id": 178, "updated_at": "2025-07-13T02:54:15.219861-05:00"}	2025-07-15 19:14:34.90803+00
332	users	UPDATE	211	\N	{"id": 211, "guid": "6d4e7e2e-4e22-4eb8-bce0-dce8af116db1", "email": "augustolopezquito7@gmail.com", "status": "ACTIVE", "password": "$2a$10$0wJnE8O4Ok6Hjj53XWUP2.H0QO/cx2JX4zCrUnlHFW.yFdDQk6h2a", "username": "user-27926", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-07-13T02:58:25.469325-05:00", "profile_id": 211, "updated_at": "2025-07-13T02:58:25.469325-05:00"}	{"id": 211, "guid": "6d4e7e2e-4e22-4eb8-bce0-dce8af116db1", "email": "augustolopezquito7@gmail.com", "status": "PENDING", "password": "$2a$10$0wJnE8O4Ok6Hjj53XWUP2.H0QO/cx2JX4zCrUnlHFW.yFdDQk6h2a", "username": "user-27926", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-07-13T02:58:25.469325-05:00", "profile_id": 211, "updated_at": "2025-07-13T02:58:25.469325-05:00"}	2025-07-15 19:14:34.908658+00
333	users	UPDATE	212	\N	{"id": 212, "guid": "a3077247-26d1-4d51-a809-4d36b0a4a28c", "email": "augustolopezquito8@gmail.com", "status": "ACTIVE", "password": "$2a$10$jlB1H33Q21zXbhrnXmXDuuBEUBYqJsPWfg4BkdhWRqR4ahIYvcsTe", "username": "user-68293", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-07-13T03:44:55.253597-05:00", "profile_id": 212, "updated_at": "2025-07-13T03:44:55.253597-05:00"}	{"id": 212, "guid": "a3077247-26d1-4d51-a809-4d36b0a4a28c", "email": "augustolopezquito8@gmail.com", "status": "PENDING", "password": "$2a$10$jlB1H33Q21zXbhrnXmXDuuBEUBYqJsPWfg4BkdhWRqR4ahIYvcsTe", "username": "user-68293", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-07-13T03:44:55.253597-05:00", "profile_id": 212, "updated_at": "2025-07-13T03:44:55.253597-05:00"}	2025-07-15 19:14:34.90935+00
334	users	UPDATE	213	\N	{"id": 213, "guid": "c7d38bde-ab8b-4970-ab62-7df237da3b3c", "email": "augustolopezquito9@gmail.com", "status": "ACTIVE", "password": "$2a$10$VoGhzv8C7HA48j5P9au5XuvdXQ4JUrLvTRXsCVBuReuxVajd8KE2.", "username": "user-32103", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-07-13T04:49:11.248351-05:00", "profile_id": 213, "updated_at": "2025-07-13T04:49:11.248351-05:00"}	{"id": 213, "guid": "c7d38bde-ab8b-4970-ab62-7df237da3b3c", "email": "augustolopezquito9@gmail.com", "status": "PENDING", "password": "$2a$10$VoGhzv8C7HA48j5P9au5XuvdXQ4JUrLvTRXsCVBuReuxVajd8KE2.", "username": "user-32103", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-07-13T04:49:11.248351-05:00", "profile_id": 213, "updated_at": "2025-07-13T04:49:11.248351-05:00"}	2025-07-15 19:14:34.91004+00
335	users	UPDATE	214	\N	{"id": 214, "guid": "c36c114e-690f-4a9d-81f1-481944a59ebd", "email": "augustolopezquito10@gmail.com", "status": "ACTIVE", "password": "$2a$10$v3p9u.Zy.AjY1q.b1KRbHuiYy9rJRRMzEnX78I.QzCXBZq/h/qi2G", "username": "user-54227", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-07-13T04:57:45.843027-05:00", "profile_id": 214, "updated_at": "2025-07-13T04:57:45.843027-05:00"}	{"id": 214, "guid": "c36c114e-690f-4a9d-81f1-481944a59ebd", "email": "augustolopezquito10@gmail.com", "status": "PENDING", "password": "$2a$10$v3p9u.Zy.AjY1q.b1KRbHuiYy9rJRRMzEnX78I.QzCXBZq/h/qi2G", "username": "user-54227", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-07-13T04:57:45.843027-05:00", "profile_id": 214, "updated_at": "2025-07-13T04:57:45.843027-05:00"}	2025-07-15 19:14:34.910701+00
336	users	UPDATE	1	\N	{"id": 1, "guid": "7e27b167-1f31-4c41-b53b-fd2cde493b93", "email": "augustolopezquito@gmail.com", "status": "ACTIVE", "password": "$2a$10$v2ekk7xP4wOTA4Zm9Qcip.A0NVeg.llGC7bX9RmIaTw071R/wksfC", "username": "user-23737", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-06-29T23:40:05.873723-05:00", "profile_id": 1, "updated_at": "2025-06-29T23:40:05.873723-05:00"}	{"id": 1, "guid": "7e27b167-1f31-4c41-b53b-fd2cde493b93", "email": "augustolopezquito@gmail.com", "status": "PENDING", "password": "$2a$10$v2ekk7xP4wOTA4Zm9Qcip.A0NVeg.llGC7bX9RmIaTw071R/wksfC", "username": "user-23737", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-06-29T23:40:05.873723-05:00", "profile_id": 1, "updated_at": "2025-06-29T23:40:05.873723-05:00"}	2025-07-15 19:14:34.911458+00
338	users	INSERT	215	\N	\N	{"id": 215, "guid": "79fed0d5-0353-48ea-983a-a55b391f6cd0", "email": "victorlopezquito2@gmail.com", "status": "PENDING", "password": "$2a$10$EjAeE8x1f6Ixc4KecuwqKOg264rlQo.uUlIXYQm.BB7l7T7n47jGK", "username": "user-56706", "attributes": {"city": "", "region": "", "country": "", "countryCode": ""}, "created_at": "2025-07-19T02:26:01.100878-05:00", "profile_id": 215, "updated_at": "2025-07-19T02:26:01.100878-05:00"}	2025-07-19 07:26:01.100878+00
339	profiles	INSERT	216	\N	\N	{"id": 216, "city": "", "guid": "287cf844-f0e4-4503-96af-d04f0d096096", "phone": "45343453", "fodiee": null, "region": "", "status": "ACTIVE", "address": null, "country": "", "dial_code": null, "last_name": "sdfsdf", "created_at": "2025-07-22T00:01:02.275093-05:00", "first_name": "dfsdfsdf", "updated_at": "2025-07-22T00:01:02.275093-05:00", "country_code": "", "profile_image": null, "identity_document": null, "identity_document_image": null}	2025-07-22 05:01:02.275093+00
340	users	INSERT	216	\N	\N	{"id": 216, "guid": "98070090-fe3c-44f5-ad28-35396e602e2e", "email": "mooi.app.company@gmail.com", "status": "PENDING", "password": "$2a$10$87RwKltsSCtcOpMmcXttje40wEtbtRjXvK05A2m6msCiT/c5dVMUa", "username": "user-25700", "attributes": {"city": "", "region": "", "country": "", "countryCode": ""}, "created_at": "2025-07-22T00:01:02.275093-05:00", "profile_id": 216, "updated_at": "2025-07-22T00:01:02.275093-05:00"}	2025-07-22 05:01:02.275093+00
341	users	UPDATE	142	\N	{"id": 142, "guid": "9ab602fe-4b7e-4bfc-8afe-faccd81c7f7b", "email": "victorlopezquito1@gmail.com", "status": "PENDING", "password": "$2a$10$BaYP7AF2GtBQusToDfTw5uKFm3RwSh0RzaUn0uyGrXj2PSd0IV87y", "username": "user-57619", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-07-13T01:50:19.699411-05:00", "profile_id": 142, "updated_at": "2025-07-13T01:50:19.699411-05:00"}	{"id": 142, "guid": "9ab602fe-4b7e-4bfc-8afe-faccd81c7f7b", "email": "victorlopezquito@gmail.com", "status": "PENDING", "password": "$2a$10$BaYP7AF2GtBQusToDfTw5uKFm3RwSh0RzaUn0uyGrXj2PSd0IV87y", "username": "user-57619", "attributes": {"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}, "created_at": "2025-07-13T01:50:19.699411-05:00", "profile_id": 142, "updated_at": "2025-07-13T01:50:19.699411-05:00"}	2025-07-27 03:34:52.707221+00
342	permissions	INSERT	9	\N	\N	{"id": 9, "guid": "ec8fe2ff-bcfd-4f60-83f0-a0b0200a68ba", "name": "HOME2_VIEW", "status": "ACTIVE", "created_at": "2025-07-26T22:39:07.78987-05:00", "updated_at": "2025-07-26T22:39:07.78987-05:00"}	2025-07-27 03:39:07.78987+00
343	permissions	INSERT	10	\N	\N	{"id": 10, "guid": "636004b8-82a4-4070-94e2-0c47d4b19003", "name": "ANALITICAS_VIEW", "status": "ACTIVE", "created_at": "2025-07-26T23:20:33.102859-05:00", "updated_at": "2025-07-26T23:20:33.102859-05:00"}	2025-07-27 04:20:33.102859+00
344	permissions	INSERT	11	\N	\N	{"id": 11, "guid": "4ebe26f6-e8d5-44bf-aed4-cac35817f341", "name": "RESERVAS_VIEW", "status": "ACTIVE", "created_at": "2025-07-26T23:20:34.309215-05:00", "updated_at": "2025-07-26T23:20:34.309215-05:00"}	2025-07-27 04:20:34.309215+00
345	permissions	INSERT	12	\N	\N	{"id": 12, "guid": "12f7e5a8-28e7-43ff-b29f-002729da9062", "name": "PROMOCIONES_VIEW", "status": "ACTIVE", "created_at": "2025-07-26T23:20:35.573462-05:00", "updated_at": "2025-07-26T23:20:35.573462-05:00"}	2025-07-27 04:20:35.573462+00
346	permissions	INSERT	13	\N	\N	{"id": 13, "guid": "8d7ba3ba-8d52-4dbc-8a00-2c3237822281", "name": "MENU_VIEW", "status": "ACTIVE", "created_at": "2025-07-26T23:20:36.779151-05:00", "updated_at": "2025-07-26T23:20:36.779151-05:00"}	2025-07-27 04:20:36.779151+00
347	permissions	INSERT	14	\N	\N	{"id": 14, "guid": "18030a26-4e99-4610-a0ed-7d13aa98308e", "name": "ESTABLECIMIENTOS_VIEW", "status": "ACTIVE", "created_at": "2025-07-27T01:36:22.230636-05:00", "updated_at": "2025-07-27T01:36:22.230636-05:00"}	2025-07-27 06:36:22.230636+00
348	permissions	INSERT	15	\N	\N	{"id": 15, "guid": "fd5dfc2e-279d-4c71-bfd6-b9eedfd5177c", "name": "MISESTABLECIMIENTOS_VIEW", "status": "ACTIVE", "created_at": "2025-07-27T01:36:22.843994-05:00", "updated_at": "2025-07-27T01:36:22.843994-05:00"}	2025-07-27 06:36:22.843994+00
349	permissions	INSERT	16	\N	\N	{"id": 16, "guid": "ee0e4db6-b637-4931-b0e7-5e9ab7608557", "name": "AGREGARNEGOCIO_VIEW", "status": "ACTIVE", "created_at": "2025-07-27T01:36:23.705168-05:00", "updated_at": "2025-07-27T01:36:23.705168-05:00"}	2025-07-27 06:36:23.705168+00
350	permissions	INSERT	17	\N	\N	{"id": 17, "guid": "07275096-c2dd-4644-8e66-dc976678f331", "name": "AGREGARNEGOCIO_CREATE", "status": "ACTIVE", "created_at": "2025-07-27T01:36:32.791314-05:00", "updated_at": "2025-07-27T01:36:32.791314-05:00"}	2025-07-27 06:36:32.791314+00
351	permissions	INSERT	18	\N	\N	{"id": 18, "guid": "1957426b-409c-47ec-a624-e2f56cf3fc2c", "name": "MISESTABLECIMIENTOS_EDIT", "status": "ACTIVE", "created_at": "2025-07-27T01:36:45.99444-05:00", "updated_at": "2025-07-27T01:36:45.99444-05:00"}	2025-07-27 06:36:45.99444+00
352	countries	UPDATE	34	\N	{"id": 34, "guid": "da5bbac0-3e58-4135-89dc-334e3a34cdf3", "name": "we", "status": "INACTIVE", "currency": "we", "created_at": "2025-07-15T14:06:02.852505-05:00", "phone_code": "", "updated_at": "2025-07-15T14:06:02.852505-05:00", "locale_name": "we", "nationality": "we", "abbreviation": "we", "launch_status": false, "currency_symbol": "e"}	{"id": 34, "guid": "da5bbac0-3e58-4135-89dc-334e3a34cdf3", "name": "we", "status": "INACTIVE", "currency": "we", "created_at": "2025-07-15T14:06:02.852505-05:00", "phone_code": "", "updated_at": "2025-07-15T14:06:02.852505-05:00", "locale_name": "te", "nationality": "we", "abbreviation": "we", "launch_status": false, "currency_symbol": "e"}	2025-08-07 03:09:21.377711+00
353	roles	UPDATE	2	\N	{"id": 2, "guid": "9037a32c-1fd0-470c-b1e5-e44f7f36d569", "name": "user", "status": "ACTIVE", "created_at": "2025-06-29T22:57:13.588967-05:00", "updated_at": "2025-06-29T22:57:13.588967-05:00", "description": "Usuarios de la aplicación móvil", "super_admin": false, "is_manageable": true}	{"id": 2, "guid": "9037a32c-1fd0-470c-b1e5-e44f7f36d569", "name": "user", "status": "ACTIVE", "created_at": "2025-06-29T22:57:13.588967-05:00", "updated_at": "2025-06-29T22:57:13.588967-05:00", "description": "Usuarios de la aplicación móvi w3l", "super_admin": false, "is_manageable": true}	2025-08-07 05:49:02.239993+00
354	roles	UPDATE	2	\N	{"id": 2, "guid": "9037a32c-1fd0-470c-b1e5-e44f7f36d569", "name": "user", "status": "ACTIVE", "created_at": "2025-06-29T22:57:13.588967-05:00", "updated_at": "2025-06-29T22:57:13.588967-05:00", "description": "Usuarios de la aplicación móvi w3l", "super_admin": false, "is_manageable": true}	{"id": 2, "guid": "9037a32c-1fd0-470c-b1e5-e44f7f36d569", "name": "user", "status": "ACTIVE", "created_at": "2025-06-29T22:57:13.588967-05:00", "updated_at": "2025-06-29T22:57:13.588967-05:00", "description": "Usuarios de la aplicación móvil", "super_admin": false, "is_manageable": true}	2025-08-07 05:49:15.722783+00
355	permissions	INSERT	19	\N	\N	{"id": 19, "guid": "437a1727-5e49-42a6-95da-4eccc508e7e9", "name": "PRINCIPAL_VIEW", "status": "ACTIVE", "created_at": "2025-08-12T07:59:32.24866-05:00", "updated_at": "2025-08-12T07:59:32.24866-05:00"}	2025-08-12 12:59:32.24866+00
359	roles	UPDATE	5	\N	{"id": 5, "guid": "ab836e3e-70d8-4778-85d5-e187cc90172f", "name": "business_owner", "status": "ACTIVE", "created_at": "2025-06-29T22:57:13.592426-05:00", "updated_at": "2025-06-29T22:57:13.592426-05:00", "description": "Usuarios que tienen 1 o más negocios", "super_admin": false, "is_manageable": true}	{"id": 5, "guid": "ab836e3e-70d8-4778-85d5-e187cc90172f", "name": "business", "status": "ACTIVE", "created_at": "2025-06-29T22:57:13.592426-05:00", "updated_at": "2025-06-29T22:57:13.592426-05:00", "description": "Usuarios que tienen 1 o más negocios", "super_admin": false, "is_manageable": true}	2025-08-26 05:18:00.965341+00
360	permissions	DELETE	1	\N	{"id": 1, "code": "", "guid": "6378d978-cab2-421f-971c-8cd5820ad866", "name": "SEGURIDAD_VIEW", "status": "ACTIVE", "created_at": "2025-06-30T00:12:18.819558-05:00", "updated_at": "2025-06-30T00:12:18.819558-05:00"}	\N	2025-08-26 05:20:38.06575+00
361	permissions	DELETE	2	\N	{"id": 2, "code": "", "guid": "3634d210-bf73-46c5-bb7c-6ab13a4ad6a8", "name": "GESTIONAR_PERMISOS_VIEW", "status": "ACTIVE", "created_at": "2025-06-30T00:12:18.822692-05:00", "updated_at": "2025-06-30T00:12:18.822692-05:00"}	\N	2025-08-26 05:20:38.067792+00
362	permissions	DELETE	3	\N	{"id": 3, "code": "", "guid": "b8be2308-1d1b-4988-a56e-881646359a0d", "name": "DASHBOARD_VIEW", "status": "ACTIVE", "created_at": "2025-07-13T05:05:56.975634-05:00", "updated_at": "2025-07-13T05:05:56.975634-05:00"}	\N	2025-08-26 05:20:38.06877+00
363	permissions	DELETE	4	\N	{"id": 4, "code": "", "guid": "5402b7c4-1dbc-45b8-81f2-d0dffb58233a", "name": "HOME_VIEW", "status": "ACTIVE", "created_at": "2025-07-13T05:05:58.834222-05:00", "updated_at": "2025-07-13T05:05:58.834222-05:00"}	\N	2025-08-26 05:20:38.069668+00
364	permissions	DELETE	5	\N	{"id": 5, "code": "", "guid": "eef32325-43be-4bc3-882b-48bcdf9913bb", "name": "CONFIGURACION_VIEW", "status": "ACTIVE", "created_at": "2025-07-13T14:46:45.271784-05:00", "updated_at": "2025-07-13T14:46:45.271784-05:00"}	\N	2025-08-26 05:20:38.07057+00
365	permissions	DELETE	6	\N	{"id": 6, "code": "", "guid": "54f82cc1-b7fc-44ac-a10e-d0519d270e29", "name": "PAISES_VIEW", "status": "ACTIVE", "created_at": "2025-07-13T14:46:46.530062-05:00", "updated_at": "2025-07-13T14:46:46.530062-05:00"}	\N	2025-08-26 05:20:38.071555+00
366	permissions	DELETE	7	\N	{"id": 7, "code": "", "guid": "b0828d07-945a-42a1-b5a8-e30b3d1b2390", "name": "MAESTROS_VIEW", "status": "ACTIVE", "created_at": "2025-07-13T14:46:47.612406-05:00", "updated_at": "2025-07-13T14:46:47.612406-05:00"}	\N	2025-08-26 05:20:38.072429+00
367	permissions	DELETE	8	\N	{"id": 8, "code": "", "guid": "bd41eff2-c4ef-458d-b6be-b73b3d30e21c", "name": "DETALLEDEMAESTRO_VIEW", "status": "ACTIVE", "created_at": "2025-07-13T14:46:48.600121-05:00", "updated_at": "2025-07-13T14:46:48.600121-05:00"}	\N	2025-08-26 05:20:38.07351+00
368	permissions	DELETE	9	\N	{"id": 9, "code": "", "guid": "ec8fe2ff-bcfd-4f60-83f0-a0b0200a68ba", "name": "HOME2_VIEW", "status": "ACTIVE", "created_at": "2025-07-26T22:39:07.78987-05:00", "updated_at": "2025-07-26T22:39:07.78987-05:00"}	\N	2025-08-26 05:20:38.074257+00
369	permissions	DELETE	10	\N	{"id": 10, "code": "", "guid": "636004b8-82a4-4070-94e2-0c47d4b19003", "name": "ANALITICAS_VIEW", "status": "ACTIVE", "created_at": "2025-07-26T23:20:33.102859-05:00", "updated_at": "2025-07-26T23:20:33.102859-05:00"}	\N	2025-08-26 05:20:38.075055+00
370	permissions	DELETE	11	\N	{"id": 11, "code": "", "guid": "4ebe26f6-e8d5-44bf-aed4-cac35817f341", "name": "RESERVAS_VIEW", "status": "ACTIVE", "created_at": "2025-07-26T23:20:34.309215-05:00", "updated_at": "2025-07-26T23:20:34.309215-05:00"}	\N	2025-08-26 05:20:38.075852+00
371	permissions	DELETE	12	\N	{"id": 12, "code": "", "guid": "12f7e5a8-28e7-43ff-b29f-002729da9062", "name": "PROMOCIONES_VIEW", "status": "ACTIVE", "created_at": "2025-07-26T23:20:35.573462-05:00", "updated_at": "2025-07-26T23:20:35.573462-05:00"}	\N	2025-08-26 05:20:38.076682+00
372	permissions	DELETE	13	\N	{"id": 13, "code": "", "guid": "8d7ba3ba-8d52-4dbc-8a00-2c3237822281", "name": "MENU_VIEW", "status": "ACTIVE", "created_at": "2025-07-26T23:20:36.779151-05:00", "updated_at": "2025-07-26T23:20:36.779151-05:00"}	\N	2025-08-26 05:20:38.077481+00
373	permissions	DELETE	14	\N	{"id": 14, "code": "", "guid": "18030a26-4e99-4610-a0ed-7d13aa98308e", "name": "ESTABLECIMIENTOS_VIEW", "status": "ACTIVE", "created_at": "2025-07-27T01:36:22.230636-05:00", "updated_at": "2025-07-27T01:36:22.230636-05:00"}	\N	2025-08-26 05:20:38.078287+00
374	permissions	DELETE	15	\N	{"id": 15, "code": "", "guid": "fd5dfc2e-279d-4c71-bfd6-b9eedfd5177c", "name": "MISESTABLECIMIENTOS_VIEW", "status": "ACTIVE", "created_at": "2025-07-27T01:36:22.843994-05:00", "updated_at": "2025-07-27T01:36:22.843994-05:00"}	\N	2025-08-26 05:20:38.07909+00
375	permissions	DELETE	16	\N	{"id": 16, "code": "", "guid": "ee0e4db6-b637-4931-b0e7-5e9ab7608557", "name": "AGREGARNEGOCIO_VIEW", "status": "ACTIVE", "created_at": "2025-07-27T01:36:23.705168-05:00", "updated_at": "2025-07-27T01:36:23.705168-05:00"}	\N	2025-08-26 05:20:38.079786+00
376	permissions	DELETE	17	\N	{"id": 17, "code": "", "guid": "07275096-c2dd-4644-8e66-dc976678f331", "name": "AGREGARNEGOCIO_CREATE", "status": "ACTIVE", "created_at": "2025-07-27T01:36:32.791314-05:00", "updated_at": "2025-07-27T01:36:32.791314-05:00"}	\N	2025-08-26 05:20:38.080542+00
377	permissions	DELETE	18	\N	{"id": 18, "code": "", "guid": "1957426b-409c-47ec-a624-e2f56cf3fc2c", "name": "MISESTABLECIMIENTOS_EDIT", "status": "ACTIVE", "created_at": "2025-07-27T01:36:45.99444-05:00", "updated_at": "2025-07-27T01:36:45.99444-05:00"}	\N	2025-08-26 05:20:38.081408+00
378	permissions	DELETE	19	\N	{"id": 19, "code": "", "guid": "437a1727-5e49-42a6-95da-4eccc508e7e9", "name": "PRINCIPAL_VIEW", "status": "ACTIVE", "created_at": "2025-08-12T07:59:32.24866-05:00", "updated_at": "2025-08-12T07:59:32.24866-05:00"}	\N	2025-08-26 05:20:38.082409+00
379	permissions	DELETE	20	\N	{"id": 20, "code": "", "guid": "29f7f95a-d248-4c32-989f-f2344d82df39", "name": "RESERVACIONES_VIEW", "status": "ACTIVE", "created_at": "2025-08-12T07:59:40.710148-05:00", "updated_at": "2025-08-12T07:59:40.710148-05:00"}	\N	2025-08-26 05:20:38.083253+00
380	permissions	DELETE	21	\N	{"id": 21, "code": "", "guid": "728cb53c-542d-4da4-9b2a-f537085b6738", "name": "MINEGOCCIO_VIEW", "status": "ACTIVE", "created_at": "2025-08-12T07:59:46.039759-05:00", "updated_at": "2025-08-12T07:59:46.039759-05:00"}	\N	2025-08-26 05:20:38.084091+00
381	permissions	DELETE	22	\N	{"id": 22, "code": "", "guid": "2958d4af-d2f5-4ff3-8bbb-65e2ec08509a", "name": "SUCURSALES_VIEW", "status": "ACTIVE", "created_at": "2025-08-12T07:59:47.052957-05:00", "updated_at": "2025-08-12T07:59:47.052957-05:00"}	\N	2025-08-26 05:20:38.084979+00
382	countries	UPDATE	36	\N	{"id": 36, "guid": "e1785bb5-d1fb-4201-99c7-00bdfaec9949", "name": "wew", "status": "INACTIVE", "currency": "we", "created_at": "2025-07-15T14:07:56.643391-05:00", "phone_code": "", "updated_at": "2025-07-15T14:07:56.643391-05:00", "locale_name": "we", "nationality": "we", "abbreviation": "we", "launch_status": false, "currency_symbol": "we"}	{"id": 36, "guid": "e1785bb5-d1fb-4201-99c7-00bdfaec9949", "name": "Mexico", "status": "INACTIVE", "currency": "we", "created_at": "2025-07-15T14:07:56.643391-05:00", "phone_code": "", "updated_at": "2025-07-15T14:07:56.643391-05:00", "locale_name": "MX", "nationality": "we", "abbreviation": "MX", "launch_status": true, "currency_symbol": "we"}	2025-08-28 07:35:34.330685+00
383	countries	UPDATE	36	\N	{"id": 36, "guid": "e1785bb5-d1fb-4201-99c7-00bdfaec9949", "name": "Mexico", "status": "INACTIVE", "currency": "we", "created_at": "2025-07-15T14:07:56.643391-05:00", "phone_code": "", "updated_at": "2025-07-15T14:07:56.643391-05:00", "locale_name": "MX", "nationality": "we", "abbreviation": "MX", "launch_status": true, "currency_symbol": "we"}	{"id": 36, "guid": "e1785bb5-d1fb-4201-99c7-00bdfaec9949", "name": "Mexico", "status": "ACTIVE", "currency": "we", "created_at": "2025-07-15T14:07:56.643391-05:00", "phone_code": "", "updated_at": "2025-07-15T14:07:56.643391-05:00", "locale_name": "MX", "nationality": "we", "abbreviation": "MX", "launch_status": true, "currency_symbol": "we"}	2025-08-28 07:35:46.019564+00
384	regions	INSERT	1	\N	\N	{"id": 1, "code": "LA", "guid": "cfa2dd5c-bc19-47b3-badc-d60e59d01cf5", "name": "Los Angeles", "status": "ACTIVE", "zip_code": "234", "country_id": 36, "created_at": "2025-08-28T04:14:06.253125-05:00", "updated_at": "2025-08-28T04:14:06.253125-05:00"}	2025-08-28 09:14:06.253125+00
385	regions	INSERT	2	\N	\N	{"id": 2, "code": "LA", "guid": "8cb9aa63-e9c8-42f4-a80c-0d51a47e8199", "name": "Los Angeles", "status": "ACTIVE", "zip_code": "234", "country_id": 36, "created_at": "2025-08-28T04:15:07.420014-05:00", "updated_at": "2025-08-28T04:15:07.420014-05:00"}	2025-08-28 09:15:07.420014+00
386	regions	INSERT	3	\N	\N	{"id": 3, "code": "wer", "guid": "4dc193f8-47d7-4583-9265-44c444fb0066", "name": "wer", "status": "ACTIVE", "zip_code": "23", "country_id": 36, "created_at": "2025-08-28T04:40:41.736867-05:00", "updated_at": "2025-08-28T04:40:41.736867-05:00"}	2025-08-28 09:40:41.736867+00
387	regions	INSERT	4	\N	\N	{"id": 4, "code": "wer", "guid": "b776280d-88d4-4ff7-9be2-95f064ad088e", "name": "wer", "status": "ACTIVE", "zip_code": "23", "country_id": 36, "created_at": "2025-08-28T04:40:45.140419-05:00", "updated_at": "2025-08-28T04:40:45.140419-05:00"}	2025-08-28 09:40:45.140419+00
388	regions	INSERT	5	\N	\N	{"id": 5, "code": "swe", "guid": "e7c08f6f-f518-4e4f-ba70-7e1aee2ddd5a", "name": "434", "status": "ACTIVE", "zip_code": "32", "country_id": 36, "created_at": "2025-08-28T04:41:21.247495-05:00", "updated_at": "2025-08-28T04:41:21.247495-05:00"}	2025-08-28 09:41:21.247495+00
389	regions	INSERT	6	\N	\N	{"id": 6, "code": "mundo", "guid": "408be163-1b86-4f17-b369-4f875de40d1a", "name": "hola", "status": "ACTIVE", "zip_code": "234", "country_id": 34, "created_at": "2025-08-28T04:46:15.756927-05:00", "updated_at": "2025-08-28T04:46:15.756927-05:00"}	2025-08-28 09:46:15.756927+00
390	regions	INSERT	7	\N	\N	{"id": 7, "code": "23", "guid": "d6b15389-4434-432c-8b04-ef55265a641a", "name": "23", "status": "ACTIVE", "zip_code": "q", "country_id": 34, "created_at": "2025-08-28T04:47:28.405118-05:00", "updated_at": "2025-08-28T04:47:28.405118-05:00"}	2025-08-28 09:47:28.405118+00
391	regions	INSERT	8	\N	\N	{"id": 8, "code": "qqq", "guid": "bf5aad33-5b27-4dc3-bc4c-65292ed8ceae", "name": "qqqq", "status": "ACTIVE", "zip_code": "ww", "country_id": 34, "created_at": "2025-08-28T04:47:48.235549-05:00", "updated_at": "2025-08-28T04:47:48.235549-05:00"}	2025-08-28 09:47:48.235549+00
392	regions	INSERT	9	\N	\N	{"id": 9, "code": "asd", "guid": "bfdc088a-73b0-4525-9297-75bb35b8b1ad", "name": "sa", "status": "ACTIVE", "zip_code": "asd", "country_id": 34, "created_at": "2025-08-28T04:49:56.520364-05:00", "updated_at": "2025-08-28T04:49:56.520364-05:00"}	2025-08-28 09:49:56.520364+00
393	regions	INSERT	10	\N	\N	{"id": 10, "code": "wer", "guid": "1b614858-80cd-46ec-8588-548a5835440a", "name": "we", "status": "ACTIVE", "zip_code": "we", "country_id": 34, "created_at": "2025-08-28T04:52:22.389774-05:00", "updated_at": "2025-08-28T04:52:22.389774-05:00"}	2025-08-28 09:52:22.389774+00
394	regions	INSERT	11	\N	\N	{"id": 11, "code": "weww", "guid": "7e57fe02-138e-45d5-a678-691bf6bdbfe6", "name": "344443", "status": "ACTIVE", "zip_code": "www", "country_id": 34, "created_at": "2025-08-28T04:52:30.459612-05:00", "updated_at": "2025-08-28T04:52:30.459612-05:00"}	2025-08-28 09:52:30.459612+00
\.


--
-- TOC entry 3643 (class 0 OID 49171)
-- Dependencies: 249
-- Data for Name: email_verification_codes; Type: TABLE DATA; Schema: auth; Owner: mooi_user
--

COPY auth.email_verification_codes (id, user_id, code, expires_at, used, guid, created_at, updated_at) FROM stdin;
1	213	9d2dd3	2025-07-13 09:59:11.411352+00	f	418e2282-2557-4ce5-8d26-fe245d310d68	2025-07-13 09:49:11.248351+00	2025-07-13 09:49:11.248351+00
2	214	b0f323	2025-07-13 10:07:46.004+00	f	a8496c42-2ff0-4911-aae8-c455d1adf7df	2025-07-13 09:57:45.843027+00	2025-07-13 09:57:45.843027+00
3	215	2a5ef0	2025-07-19 07:36:01.277629+00	f	9cc96d50-bb8d-4b50-ad32-2eb9c1a5a08a	2025-07-19 07:26:01.100878+00	2025-07-19 07:26:01.100878+00
4	216	763d1c	2025-07-22 05:11:02.431178+00	f	6e66d25f-e476-4588-bfab-c5c55f838480	2025-07-22 05:01:02.275093+00	2025-07-22 05:01:02.275093+00
\.


--
-- TOC entry 3630 (class 0 OID 24687)
-- Dependencies: 236
-- Data for Name: permissions; Type: TABLE DATA; Schema: auth; Owner: mooi_user
--

COPY auth.permissions (id, status, guid, created_at, updated_at, code, name, description) FROM stdin;
23	ACTIVE	a0056b26-1e4d-423f-9b0c-b15227505ae0	2025-08-27 06:41:59.307854+00	2025-08-27 06:41:59.307854+00	CREATE	Create	Permite crear registros
24	ACTIVE	75e213cd-9774-4203-afa7-ca97c7d5037a	2025-08-27 06:41:59.307854+00	2025-08-27 06:41:59.307854+00	EDIT	Edit	Permite editar registros
25	ACTIVE	2aaa1a93-e8ab-4ef7-9039-4ddaf3811490	2025-08-27 06:41:59.307854+00	2025-08-27 06:41:59.307854+00	DELETE	Delete	Permite eliminar registros
26	ACTIVE	e7d68b3a-0f07-4cd2-8e47-568b6783fa40	2025-08-27 06:41:59.307854+00	2025-08-27 06:41:59.307854+00	VIEW	View	Permite visualizar registros
27	ACTIVE	5181f568-e293-4fd5-ae53-74c13fcc8aca	2025-08-27 06:41:59.307854+00	2025-08-27 06:41:59.307854+00	EXPORT	Export	Permite exportar datos
\.


--
-- TOC entry 3634 (class 0 OID 24732)
-- Dependencies: 240
-- Data for Name: profiles; Type: TABLE DATA; Schema: auth; Owner: mooi_user
--

COPY auth.profiles (id, first_name, last_name, profile_image, identity_document, identity_document_image, fodiee, phone, country, country_code, dial_code, region, city, address, status, guid, created_at, updated_at) FROM stdin;
1	Victor Augusto	lopez quito	\N	\N	\N	\N	904542104	Peru	PE	\N	LMA	Lima	\N	ACTIVE	d27a8d86-0bd8-46a9-a2a2-f043b964c909	2025-06-30 04:40:05.873723+00	2025-06-30 04:40:05.873723+00
36	Juan	Perez	\N	\N	\N	\N	987456554	Peru	PE	\N	LMA	Lima	\N	ACTIVE	cfd31046-a2b7-4763-80e7-f1e02e6e7046	2025-07-03 17:32:13.172482+00	2025-07-03 17:32:13.172482+00
142	Victor Augusto	lopez quito	\N	\N	\N	\N	904542104	Peru	PE	\N	LMA	Lima	\N	ACTIVE	51b1d0ba-b5e0-40c6-9bd2-c10acf7a5e1d	2025-07-13 06:50:19.699411+00	2025-07-13 06:50:19.699411+00
175	Victor Augusto	lopez quito	\N	\N	\N	\N	904542104	Peru	PE	\N	LMA	Lima	\N	ACTIVE	dc052b66-4a6e-4406-b253-ac1ee7f60aad	2025-07-13 07:03:04.653131+00	2025-07-13 07:03:04.653131+00
176	Victor Augusto	lopez quito	\N	\N	\N	\N	904542104	Peru	PE	\N	LMA	Lima	\N	ACTIVE	570d8ea8-3670-4979-889f-77b7bad913b6	2025-07-13 07:25:23.325048+00	2025-07-13 07:25:23.325048+00
177	Victor Augusto	lopez quito	\N	\N	\N	\N	904542104	Peru	PE	\N	LMA	Lima	\N	ACTIVE	92e64cb2-e682-42bd-98a1-1039d760713c	2025-07-13 07:32:50.373187+00	2025-07-13 07:32:50.373187+00
178	Victor Augusto	lopez quito	\N	\N	\N	\N	904542104	Peru	PE	\N	LMA	Lima	\N	ACTIVE	0f737ccd-b4ba-40c9-bae9-a6bab129a500	2025-07-13 07:54:15.219861+00	2025-07-13 07:54:15.219861+00
211	Victor Augusto	lopez quito	\N	\N	\N	\N	904542104	Peru	PE	\N	LMA	Lima	\N	ACTIVE	5a53471a-866f-43a2-be36-169226a6ed88	2025-07-13 07:58:25.469325+00	2025-07-13 07:58:25.469325+00
212	Victor Augusto	lopez quito	\N	\N	\N	\N	904542104	Peru	PE	\N	LMA	Lima	\N	ACTIVE	20888fb0-1a1d-47d8-be6b-5ad44f2d58e4	2025-07-13 08:44:55.253597+00	2025-07-13 08:44:55.253597+00
213	Victor Augusto	lopez quito	\N	\N	\N	\N	904542104	Peru	PE	\N	LMA	Lima	\N	ACTIVE	ed60b826-76d2-4ad7-940d-023b1aadd23f	2025-07-13 09:49:11.248351+00	2025-07-13 09:49:11.248351+00
214	Victor Augusto	lopez quito	\N	\N	\N	\N	904542104	Peru	PE	\N	LMA	Lima	\N	ACTIVE	f840dd88-f7ef-40ce-93d7-6ea9b866d5f9	2025-07-13 09:57:45.843027+00	2025-07-13 09:57:45.843027+00
215	Victor Augusto	lopez quito	\N	\N	\N	\N	904542104			\N			\N	ACTIVE	4bf02916-68af-4a5c-a222-beb75cce6373	2025-07-19 07:26:01.100878+00	2025-07-19 07:26:01.100878+00
216	dfsdfsdf	sdfsdf	\N	\N	\N	\N	45343453			\N			\N	ACTIVE	287cf844-f0e4-4503-96af-d04f0d096096	2025-07-22 05:01:02.275093+00	2025-07-22 05:01:02.275093+00
\.


--
-- TOC entry 3650 (class 0 OID 98336)
-- Dependencies: 256
-- Data for Name: role_menu_permission; Type: TABLE DATA; Schema: auth; Owner: mooi_user
--

COPY auth.role_menu_permission (role_id, menu_id, permission_id, created_at, updated_at) FROM stdin;
5	6	26	2025-08-28 06:37:10.662883+00	2025-08-28 06:37:10.662894+00
5	5	26	2025-08-28 06:37:10.670404+00	2025-08-28 06:37:10.670417+00
5	15	26	2025-08-28 06:37:10.672567+00	2025-08-28 06:37:10.672572+00
5	16	26	2025-08-28 06:37:10.674329+00	2025-08-28 06:37:10.674332+00
5	17	26	2025-08-28 06:37:10.676188+00	2025-08-28 06:37:10.676191+00
5	18	26	2025-08-28 06:37:10.678285+00	2025-08-28 06:37:10.678289+00
5	19	26	2025-08-28 06:37:10.680219+00	2025-08-28 06:37:10.680223+00
5	21	26	2025-08-28 06:37:10.682269+00	2025-08-28 06:37:10.682274+00
5	20	26	2025-08-28 06:37:10.684333+00	2025-08-28 06:37:10.684338+00
\.


--
-- TOC entry 3632 (class 0 OID 24701)
-- Dependencies: 238
-- Data for Name: roles; Type: TABLE DATA; Schema: auth; Owner: mooi_user
--

COPY auth.roles (id, name, description, status, guid, created_at, updated_at, is_manageable, super_admin) FROM stdin;
3	moderador	Ayudante de un dueño de negocio	ACTIVE	4dfecc64-ed41-4e6c-b725-eb6f98f7f0bd	2025-06-30 03:57:13.590173+00	2025-06-30 03:57:13.590173+00	t	f
4	developer	Desarrollador del sistema	ACTIVE	9ee38aac-7e79-4e82-9763-2732b707d8f8	2025-06-30 03:57:13.59125+00	2025-06-30 03:57:13.59125+00	f	t
1	admin	Administrador del sistema	ACTIVE	af9d17a8-41f7-4c62-a8b1-0a51fbfee734	2025-06-30 03:57:13.581618+00	2025-06-30 03:57:13.581618+00	t	f
2	user	Usuarios de la aplicación móvil	ACTIVE	9037a32c-1fd0-470c-b1e5-e44f7f36d569	2025-06-30 03:57:13.588967+00	2025-06-30 03:57:13.588967+00	t	f
5	business	Usuarios que tienen 1 o más negocios	ACTIVE	ab836e3e-70d8-4778-85d5-e187cc90172f	2025-06-30 03:57:13.592426+00	2025-06-30 03:57:13.592426+00	t	f
\.


--
-- TOC entry 3637 (class 0 OID 24767)
-- Dependencies: 243
-- Data for Name: user_role; Type: TABLE DATA; Schema: auth; Owner: mooi_user
--

COPY auth.user_role (user_id, role_id, is_default) FROM stdin;
1	4	t
36	5	t
142	5	t
175	5	t
176	5	t
177	5	t
178	5	t
211	5	t
212	5	t
213	5	t
214	5	t
215	5	t
216	5	t
\.


--
-- TOC entry 3636 (class 0 OID 24746)
-- Dependencies: 242
-- Data for Name: users; Type: TABLE DATA; Schema: auth; Owner: mooi_user
--

COPY auth.users (id, profile_id, username, password, email, attributes, status, guid, created_at, updated_at) FROM stdin;
36	36	user-97071	$2a$10$ZgG2EwvZmLUIhYiAcahOFuJw7Qkuo8LmCLv5JcP7EWmk8wh7yRzAa	augustolopezquito1@gmail.com	{"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}	PENDING	6606a0a9-87b0-4b95-b01e-f429c1442323	2025-07-03 17:32:13.172482+00	2025-07-03 17:32:13.172482+00
175	175	user-58421	$2a$10$tMRu28RxFRd//L1I23GX8.8XwpPc7y/s18Df63YEVp7NzXrlzCH/.	augustolopezquito3@gmail.com	{"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}	PENDING	83a403c6-8bcd-43a3-b69f-572b3463d459	2025-07-13 07:03:04.653131+00	2025-07-13 07:03:04.653131+00
176	176	user-83187	$2a$10$p9ye7ngmTXae5JXKihmR1ORGJ.ed//axWctNdYcvIYxGbuFX60zFG	augustolopezquito4@gmail.com	{"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}	PENDING	d3ab9b6e-634c-4d75-b3bb-cc73b697aaf2	2025-07-13 07:25:23.325048+00	2025-07-13 07:25:23.325048+00
177	177	user-35521	$2a$10$LCVFFsi.n9MZBk9QAtjuKOW6MvpgadMjkzkhPQhA78E4F2MtG0KKa	augustolopezquito5@gmail.com	{"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}	PENDING	499a3b42-740a-4b75-9cb3-78bdbc3cec30	2025-07-13 07:32:50.373187+00	2025-07-13 07:32:50.373187+00
178	178	user-59935	$2a$10$RmOCRLaFlct6LvGVcK/y.u89LozB6OcbFnZ2AaMFcSAeKwjHe89ge	augustolopezquito6@gmail.com	{"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}	PENDING	0a6c18cb-d28f-4c38-9e67-fecc9ef1279d	2025-07-13 07:54:15.219861+00	2025-07-13 07:54:15.219861+00
211	211	user-27926	$2a$10$0wJnE8O4Ok6Hjj53XWUP2.H0QO/cx2JX4zCrUnlHFW.yFdDQk6h2a	augustolopezquito7@gmail.com	{"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}	PENDING	6d4e7e2e-4e22-4eb8-bce0-dce8af116db1	2025-07-13 07:58:25.469325+00	2025-07-13 07:58:25.469325+00
212	212	user-68293	$2a$10$jlB1H33Q21zXbhrnXmXDuuBEUBYqJsPWfg4BkdhWRqR4ahIYvcsTe	augustolopezquito8@gmail.com	{"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}	PENDING	a3077247-26d1-4d51-a809-4d36b0a4a28c	2025-07-13 08:44:55.253597+00	2025-07-13 08:44:55.253597+00
213	213	user-32103	$2a$10$VoGhzv8C7HA48j5P9au5XuvdXQ4JUrLvTRXsCVBuReuxVajd8KE2.	augustolopezquito9@gmail.com	{"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}	PENDING	c7d38bde-ab8b-4970-ab62-7df237da3b3c	2025-07-13 09:49:11.248351+00	2025-07-13 09:49:11.248351+00
214	214	user-54227	$2a$10$v3p9u.Zy.AjY1q.b1KRbHuiYy9rJRRMzEnX78I.QzCXBZq/h/qi2G	augustolopezquito10@gmail.com	{"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}	PENDING	c36c114e-690f-4a9d-81f1-481944a59ebd	2025-07-13 09:57:45.843027+00	2025-07-13 09:57:45.843027+00
1	1	user-23737	$2a$10$v2ekk7xP4wOTA4Zm9Qcip.A0NVeg.llGC7bX9RmIaTw071R/wksfC	augustolopezquito@gmail.com	{"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}	PENDING	7e27b167-1f31-4c41-b53b-fd2cde493b93	2025-06-30 04:40:05.873723+00	2025-06-30 04:40:05.873723+00
215	215	user-56706	$2a$10$EjAeE8x1f6Ixc4KecuwqKOg264rlQo.uUlIXYQm.BB7l7T7n47jGK	victorlopezquito2@gmail.com	{"city": "", "region": "", "country": "", "countryCode": ""}	PENDING	79fed0d5-0353-48ea-983a-a55b391f6cd0	2025-07-19 07:26:01.100878+00	2025-07-19 07:26:01.100878+00
216	216	user-25700	$2a$10$87RwKltsSCtcOpMmcXttje40wEtbtRjXvK05A2m6msCiT/c5dVMUa	mooi.app.company@gmail.com	{"city": "", "region": "", "country": "", "countryCode": ""}	PENDING	98070090-fe3c-44f5-ad28-35396e602e2e	2025-07-22 05:01:02.275093+00	2025-07-22 05:01:02.275093+00
142	142	user-57619	$2a$10$BaYP7AF2GtBQusToDfTw5uKFm3RwSh0RzaUn0uyGrXj2PSd0IV87y	victorlopezquito@gmail.com	{"city": "Lima", "region": "LMA", "country": "Peru", "countryCode": "PE"}	PENDING	9ab602fe-4b7e-4bfc-8afe-faccd81c7f7b	2025-07-13 06:50:19.699411+00	2025-07-13 06:50:19.699411+00
\.


--
-- TOC entry 3647 (class 0 OID 81963)
-- Dependencies: 253
-- Data for Name: business_branches; Type: TABLE DATA; Schema: business; Owner: mooi_user
--

COPY business.business_branches (id, business_id, name, address, phone, country_id, region_id, latitude, longitude, opening_time, closing_time, status, guid, created_at, updated_at) FROM stdin;
1	117	Victor Augusto lopez quito	Condominio Las Palmeras Bloc 5 Dpto 303	904542104	36	2	\N	\N	\N	\N	ACTIVE	b5a634e6-26c9-433a-9aae-abd4c3193165	2025-08-30 07:27:32.297088+00	2025-08-30 07:27:32.297088+00
\.


--
-- TOC entry 3649 (class 0 OID 81996)
-- Dependencies: 255
-- Data for Name: business_images; Type: TABLE DATA; Schema: business; Owner: mooi_user
--

COPY business.business_images (id, business_id, image_url, image_type, status, guid, created_at, updated_at) FROM stdin;
\.


--
-- TOC entry 3652 (class 0 OID 114690)
-- Dependencies: 258
-- Data for Name: business_preferencia; Type: TABLE DATA; Schema: business; Owner: mooi_user
--

COPY business.business_preferencia (id, business_id, preferencia_id, respuesta, status, created_at, updated_at) FROM stdin;
1	2	8	Wi-Fi	ACTIVE	2025-08-30 05:39:16.06185+00	\N
2	2	12	18 - 24 años	ACTIVE	2025-08-30 05:39:16.06185+00	\N
3	2	14	Familiar	ACTIVE	2025-08-30 05:39:16.06185+00	\N
4	2	18	Casi todos los días	ACTIVE	2025-08-30 05:39:16.06185+00	\N
5	2	24	Si	ACTIVE	2025-08-30 05:39:16.06185+00	\N
6	2	22	Solo efectivo	ACTIVE	2025-08-30 05:39:16.06185+00	\N
7	2	20	No	ACTIVE	2025-08-30 05:39:16.06185+00	\N
8	2	16	Descuentos en comida	ACTIVE	2025-08-30 05:39:16.06185+00	\N
9	2	10	No binario	ACTIVE	2025-08-30 05:39:16.06185+00	\N
10	49	8	Wi-Fi	ACTIVE	2025-08-30 06:27:08.536288+00	\N
11	49	12	18 - 24 años	ACTIVE	2025-08-30 06:27:08.536288+00	\N
12	49	14	Familiar	ACTIVE	2025-08-30 06:27:08.536288+00	\N
13	49	18	Casi todos los días	ACTIVE	2025-08-30 06:27:08.536288+00	\N
14	49	24	Si	ACTIVE	2025-08-30 06:27:08.536288+00	\N
15	49	22	Todos	ACTIVE	2025-08-30 06:27:08.536288+00	\N
16	49	20	Si	ACTIVE	2025-08-30 06:27:08.536288+00	\N
17	49	16	Descuentos en comida	ACTIVE	2025-08-30 06:27:08.536288+00	\N
18	49	10	No binario	ACTIVE	2025-08-30 06:27:08.536288+00	\N
19	50	8	Estacionamiento	ACTIVE	2025-08-30 06:28:45.948329+00	\N
20	50	12	18 - 24 años	ACTIVE	2025-08-30 06:28:45.948329+00	\N
21	50	14	Familiar	ACTIVE	2025-08-30 06:28:45.948329+00	\N
22	50	18	Casi todos los días	ACTIVE	2025-08-30 06:28:45.948329+00	\N
23	50	24	Si	ACTIVE	2025-08-30 06:28:45.948329+00	\N
24	50	22	Todos	ACTIVE	2025-08-30 06:28:45.948329+00	\N
25	50	20	Si	ACTIVE	2025-08-30 06:28:45.948329+00	\N
26	50	16	Descuentos en comida	ACTIVE	2025-08-30 06:28:45.948329+00	\N
27	50	10	No binario	ACTIVE	2025-08-30 06:28:45.948329+00	\N
43	116	8	Wi-Fi	ACTIVE	2025-08-30 06:34:48.804621+00	\N
44	116	12	18 - 24 años	ACTIVE	2025-08-30 06:34:48.804621+00	\N
45	116	14	Familiar	ACTIVE	2025-08-30 06:34:48.804621+00	\N
46	116	18	Casi todos los días	ACTIVE	2025-08-30 06:34:48.804621+00	\N
47	116	24	Si	ACTIVE	2025-08-30 06:34:48.804621+00	\N
48	116	22	Todos	ACTIVE	2025-08-30 06:34:48.804621+00	\N
49	116	20	Si	ACTIVE	2025-08-30 06:34:48.804621+00	\N
50	116	16	2x1 en bebidas	ACTIVE	2025-08-30 06:34:48.804621+00	\N
51	116	10	Masculino	ACTIVE	2025-08-30 06:34:48.804621+00	\N
52	117	8	Wi-Fi	ACTIVE	2025-08-30 07:27:32.297088+00	\N
53	117	12	18 - 24 años	ACTIVE	2025-08-30 07:27:32.297088+00	\N
54	117	14	Familiar	ACTIVE	2025-08-30 07:27:32.297088+00	\N
55	117	18	Casi todos los días	ACTIVE	2025-08-30 07:27:32.297088+00	\N
56	117	18	2 - 3 veces por semana	ACTIVE	2025-08-30 07:27:32.297088+00	\N
57	117	24	Si	ACTIVE	2025-08-30 07:27:32.297088+00	\N
58	117	22	Todos	ACTIVE	2025-08-30 07:27:32.297088+00	\N
59	117	20	Si	ACTIVE	2025-08-30 07:27:32.297088+00	\N
60	117	16	2x1 en bebidas	ACTIVE	2025-08-30 07:27:32.297088+00	\N
61	117	10	Femenino	ACTIVE	2025-08-30 07:27:32.297088+00	\N
\.


--
-- TOC entry 3645 (class 0 OID 81941)
-- Dependencies: 251
-- Data for Name: businesses; Type: TABLE DATA; Schema: business; Owner: mooi_user
--

COPY business.businesses (id, owner_id, name, description, contact_info, identity_document, category, category_description, has_app_delivery, payment_methods, accepts_reservations, age_range, target_population, low_client_days, cuisine_type, average_ticket, amenities, alcohol_type, customer_type, event_types, ambiance_type, promotions, subscription_type, status, guid, created_at, updated_at) FROM stdin;
2	142	Mi primer negocio	dfgdfg	\N	10448362731	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	ACTIVE	3c22018d-aa6f-410e-8394-e465f141614e	2025-08-30 05:39:16.06185+00	2025-08-30 05:39:16.06185+00
49	142	Mi negocio 2	werwer	\N	14205487878	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	ACTIVE	0c4d5f0e-e5cb-449b-a1d7-382dff3e8d32	2025-08-30 06:27:08.536288+00	2025-08-30 06:27:08.536288+00
50	142	Mi negocio 3	sdasd	\N	45448362731	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	ACTIVE	9e2e1daa-1dd0-414b-9298-53a8d7e57ad0	2025-08-30 06:28:45.948329+00	2025-08-30 06:28:45.948329+00
116	142	Victor Augusto lopez quito	werewr	\N	104348362731	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	ACTIVE	d10df62e-6275-4cde-9d9b-9a0fb3609251	2025-08-30 06:34:48.804621+00	2025-08-30 06:34:48.804621+00
117	142	Victor Augusto lopez quito	qweqwe	\N	10448362734	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	ACTIVE	20c67f46-a451-4b43-92b2-ad8152bc2b2f	2025-08-30 07:27:32.297088+00	2025-08-30 07:27:32.297088+00
\.


--
-- TOC entry 3620 (class 0 OID 24597)
-- Dependencies: 226
-- Data for Name: maestro; Type: TABLE DATA; Schema: catalog; Owner: mooi_user
--

COPY catalog.maestro (id, name, is_profile, status, guid, created_at, updated_at) FROM stdin;
15	tipo_fodiee	f	ACTIVE	e174147d-5792-442a-bdae-601d87170636	2025-07-27 07:57:35.550451+00	2025-07-27 07:57:35.550451+00
8	tipo_comida_consume	f	ACTIVE	76e09124-b68a-4882-9707-c2eb00ffcfd7	2025-07-27 07:56:05.10466+00	2025-07-27 07:56:05.10466+00
9	consume_bebida	f	ACTIVE	d8971628-deab-4cec-b89b-d02acbeca45d	2025-07-27 07:56:28.661382+00	2025-07-27 07:56:28.661382+00
10	tipo_bebida_consume	f	ACTIVE	27229499-05b0-47d7-a6e2-25773bf2f24b	2025-07-27 07:56:41.582813+00	2025-07-27 07:56:41.582813+00
11	con_quien_sale	f	ACTIVE	7c1d4943-24fc-450e-930b-0d2c6a325d9c	2025-07-27 07:56:52.26603+00	2025-07-27 07:56:52.26603+00
12	tipo_evento	f	ACTIVE	af64349c-49d9-4d9a-9607-93800896e260	2025-07-27 07:57:02.239931+00	2025-07-27 07:57:02.239931+00
13	tipo_notificacion	f	ACTIVE	ca6f6f9e-0810-4058-ae8d-ffde4e7f56bb	2025-07-27 07:57:15.788309+00	2025-07-27 07:57:15.788309+00
14	rango_dinero_consume	f	ACTIVE	c3ccd879-5fab-4d34-920a-6f47c824cc79	2025-07-27 07:57:25.958835+00	2025-07-27 07:57:25.958835+00
2	categoria_establecimiento	f	ACTIVE	720c03ba-a7df-4e40-bfad-d2459bf0dfb6	2025-07-27 07:54:33.409686+00	2025-07-27 07:54:33.409686+00
1	amenidades	t	ACTIVE	e94687c9-9699-43dd-9fa2-5f6d646e3d83	2025-07-27 07:54:23.484522+00	2025-07-27 07:54:23.484522+00
3	genero	t	ACTIVE	e2a836fb-e47b-47e2-9dbc-e96f93b6c0fc	2025-07-27 07:54:43.324202+00	2025-07-27 07:54:43.324202+00
4	rango_edad	t	ACTIVE	7ab09e5e-06a2-4f9c-b83f-534304584f4b	2025-07-27 07:55:12.678568+00	2025-07-27 07:55:12.678568+00
5	tipo_ambiente	t	ACTIVE	276f5383-5459-493a-bb6f-f83ec9b1e858	2025-07-27 07:55:22.23497+00	2025-07-27 07:55:22.23497+00
6	tipo_promocion	t	ACTIVE	1377c7cb-25ca-467b-afdf-a5c10ed6b2e1	2025-07-27 07:55:39.942156+00	2025-07-27 07:55:39.942156+00
7	frecuencia_salida	t	ACTIVE	3557f672-9fa0-47e7-8877-e9477035b63c	2025-07-27 07:55:52.10013+00	2025-07-27 07:55:52.10013+00
18	apps_delivery	t	ACTIVE	4e6c3053-dc38-4054-a21c-2216af7316e9	2025-07-27 07:58:06.507466+00	2025-07-27 07:58:06.507466+00
16	metodo_de_pago	t	ACTIVE	df795d31-23bf-479b-aeb4-6f5e25d4f628	2025-07-27 07:57:47.885295+00	2025-07-27 07:57:47.885295+00
17	acepta_reservaciones	t	ACTIVE	558561f3-f51c-4937-a354-5329340e8175	2025-07-27 07:57:56.876602+00	2025-07-27 07:57:56.876602+00
\.


--
-- TOC entry 3622 (class 0 OID 24614)
-- Dependencies: 228
-- Data for Name: maestro_det; Type: TABLE DATA; Schema: catalog; Owner: mooi_user
--

COPY catalog.maestro_det (id, maestro_id, name, description, status, guid, created_at, updated_at) FROM stdin;
1	1	Wi-Fi		ACTIVE	d5e1c254-eba6-40eb-b0bf-4538fc250a15	2025-07-27 08:01:17.205413+00	2025-07-27 08:01:17.205413+00
2	1	Estacionamiento		ACTIVE	840d65b9-b68e-44fd-aad0-85cae3a78a1f	2025-07-27 08:01:34.262978+00	2025-07-27 08:01:34.262978+00
3	1	Valet parking		ACTIVE	2e727412-be03-49bf-be07-792c39f21141	2025-07-27 08:01:50.140362+00	2025-07-27 08:01:50.140362+00
4	2	Cervecerías		ACTIVE	b32e4dc8-1192-491e-9905-6078734a365f	2025-07-27 08:02:21.715937+00	2025-07-27 08:02:21.715937+00
5	2	Fast Food		ACTIVE	c8feab35-c659-4e4c-ba0f-81e0b62d3b78	2025-07-27 08:02:34.742831+00	2025-07-27 08:02:34.742831+00
6	2	Terraza		ACTIVE	5cca990a-3e5a-4714-ae24-755d06388acc	2025-07-27 08:02:45.286945+00	2025-07-27 08:02:45.286945+00
7	2	Mezcalerías		ACTIVE	e49096c8-3a28-47cd-9bf5-e7d820f9eb57	2025-07-27 08:02:55.906787+00	2025-07-27 08:02:55.906787+00
8	2	Live Music		ACTIVE	af20971b-6f02-4640-a5a8-4b0a3f44d2db	2025-07-27 08:03:08.169341+00	2025-07-27 08:03:08.169341+00
9	3	Masculino		ACTIVE	8629d67f-7412-46a7-a4ed-b1560acdbee7	2025-07-27 08:03:24.699917+00	2025-07-27 08:03:24.699917+00
10	3	Femenino		ACTIVE	415db74a-8798-49d6-a1cb-bb9bb5b73207	2025-07-27 08:03:37.238248+00	2025-07-27 08:03:37.238248+00
11	3	No binario		ACTIVE	7f0c3006-9287-428d-9032-65bbbf7b32de	2025-07-27 08:03:52.997089+00	2025-07-27 08:03:52.997089+00
12	3	Prefiero no decirlo		ACTIVE	33c8d0bc-8b1d-4872-af87-89473e370176	2025-07-27 08:04:02.140384+00	2025-07-27 08:04:02.140384+00
13	4	18 - 24 años		ACTIVE	9dd69869-896e-4dd7-968e-18dd9410e6cc	2025-07-27 08:04:18.999852+00	2025-07-27 08:04:18.999852+00
14	4	25 - 35 años		ACTIVE	97402fc9-0104-4492-b243-010928d9466d	2025-07-27 08:04:36.211917+00	2025-07-27 08:04:36.211917+00
15	4	36 - 44 años		ACTIVE	a33bc472-afeb-49c6-ae6c-bc9c50d922e0	2025-07-27 08:04:46.929406+00	2025-07-27 08:04:46.929406+00
16	4	más de 45 años		ACTIVE	57cebfcb-946d-4a7e-8eeb-087da6d80d9c	2025-07-27 08:04:57.95562+00	2025-07-27 08:04:57.95562+00
17	5	Familiar		ACTIVE	3484e96d-df52-479e-b5a4-5181e7905dd8	2025-07-27 08:05:18.016055+00	2025-07-27 08:05:18.016055+00
18	5	VIP / Exclusivo		ACTIVE	e526322f-824c-49e9-ac6e-da347ec947e9	2025-07-27 08:05:34.290862+00	2025-07-27 08:05:34.290862+00
19	6	2x1 en bebidas		ACTIVE	557e0d11-3afb-4858-b82b-83cd14bd7e68	2025-07-27 08:05:51.781063+00	2025-07-27 08:05:51.781063+00
20	6	Descuentos en comida		ACTIVE	b663b00f-beea-4ceb-8a91-41f6fadac360	2025-07-27 08:06:04.110256+00	2025-07-27 08:06:04.110256+00
21	6	Eventos exclusivos y preventas		ACTIVE	5cce4fe3-0c6d-4fc7-a00f-6b30f2d8a016	2025-07-27 08:06:25.441647+00	2025-07-27 08:06:25.441647+00
22	6	Experiencias VIP		ACTIVE	32cb4f7d-0566-4460-bc01-feaa6f2a4fc1	2025-07-27 08:06:36.270296+00	2025-07-27 08:06:36.270296+00
23	7	Casi todos los días		ACTIVE	4ab79dbd-e4e0-4942-be4a-7045aef4d85c	2025-07-27 08:06:59.460058+00	2025-07-27 08:06:59.460058+00
24	7	2 - 3 veces por semana		ACTIVE	2a1641e8-740d-463d-bf3d-93637cac96f5	2025-07-27 08:07:08.032253+00	2025-07-27 08:07:08.032253+00
25	8	Comida gurmet / de autor		ACTIVE	59bd064d-3107-4119-98d8-78a8a5b2f6bb	2025-07-27 08:07:22.129275+00	2025-07-27 08:07:22.129275+00
26	8	Dulces y postres		ACTIVE	96e8ae21-3bbb-4b87-91d6-f6af7b1ff2c8	2025-07-27 08:07:31.559637+00	2025-07-27 08:07:31.559637+00
27	14	Más de $50 USD		ACTIVE	2060bf68-6556-4bca-bbcd-6df9530291c6	2025-07-27 08:10:36.417458+00	2025-07-27 08:10:36.417458+00
28	14	$25 - $50 USD		ACTIVE	917b3464-e9e4-44a8-9a0c-ffe0f38868d8	2025-07-27 08:10:48.216068+00	2025-07-27 08:10:48.216068+00
29	9	La ubicación y accesibilidad		ACTIVE	18fc2c86-6836-418f-a4cb-fdf24d977138	2025-07-27 08:11:04.122547+00	2025-07-27 08:11:04.122547+00
30	9	Sí, regularmente		ACTIVE	74415d42-a204-4363-85d0-9070f84a2bf6	2025-07-27 08:11:14.527109+00	2025-07-27 08:11:14.527109+00
31	10	Licores fuertes		ACTIVE	faa57192-cd84-4f42-8518-7e3dc89ca9f6	2025-07-27 08:11:28.52155+00	2025-07-27 08:11:28.52155+00
32	10	Cerveza		ACTIVE	217e613f-b0d4-44ef-99f6-9e1bedc7af93	2025-07-27 08:11:38.203055+00	2025-07-27 08:11:38.203055+00
33	10	Vino		ACTIVE	b26901a5-0528-4e03-b4bd-6bbb4dfee572	2025-07-27 08:11:49.303084+00	2025-07-27 08:11:49.303084+00
34	11	Amigos		ACTIVE	a8de71b3-ed59-4d7f-a593-4b283ba34bdf	2025-07-27 08:12:07.977537+00	2025-07-27 08:12:07.977537+00
35	11	Familia		ACTIVE	002bda2b-4e95-407b-8984-12063affdfb2	2025-07-27 08:12:18.507951+00	2025-07-27 08:12:18.507951+00
36	11	Solo/a		ACTIVE	fb83dd76-703e-446f-a77b-a30f980cb2bc	2025-07-27 08:12:27.928579+00	2025-07-27 08:12:27.928579+00
37	11	Pareja		ACTIVE	d41560cc-fa46-4df3-b33b-9b0a861594c8	2025-07-27 08:12:37.714816+00	2025-07-27 08:12:37.714816+00
38	12	Eventos deportivos		ACTIVE	81d4a588-beea-48b4-bf35-de42a042a52d	2025-07-27 08:12:50.352592+00	2025-07-27 08:12:50.352592+00
39	12	Charlas, conferencias y networking		ACTIVE	03c2a9da-e7a2-498f-86a2-a41cc7114ebc	2025-07-27 08:13:00.214839+00	2025-07-27 08:13:00.214839+00
40	13	Mensajes de texto		ACTIVE	6c53dd7e-419d-4285-9a7f-b26174fbeba5	2025-07-27 08:13:13.864193+00	2025-07-27 08:13:13.864193+00
41	13	Notificaciones en la app		ACTIVE	a2a0b724-36a9-408f-81e2-641e64def0e2	2025-07-27 08:13:23.65276+00	2025-07-27 08:13:23.65276+00
42	13	Por Whatsapp		ACTIVE	cb369492-c17c-4fa4-a8a0-75158d20177c	2025-07-27 08:13:37.054941+00	2025-07-27 08:13:37.054941+00
47	16	Todos		ACTIVE	f11631be-bd81-43e9-8d7d-432227bc55b0	2025-07-27 08:14:45.303866+00	2025-07-27 08:14:45.303866+00
48	16	Solo efectivo		ACTIVE	0b78cd3e-10d0-4906-bcae-a0ae51eba756	2025-07-27 08:14:56.196242+00	2025-07-27 08:14:56.196242+00
52	17	No	N	ACTIVE	a4809a58-ac2b-4f63-9771-3c7db380a925	2025-07-27 08:16:00.401629+00	2025-07-27 08:16:00.401629+00
51	17	Si	S	ACTIVE	6b912af5-661f-46e6-8a5c-6aa5afab2078	2025-07-27 08:15:39.423516+00	2025-07-27 08:15:39.423516+00
49	18	Si	S	ACTIVE	966dea1e-5be0-4701-a4fb-49dc1e46f675	2025-07-27 08:15:14.508535+00	2025-07-27 08:15:14.508535+00
50	18	No	N	ACTIVE	741e0887-9b75-4afd-8f6f-9bf3a220a317	2025-07-27 08:15:28.031746+00	2025-07-27 08:15:28.031746+00
43	15	Delux	Buscas lujo y exclusividad. Le atraen restaurantes sofisticados con menús gourmet e innovadores. Estás dispuesto a gastar más por una experiencia premium, donde la calidad y el servicio sean excepcionales, y todo esté a la altura de tus expectativas.	ACTIVE	833b64b3-40a8-4022-a2c1-88b283fcd4d4	2025-07-27 08:13:48.516052+00	2025-07-27 08:13:48.516052+00
44	15	Clásico	Prefieres lugares tradicionales, con comida casera y ambientes acogedores. Buscas menús sencillos y platos que le recuerdan a tu infancia. No te interesan las tendencias arriesgadas, solo disfrutar de lo conocido y de calidad.	ACTIVE	7c3df189-dd54-4452-8b35-c1d3bfef1501	2025-07-27 08:14:00.064996+00	2025-07-27 08:14:00.064996+00
45	15	Zen	Valoras la paz y el bienestar. Prefiere opciones saludables como comida orgánica, vegetariana o vegana, en ambientes tranquilos y minimalistas. Te gusta disfrutar de la comida de manera relajada, sin prisas, buscando siempre equilibrio y armonía.	ACTIVE	3edf3382-99bf-496a-bea3-175553d1a504	2025-07-27 08:14:15.019059+00	2025-07-27 08:14:15.019059+00
46	15	Rave	Eres fiestero y buscas lugares vibrantes con música alta ambiente enérgico. Te encantan las fiestas, eventos con DJ’s y promociones de bebidas. Siempre está en busca de experiencias sociales emocionantes donde pueda disfrutar con amigos y bailar hasta el amanecer.	ACTIVE	130a142a-60b3-4f74-b1b0-345ac96c9811	2025-07-27 08:14:25.54983+00	2025-07-27 08:14:25.54983+00
\.


--
-- TOC entry 3624 (class 0 OID 24633)
-- Dependencies: 230
-- Data for Name: preferencia; Type: TABLE DATA; Schema: catalog; Owner: mooi_user
--

COPY catalog.preferencia (id, maestro_id, question, profile_status, multiple_selection, status, guid, created_at, updated_at) FROM stdin;
5	8	Question 1	U	f	DELETED	c10b4cd0-bf2a-4320-b40e-8d451272860d	2025-07-27 17:14:51.448563+00	2025-07-27 17:14:51.448563+00
6	8	Question 2	N	f	DELETED	88d0e84a-faea-456a-83fd-30a40951f8ad	2025-07-27 17:14:51.448563+00	2025-07-27 17:14:51.448563+00
8	1	Amenidades	N	t	ACTIVE	8964dfc5-b2ce-41a4-8b06-efc54db895f2	2025-07-27 17:29:33.333378+00	2025-07-27 17:29:33.333378+00
7	1	¿Qué importa más al elegir un lugar para comer? 	U	t	ACTIVE	1363c4e1-23c1-4c81-a5ae-1d2f338d43eb	2025-07-27 17:29:33.333378+00	2025-07-27 17:29:33.333378+00
9	3	¿Con qué género te identificas?	U	f	ACTIVE	cf1b34c0-c3aa-4270-98ad-3f59827b3c64	2025-07-27 17:31:24.571755+00	2025-07-27 17:31:24.571755+00
12	4	¿Cuál es el rango de edad al que estás dirigido?	N	t	ACTIVE	f67a1e77-8869-440e-8668-bf2b65cc27e0	2025-07-27 17:32:30.534563+00	2025-07-27 17:32:30.534563+00
11	4	¿Cuál es tu edad?	U	f	ACTIVE	d2fd6f3a-b346-477e-a439-716c7f5614e5	2025-07-27 17:32:30.534563+00	2025-07-27 17:32:30.534563+00
13	5	¿Qué ambiente prefieres cuando sales de noche?	U	t	ACTIVE	415a0a4c-654e-4109-b8a9-b5b1864d6218	2025-07-27 17:36:22.022793+00	2025-07-27 17:36:22.022793+00
15	6	¿Qué tipo de promociones te interesan más?	U	t	ACTIVE	fefc6023-ae8a-4c9a-9d61-6918ce80a85e	2025-07-27 17:37:23.019194+00	2025-07-27 17:37:23.019194+00
18	7	¿Cuantos dias al mes tienes menos clientela?	N	t	ACTIVE	d0836a45-fcf2-4bb2-a3ca-e226b185b55c	2025-07-27 17:42:34.456379+00	2025-07-27 17:42:34.456379+00
17	7	¿Con qué frecuencia sales?	U	f	ACTIVE	5d3e2581-6172-46b1-9c99-6af0c6768231	2025-07-27 17:42:34.456379+00	2025-07-27 17:42:34.456379+00
10	3	¿Estas dirigido a un sector de la problación en particular?	N	f	ACTIVE	17d97633-57df-4fb9-9fb3-e83b6a4c37dd	2025-07-27 17:31:24.571755+00	2025-07-27 17:31:24.571755+00
16	6	¿Actualmente que tipo de promociones son las que mas manejas?	N	f	ACTIVE	e078fc66-fba7-45a5-b73f-405406e1d01b	2025-07-27 17:37:23.019194+00	2025-07-27 17:37:23.019194+00
14	5	¿Cuál es el tipo de ambiente de tu negocio?	N	t	ACTIVE	6e992c16-a26b-4f16-b691-6529cba76889	2025-07-27 17:36:22.022793+00	2025-07-27 17:36:22.022793+00
19	18	Question 1	U	f	ACTIVE	5fd1fe07-47d0-4e43-a21e-7c2a92ac1ed9	2025-08-29 08:57:02.077219+00	2025-08-29 08:57:02.077219+00
20	18	Question 2	N	f	ACTIVE	3497fe63-3dde-4d75-a235-80be700e0ee5	2025-08-29 08:57:02.077219+00	2025-08-29 08:57:02.077219+00
21	16	Question 1	U	f	ACTIVE	bd0bfe89-567b-41fa-8022-bb956b14f2a7	2025-08-29 08:57:13.302604+00	2025-08-29 08:57:13.302604+00
22	16	Question 2	N	f	ACTIVE	4ee57cdb-0bfc-4528-a58d-5bd623de60bb	2025-08-29 08:57:13.302604+00	2025-08-29 08:57:13.302604+00
23	17	Question 1	U	f	ACTIVE	45a59a85-fb90-4259-ac23-e13d92d8a906	2025-08-29 08:57:24.347478+00	2025-08-29 08:57:24.347478+00
24	17	Question 2	N	f	ACTIVE	7015983d-b296-40e3-942d-5968a6252267	2025-08-29 08:57:24.347478+00	2025-08-29 08:57:24.347478+00
\.


--
-- TOC entry 3626 (class 0 OID 24653)
-- Dependencies: 232
-- Data for Name: countries; Type: TABLE DATA; Schema: location; Owner: mooi_user
--

COPY location.countries (id, name, locale_name, abbreviation, currency, currency_symbol, phone_code, nationality, launch_status, status, guid, created_at, updated_at) FROM stdin;
34	we	te	we	we	e		we	f	INACTIVE	da5bbac0-3e58-4135-89dc-334e3a34cdf3	2025-07-15 19:06:02.852505+00	2025-07-15 19:06:02.852505+00
36	Mexico	MX	MX	we	we		we	t	ACTIVE	e1785bb5-d1fb-4201-99c7-00bdfaec9949	2025-07-15 19:07:56.643391+00	2025-07-15 19:07:56.643391+00
\.


--
-- TOC entry 3628 (class 0 OID 24670)
-- Dependencies: 234
-- Data for Name: regions; Type: TABLE DATA; Schema: location; Owner: mooi_user
--

COPY location.regions (id, country_id, name, code, zip_code, status, guid, created_at, updated_at) FROM stdin;
1	36	Los Angeles	LA	234	ACTIVE	cfa2dd5c-bc19-47b3-badc-d60e59d01cf5	2025-08-28 09:14:06.253125+00	2025-08-28 09:14:06.253125+00
2	36	Los Angeles	LA	234	ACTIVE	8cb9aa63-e9c8-42f4-a80c-0d51a47e8199	2025-08-28 09:15:07.420014+00	2025-08-28 09:15:07.420014+00
3	36	wer	wer	23	ACTIVE	4dc193f8-47d7-4583-9265-44c444fb0066	2025-08-28 09:40:41.736867+00	2025-08-28 09:40:41.736867+00
4	36	wer	wer	23	ACTIVE	b776280d-88d4-4ff7-9be2-95f064ad088e	2025-08-28 09:40:45.140419+00	2025-08-28 09:40:45.140419+00
5	36	434	swe	32	ACTIVE	e7c08f6f-f518-4e4f-ba70-7e1aee2ddd5a	2025-08-28 09:41:21.247495+00	2025-08-28 09:41:21.247495+00
6	34	hola	mundo	234	ACTIVE	408be163-1b86-4f17-b369-4f875de40d1a	2025-08-28 09:46:15.756927+00	2025-08-28 09:46:15.756927+00
7	34	23	23	q	ACTIVE	d6b15389-4434-432c-8b04-ef55265a641a	2025-08-28 09:47:28.405118+00	2025-08-28 09:47:28.405118+00
8	34	qqqq	qqq	ww	ACTIVE	bf5aad33-5b27-4dc3-bc4c-65292ed8ceae	2025-08-28 09:47:48.235549+00	2025-08-28 09:47:48.235549+00
9	34	sa	asd	asd	ACTIVE	bfdc088a-73b0-4525-9297-75bb35b8b1ad	2025-08-28 09:49:56.520364+00	2025-08-28 09:49:56.520364+00
10	34	we	wer	we	ACTIVE	1b614858-80cd-46ec-8588-548a5835440a	2025-08-28 09:52:22.389774+00	2025-08-28 09:52:22.389774+00
11	34	344443	weww	www	ACTIVE	7e57fe02-138e-45d5-a678-691bf6bdbfe6	2025-08-28 09:52:30.459612+00	2025-08-28 09:52:30.459612+00
\.


--
-- TOC entry 3641 (class 0 OID 40980)
-- Dependencies: 247
-- Data for Name: notifications; Type: TABLE DATA; Schema: shared; Owner: mooi_user
--

COPY shared.notifications (id, guid, user_id, type, subject, message, token, token_expiration, is_read, is_sent, channel, created_at) FROM stdin;
2	cc9e7534-0775-4edf-9007-697fb233f7c1	36	WELCOME	Bienvenido a Mooi	<h1>¡Hola!</h1><p>Gracias por registrarte en <strong>Mooi</strong>.</p>	\N	\N	f	f	EMAIL	2025-07-03 17:32:13.301552
3	7c4441af-b908-477f-8213-7af187b98402	\N	WELCOME	Bienvenido a Mooi	<h1>¡Hola!</h1><p>Gracias por registrarte en <strong>Mooi</strong>.</p>	\N	\N	f	f	EMAIL	2025-07-13 05:56:44.903902
4	88708352-4dcc-43c5-a4ba-d04fea4b2848	142	WELCOME	Bienvenido a Mooi	<h1>¡Hola!</h1><p>Gracias por registrarte en <strong>Mooi</strong>.</p>	\N	\N	f	f	EMAIL	2025-07-13 06:50:19.900425
37	070bcecd-8926-40cb-b0b5-64f0d1bb0a8b	175	WELCOME	Bienvenido a Mooi	<h1>¡Hola!</h1><p>Gracias por registrarte en <strong>Mooi</strong>.</p>	\N	\N	f	f	EMAIL	2025-07-13 07:03:04.860082
38	922a4b66-ff0b-4127-80dd-ef6168e98132	176	WELCOME	Bienvenido a Mooi	<h1>¡Hola!</h1><p>Gracias por registrarte en <strong>Mooi</strong>.</p>	\N	\N	f	f	EMAIL	2025-07-13 07:25:23.501138
39	84c69e7f-b0e4-45f8-87b9-1fa582517a7c	177	WELCOME	Bienvenido a Mooi	<h1>¡Hola!</h1><p>Gracias por registrarte en <strong>Mooi</strong>.</p>	\N	\N	f	f	EMAIL	2025-07-13 07:32:50.573288
40	647a8597-cb35-4a78-8a4c-2fc0c3f8bc2e	178	WELCOME	Bienvenido a Mooi	<h1>¡Hola!</h1><p>Gracias por registrarte en <strong>Mooi</strong>.</p>	\N	\N	f	f	EMAIL	2025-07-13 07:54:15.281673
73	0dd71ba8-19b0-4672-be42-16d93c9311a8	211	WELCOME	Bienvenido a Mooi	<h1>¡Hola!</h1><p>Gracias por registrarte en <strong>Mooi</strong>.</p>	\N	\N	f	f	EMAIL	2025-07-13 07:58:25.680352
74	e3353ba8-ecba-4e2d-9445-36f9ddec63d2	212	WELCOME	Bienvenido a Mooi	<h1>¡Hola!</h1><p>Gracias por registrarte en <strong>Mooi</strong>.</p>	\N	\N	f	f	EMAIL	2025-07-13 08:44:55.466279
75	3e0a9d8e-1dbe-4fcd-95b9-36636b56c665	213	WELCOME	Bienvenido a Mooi	<h1>¡Hola!</h1><p>Gracias por registrarte en <strong>Mooi</strong>.</p>	\N	\N	f	f	EMAIL	2025-07-13 09:49:11.484516
76	4b468e0c-e515-4edf-b20e-9a66265fa722	214	WELCOME	Bienvenido a Mooi	<h1>¡Hola!</h1><p>Gracias por registrarte en <strong>Mooi</strong>.</p>	\N	\N	f	f	EMAIL	2025-07-13 09:57:46.074684
77	2ca57353-f15d-42c0-a6f0-1c08235840f4	215	WELCOME	Bienvenido a Mooi	<h1>¡Hola!</h1><p>Gracias por registrarte en <strong>Mooi</strong>.</p>	\N	\N	f	f	EMAIL	2025-07-19 02:26:01.340194
78	672a8af2-aa18-4062-a16b-25cf20d4794c	216	WELCOME	Bienvenido a Mooi	<h1>¡Hola!</h1><p>Gracias por registrarte en <strong>Mooi</strong>.</p>	\N	\N	f	f	EMAIL	2025-07-22 00:01:02.496736
\.


--
-- TOC entry 3639 (class 0 OID 24785)
-- Dependencies: 245
-- Data for Name: menus; Type: TABLE DATA; Schema: ui; Owner: mooi_user
--

COPY ui.menus (id, parent_id, name, description, icon, link, menu_order, status, guid, created_at, updated_at) FROM stdin;
1	\N	Seguridad	aaa			9	ACTIVE	9c8d27b7-14fa-4478-a206-4dc88034569e	2025-06-30 05:10:24.001114+00	2025-06-30 05:10:24.001114+00
7	\N	Configuración	sección de configuración			7	ACTIVE	f598afa7-7e2b-444b-9629-5393933c3379	2025-07-13 11:35:02.614573+00	2025-07-13 11:35:02.614573+00
9	\N	Logs	Monitoreo de errores del sistema			15	ACTIVE	625c18a8-b594-4523-bdb7-894254abcd9a	2025-07-13 19:36:27.098441+00	2025-07-13 19:36:27.098441+00
19	\N	Establecimientos	Menú de configuración de establecimientos			2	ACTIVE	4f3a0e6e-aef3-4c25-8e47-3e3d6abe8010	2025-07-27 06:29:58.607715+00	2025-07-27 06:29:58.607715+00
24	\N	uploads3	sdfsdf	wer	link	1	DELETED	fec8afe0-94dc-4178-a7d4-c078cd4cdc06	2025-08-16 07:32:14.301841+00	2025-08-16 07:32:14.301841+00
4	1	Gestión de permisos	aa	home	/mooi/security/role-menu-permissions	3	ACTIVE	cb76fbab-434a-4015-94bb-fd00fca52e84	2025-06-30 05:10:24.006686+00	2025-06-30 05:10:24.006686+00
2	1	Gestión de roles	aa	home	/mooi/security/roles	1	ACTIVE	d1e0159a-71db-4655-bea1-d864625a19dc	2025-06-30 05:10:24.004385+00	2025-06-30 05:10:24.004385+00
12	7	Detalle de maestro	Administración de los detalles de maestros	pi pi-objects-column	/mooi/config/maestro-detalles	3	ACTIVE	697fd4fd-4180-4356-8540-44e74812cd15	2025-07-13 19:45:36.143348+00	2025-07-13 19:45:36.143348+00
11	7	Maestros	Administración de tablas maestras del sistema	pi pi-microsoft	/mooi/config/maestros	2	ACTIVE	1581605d-3921-4756-9b75-5c1c7b4522ce	2025-07-13 19:44:21.352488+00	2025-07-13 19:44:21.352488+00
8	7	Paises	Administración de paises	pi pi-globe	/mooi/config/paises	1	ACTIVE	181038e7-6bd8-4f01-832f-6515f912f120	2025-07-13 11:37:11.358312+00	2025-07-13 11:37:11.358312+00
22	7	Preferencia de usuario	Administración de las preferencias de usuario	pi pi-list-check	/mooi/config/preferencias	4	ACTIVE	ccb420c1-4b61-4522-8291-806a55a8219c	2025-07-27 08:34:19.237841+00	2025-07-27 08:34:19.237841+00
10	9	Visualizador de Logs	Visualiza los errores que ocurren en el sistema	home	/mooi/logs/logger	1	ACTIVE	08ac6b68-d69f-466e-8935-5b502c724289	2025-07-13 19:37:42.007897+00	2025-07-13 19:37:42.007897+00
14	\N	Home 2	Home	home	/mooi	1	DELETED	7fc1c1c8-304b-41a7-972a-370bde5456a3	2025-07-27 03:38:10.925306+00	2025-07-27 03:38:10.925306+00
6	5	Home	Dashboard	pi pi-home	/mooi	1	ACTIVE	22f5a9e4-1234-4c7f-b7c7-e5c7667f963d	2025-06-30 05:10:24.008629+00	2025-06-30 05:10:24.008629+00
5	\N	Principal	Administración			1	ACTIVE	bfd5a448-1864-4c55-b9c9-e43e2032fb8a	2025-06-30 05:10:24.00763+00	2025-06-30 05:10:24.00763+00
21	19	Mi negoccio	Lista los ajustes del negocio activo o seleccionado	pi pi-warehouse	/mooi/negocio/mi-negocio	1	ACTIVE	aa107dc2-9672-4406-b2e7-bdfd56c922cd	2025-07-27 06:34:35.557236+00	2025-07-27 06:34:35.557236+00
25	\N	qweqwe	qweqew	qq	qwe	23	ACTIVE	e2a5cd94-da3b-4471-815f-e36e97a2eeb6	2025-08-28 09:42:44.367277+00	2025-08-28 09:42:44.367277+00
20	19	Sucursales	Registro de nuevos establecimientos	pi pi-plus-circle	/mooi/negocio/sucursales	2	ACTIVE	9714e8a7-05c5-4071-a707-99a8b06d3a91	2025-07-27 06:32:15.019149+00	2025-07-27 06:32:15.019149+00
15	5	Analíticas	Analíticas de los negocios	pi pi-chart-bar	/mooi/analiticas	2	ACTIVE	0d55a284-3033-416f-a2a1-3677182229aa	2025-07-27 04:10:20.219441+00	2025-07-27 04:10:20.219441+00
18	5	Menú	Administración del menú de los negocios	pi pi-th-large	/mooi/menu	5	ACTIVE	2397bf03-9fb4-42cb-94a4-50b8841b48e6	2025-07-27 04:12:10.360182+00	2025-07-27 04:12:10.360182+00
3	1	Gestión de menu	556	home	/mooi/security/menus	2	ACTIVE	ce1a11d3-6c87-41d5-8b2c-fdb15a1b644a	2025-06-30 05:10:24.005539+00	2025-06-30 05:10:24.005539+00
16	5	Reservaciones	Administración de reservas	pi pi-file-edit	/mooi/reservaciones	3	ACTIVE	13a397e0-1f24-4b88-bdaa-fb29a4846431	2025-07-27 04:10:59.722518+00	2025-07-27 04:10:59.722518+00
17	5	Promociones	Administración de promociones	pi pi-percentage	/mooi/promociones	4	ACTIVE	9b747ee4-5afb-497c-905e-9b84a8412331	2025-07-27 04:11:36.12489+00	2025-07-27 04:11:36.12489+00
23	\N	demo	demo	wer	link	1	DELETED	24506331-4097-40a4-b1a6-fae7bbfee84c	2025-08-16 07:29:33.485482+00	2025-08-16 07:29:33.485482+00
\.


--
-- TOC entry 3676 (class 0 OID 0)
-- Dependencies: 223
-- Name: audit_log_id_seq; Type: SEQUENCE SET; Schema: audit; Owner: mooi_user
--

SELECT pg_catalog.setval('audit.audit_log_id_seq', 394, true);


--
-- TOC entry 3677 (class 0 OID 0)
-- Dependencies: 248
-- Name: email_verification_codes_id_seq; Type: SEQUENCE SET; Schema: auth; Owner: mooi_user
--

SELECT pg_catalog.setval('auth.email_verification_codes_id_seq', 4, true);


--
-- TOC entry 3678 (class 0 OID 0)
-- Dependencies: 235
-- Name: permissions_id_seq; Type: SEQUENCE SET; Schema: auth; Owner: mooi_user
--

SELECT pg_catalog.setval('auth.permissions_id_seq', 55, true);


--
-- TOC entry 3679 (class 0 OID 0)
-- Dependencies: 239
-- Name: profiles_id_seq; Type: SEQUENCE SET; Schema: auth; Owner: mooi_user
--

SELECT pg_catalog.setval('auth.profiles_id_seq', 216, true);


--
-- TOC entry 3680 (class 0 OID 0)
-- Dependencies: 237
-- Name: roles_id_seq; Type: SEQUENCE SET; Schema: auth; Owner: mooi_user
--

SELECT pg_catalog.setval('auth.roles_id_seq', 5, true);


--
-- TOC entry 3681 (class 0 OID 0)
-- Dependencies: 241
-- Name: users_id_seq; Type: SEQUENCE SET; Schema: auth; Owner: mooi_user
--

SELECT pg_catalog.setval('auth.users_id_seq', 216, true);


--
-- TOC entry 3682 (class 0 OID 0)
-- Dependencies: 252
-- Name: business_branches_id_seq; Type: SEQUENCE SET; Schema: business; Owner: mooi_user
--

SELECT pg_catalog.setval('business.business_branches_id_seq', 1, true);


--
-- TOC entry 3683 (class 0 OID 0)
-- Dependencies: 254
-- Name: business_images_id_seq; Type: SEQUENCE SET; Schema: business; Owner: mooi_user
--

SELECT pg_catalog.setval('business.business_images_id_seq', 1, false);


--
-- TOC entry 3684 (class 0 OID 0)
-- Dependencies: 257
-- Name: business_preferencia_id_seq; Type: SEQUENCE SET; Schema: business; Owner: mooi_user
--

SELECT pg_catalog.setval('business.business_preferencia_id_seq', 61, true);


--
-- TOC entry 3685 (class 0 OID 0)
-- Dependencies: 250
-- Name: businesses_id_seq; Type: SEQUENCE SET; Schema: business; Owner: mooi_user
--

SELECT pg_catalog.setval('business.businesses_id_seq', 117, true);


--
-- TOC entry 3686 (class 0 OID 0)
-- Dependencies: 227
-- Name: maestro_det_id_seq; Type: SEQUENCE SET; Schema: catalog; Owner: mooi_user
--

SELECT pg_catalog.setval('catalog.maestro_det_id_seq', 52, true);


--
-- TOC entry 3687 (class 0 OID 0)
-- Dependencies: 225
-- Name: maestro_id_seq; Type: SEQUENCE SET; Schema: catalog; Owner: mooi_user
--

SELECT pg_catalog.setval('catalog.maestro_id_seq', 20, true);


--
-- TOC entry 3688 (class 0 OID 0)
-- Dependencies: 229
-- Name: preferencia_id_seq; Type: SEQUENCE SET; Schema: catalog; Owner: mooi_user
--

SELECT pg_catalog.setval('catalog.preferencia_id_seq', 24, true);


--
-- TOC entry 3689 (class 0 OID 0)
-- Dependencies: 231
-- Name: countries_id_seq; Type: SEQUENCE SET; Schema: location; Owner: mooi_user
--

SELECT pg_catalog.setval('location.countries_id_seq', 36, true);


--
-- TOC entry 3690 (class 0 OID 0)
-- Dependencies: 233
-- Name: regions_id_seq; Type: SEQUENCE SET; Schema: location; Owner: mooi_user
--

SELECT pg_catalog.setval('location.regions_id_seq', 11, true);


--
-- TOC entry 3691 (class 0 OID 0)
-- Dependencies: 246
-- Name: notifications_id_seq; Type: SEQUENCE SET; Schema: shared; Owner: mooi_user
--

SELECT pg_catalog.setval('shared.notifications_id_seq', 78, true);


--
-- TOC entry 3692 (class 0 OID 0)
-- Dependencies: 244
-- Name: menus_id_seq; Type: SEQUENCE SET; Schema: ui; Owner: mooi_user
--

SELECT pg_catalog.setval('ui.menus_id_seq', 25, true);


--
-- TOC entry 3397 (class 2606 OID 24595)
-- Name: audit_log audit_log_pkey; Type: CONSTRAINT; Schema: audit; Owner: mooi_user
--

ALTER TABLE ONLY audit.audit_log
    ADD CONSTRAINT audit_log_pkey PRIMARY KEY (id);


--
-- TOC entry 3413 (class 2606 OID 98309)
-- Name: permissions code; Type: CONSTRAINT; Schema: auth; Owner: mooi_user
--

ALTER TABLE ONLY auth.permissions
    ADD CONSTRAINT code UNIQUE (code);


--
-- TOC entry 3438 (class 2606 OID 49183)
-- Name: email_verification_codes email_verification_codes_pkey; Type: CONSTRAINT; Schema: auth; Owner: mooi_user
--

ALTER TABLE ONLY auth.email_verification_codes
    ADD CONSTRAINT email_verification_codes_pkey PRIMARY KEY (id);


--
-- TOC entry 3415 (class 2606 OID 24696)
-- Name: permissions permissions_pkey; Type: CONSTRAINT; Schema: auth; Owner: mooi_user
--

ALTER TABLE ONLY auth.permissions
    ADD CONSTRAINT permissions_pkey PRIMARY KEY (id);


--
-- TOC entry 3421 (class 2606 OID 24743)
-- Name: profiles profiles_pkey; Type: CONSTRAINT; Schema: auth; Owner: mooi_user
--

ALTER TABLE ONLY auth.profiles
    ADD CONSTRAINT profiles_pkey PRIMARY KEY (id);


--
-- TOC entry 3448 (class 2606 OID 98342)
-- Name: role_menu_permission role_menu_permission_pkey; Type: CONSTRAINT; Schema: auth; Owner: mooi_user
--

ALTER TABLE ONLY auth.role_menu_permission
    ADD CONSTRAINT role_menu_permission_pkey PRIMARY KEY (role_id, menu_id, permission_id);


--
-- TOC entry 3417 (class 2606 OID 24714)
-- Name: roles roles_name_key; Type: CONSTRAINT; Schema: auth; Owner: mooi_user
--

ALTER TABLE ONLY auth.roles
    ADD CONSTRAINT roles_name_key UNIQUE (name);


--
-- TOC entry 3419 (class 2606 OID 24712)
-- Name: roles roles_pkey; Type: CONSTRAINT; Schema: auth; Owner: mooi_user
--

ALTER TABLE ONLY auth.roles
    ADD CONSTRAINT roles_pkey PRIMARY KEY (id);


--
-- TOC entry 3427 (class 2606 OID 24772)
-- Name: user_role user_role_pkey; Type: CONSTRAINT; Schema: auth; Owner: mooi_user
--

ALTER TABLE ONLY auth.user_role
    ADD CONSTRAINT user_role_pkey PRIMARY KEY (user_id, role_id);


--
-- TOC entry 3423 (class 2606 OID 24760)
-- Name: users users_email_key; Type: CONSTRAINT; Schema: auth; Owner: mooi_user
--

ALTER TABLE ONLY auth.users
    ADD CONSTRAINT users_email_key UNIQUE (email);


--
-- TOC entry 3425 (class 2606 OID 24758)
-- Name: users users_pkey; Type: CONSTRAINT; Schema: auth; Owner: mooi_user
--

ALTER TABLE ONLY auth.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- TOC entry 3444 (class 2606 OID 81972)
-- Name: business_branches business_branches_pkey; Type: CONSTRAINT; Schema: business; Owner: mooi_user
--

ALTER TABLE ONLY business.business_branches
    ADD CONSTRAINT business_branches_pkey PRIMARY KEY (id);


--
-- TOC entry 3446 (class 2606 OID 82007)
-- Name: business_images business_images_pkey; Type: CONSTRAINT; Schema: business; Owner: mooi_user
--

ALTER TABLE ONLY business.business_images
    ADD CONSTRAINT business_images_pkey PRIMARY KEY (id);


--
-- TOC entry 3450 (class 2606 OID 114699)
-- Name: business_preferencia business_preferencia_id; Type: CONSTRAINT; Schema: business; Owner: mooi_user
--

ALTER TABLE ONLY business.business_preferencia
    ADD CONSTRAINT business_preferencia_id PRIMARY KEY (id);


--
-- TOC entry 3440 (class 2606 OID 81956)
-- Name: businesses businesses_identity_document_key; Type: CONSTRAINT; Schema: business; Owner: mooi_user
--

ALTER TABLE ONLY business.businesses
    ADD CONSTRAINT businesses_identity_document_key UNIQUE (identity_document);


--
-- TOC entry 3442 (class 2606 OID 81954)
-- Name: businesses businesses_pkey; Type: CONSTRAINT; Schema: business; Owner: mooi_user
--

ALTER TABLE ONLY business.businesses
    ADD CONSTRAINT businesses_pkey PRIMARY KEY (id);


--
-- TOC entry 3403 (class 2606 OID 24625)
-- Name: maestro_det maestro_det_pkey; Type: CONSTRAINT; Schema: catalog; Owner: mooi_user
--

ALTER TABLE ONLY catalog.maestro_det
    ADD CONSTRAINT maestro_det_pkey PRIMARY KEY (id);


--
-- TOC entry 3399 (class 2606 OID 24609)
-- Name: maestro maestro_name_key; Type: CONSTRAINT; Schema: catalog; Owner: mooi_user
--

ALTER TABLE ONLY catalog.maestro
    ADD CONSTRAINT maestro_name_key UNIQUE (name);


--
-- TOC entry 3401 (class 2606 OID 24607)
-- Name: maestro maestro_pkey; Type: CONSTRAINT; Schema: catalog; Owner: mooi_user
--

ALTER TABLE ONLY catalog.maestro
    ADD CONSTRAINT maestro_pkey PRIMARY KEY (id);


--
-- TOC entry 3405 (class 2606 OID 24644)
-- Name: preferencia preferencia_pkey; Type: CONSTRAINT; Schema: catalog; Owner: mooi_user
--

ALTER TABLE ONLY catalog.preferencia
    ADD CONSTRAINT preferencia_pkey PRIMARY KEY (id);


--
-- TOC entry 3407 (class 2606 OID 24667)
-- Name: countries countries_name_key; Type: CONSTRAINT; Schema: location; Owner: mooi_user
--

ALTER TABLE ONLY location.countries
    ADD CONSTRAINT countries_name_key UNIQUE (name);


--
-- TOC entry 3409 (class 2606 OID 24665)
-- Name: countries countries_pkey; Type: CONSTRAINT; Schema: location; Owner: mooi_user
--

ALTER TABLE ONLY location.countries
    ADD CONSTRAINT countries_pkey PRIMARY KEY (id);


--
-- TOC entry 3411 (class 2606 OID 24679)
-- Name: regions regions_pkey; Type: CONSTRAINT; Schema: location; Owner: mooi_user
--

ALTER TABLE ONLY location.regions
    ADD CONSTRAINT regions_pkey PRIMARY KEY (id);


--
-- TOC entry 3434 (class 2606 OID 40994)
-- Name: notifications notifications_pkey; Type: CONSTRAINT; Schema: shared; Owner: mooi_user
--

ALTER TABLE ONLY shared.notifications
    ADD CONSTRAINT notifications_pkey PRIMARY KEY (id);


--
-- TOC entry 3436 (class 2606 OID 40996)
-- Name: notifications notifications_uuid_key; Type: CONSTRAINT; Schema: shared; Owner: mooi_user
--

ALTER TABLE ONLY shared.notifications
    ADD CONSTRAINT notifications_uuid_key UNIQUE (guid);


--
-- TOC entry 3429 (class 2606 OID 24799)
-- Name: menus menus_name_key; Type: CONSTRAINT; Schema: ui; Owner: mooi_user
--

ALTER TABLE ONLY ui.menus
    ADD CONSTRAINT menus_name_key UNIQUE (name);


--
-- TOC entry 3431 (class 2606 OID 24797)
-- Name: menus menus_pkey; Type: CONSTRAINT; Schema: ui; Owner: mooi_user
--

ALTER TABLE ONLY ui.menus
    ADD CONSTRAINT menus_pkey PRIMARY KEY (id);


--
-- TOC entry 3432 (class 1259 OID 41003)
-- Name: idx_notifications_user_type; Type: INDEX; Schema: shared; Owner: mooi_user
--

CREATE INDEX idx_notifications_user_type ON shared.notifications USING btree (user_id, type);


--
-- TOC entry 3473 (class 2620 OID 24744)
-- Name: profiles trg_audit_profiles; Type: TRIGGER; Schema: auth; Owner: mooi_user
--

CREATE TRIGGER trg_audit_profiles AFTER INSERT OR DELETE OR UPDATE ON auth.profiles FOR EACH ROW EXECUTE FUNCTION audit.fn_audit_trigger();


--
-- TOC entry 3472 (class 2620 OID 24715)
-- Name: roles trg_audit_roles; Type: TRIGGER; Schema: auth; Owner: mooi_user
--

CREATE TRIGGER trg_audit_roles AFTER INSERT OR DELETE OR UPDATE ON auth.roles FOR EACH ROW EXECUTE FUNCTION audit.fn_audit_trigger();


--
-- TOC entry 3474 (class 2620 OID 24766)
-- Name: users trg_audit_users; Type: TRIGGER; Schema: auth; Owner: mooi_user
--

CREATE TRIGGER trg_audit_users AFTER INSERT OR DELETE OR UPDATE ON auth.users FOR EACH ROW EXECUTE FUNCTION audit.fn_audit_trigger();


--
-- TOC entry 3468 (class 2620 OID 73730)
-- Name: maestro trigger_insert_preferencias; Type: TRIGGER; Schema: catalog; Owner: mooi_user
--

CREATE TRIGGER trigger_insert_preferencias AFTER INSERT ON catalog.maestro FOR EACH ROW EXECUTE FUNCTION catalog.insert_preferencias_on_profile();


--
-- TOC entry 3469 (class 2620 OID 73732)
-- Name: maestro trigger_update_preferencias_on_profile_change; Type: TRIGGER; Schema: catalog; Owner: mooi_user
--

CREATE TRIGGER trigger_update_preferencias_on_profile_change AFTER UPDATE ON catalog.maestro FOR EACH ROW WHEN ((old.is_profile IS DISTINCT FROM new.is_profile)) EXECUTE FUNCTION catalog.update_preferencias_on_profile_change();


--
-- TOC entry 3470 (class 2620 OID 24668)
-- Name: countries trg_audit_countries; Type: TRIGGER; Schema: location; Owner: mooi_user
--

CREATE TRIGGER trg_audit_countries AFTER INSERT OR DELETE OR UPDATE ON location.countries FOR EACH ROW EXECUTE FUNCTION audit.fn_audit_trigger();


--
-- TOC entry 3471 (class 2620 OID 24685)
-- Name: regions trg_audit_regions; Type: TRIGGER; Schema: location; Owner: mooi_user
--

CREATE TRIGGER trg_audit_regions AFTER INSERT OR DELETE OR UPDATE ON location.regions FOR EACH ROW EXECUTE FUNCTION audit.fn_audit_trigger();


--
-- TOC entry 3459 (class 2606 OID 49184)
-- Name: email_verification_codes email_verification_codes_user_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: mooi_user
--

ALTER TABLE ONLY auth.email_verification_codes
    ADD CONSTRAINT email_verification_codes_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- TOC entry 3463 (class 2606 OID 98348)
-- Name: role_menu_permission fk_menu; Type: FK CONSTRAINT; Schema: auth; Owner: mooi_user
--

ALTER TABLE ONLY auth.role_menu_permission
    ADD CONSTRAINT fk_menu FOREIGN KEY (menu_id) REFERENCES ui.menus(id) ON DELETE CASCADE;


--
-- TOC entry 3464 (class 2606 OID 98353)
-- Name: role_menu_permission fk_permission; Type: FK CONSTRAINT; Schema: auth; Owner: mooi_user
--

ALTER TABLE ONLY auth.role_menu_permission
    ADD CONSTRAINT fk_permission FOREIGN KEY (permission_id) REFERENCES auth.permissions(id) ON DELETE CASCADE;


--
-- TOC entry 3465 (class 2606 OID 98343)
-- Name: role_menu_permission fk_role; Type: FK CONSTRAINT; Schema: auth; Owner: mooi_user
--

ALTER TABLE ONLY auth.role_menu_permission
    ADD CONSTRAINT fk_role FOREIGN KEY (role_id) REFERENCES auth.roles(id) ON DELETE CASCADE;


--
-- TOC entry 3455 (class 2606 OID 24773)
-- Name: user_role user_role_role_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: mooi_user
--

ALTER TABLE ONLY auth.user_role
    ADD CONSTRAINT user_role_role_id_fkey FOREIGN KEY (role_id) REFERENCES auth.roles(id) ON DELETE CASCADE;


--
-- TOC entry 3456 (class 2606 OID 24778)
-- Name: user_role user_role_user_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: mooi_user
--

ALTER TABLE ONLY auth.user_role
    ADD CONSTRAINT user_role_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- TOC entry 3454 (class 2606 OID 24761)
-- Name: users users_profile_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: mooi_user
--

ALTER TABLE ONLY auth.users
    ADD CONSTRAINT users_profile_id_fkey FOREIGN KEY (profile_id) REFERENCES auth.profiles(id) ON DELETE CASCADE;


--
-- TOC entry 3461 (class 2606 OID 81973)
-- Name: business_branches business_branches_business_id_fkey; Type: FK CONSTRAINT; Schema: business; Owner: mooi_user
--

ALTER TABLE ONLY business.business_branches
    ADD CONSTRAINT business_branches_business_id_fkey FOREIGN KEY (business_id) REFERENCES business.businesses(id) ON DELETE CASCADE;


--
-- TOC entry 3462 (class 2606 OID 82008)
-- Name: business_images business_images_business_id_fkey; Type: FK CONSTRAINT; Schema: business; Owner: mooi_user
--

ALTER TABLE ONLY business.business_images
    ADD CONSTRAINT business_images_business_id_fkey FOREIGN KEY (business_id) REFERENCES business.businesses(id) ON DELETE CASCADE;


--
-- TOC entry 3466 (class 2606 OID 114700)
-- Name: business_preferencia business_preferencia_fk_01; Type: FK CONSTRAINT; Schema: business; Owner: mooi_user
--

ALTER TABLE ONLY business.business_preferencia
    ADD CONSTRAINT business_preferencia_fk_01 FOREIGN KEY (business_id) REFERENCES business.businesses(id) ON DELETE SET NULL;


--
-- TOC entry 3467 (class 2606 OID 114705)
-- Name: business_preferencia business_preferencia_fk_02; Type: FK CONSTRAINT; Schema: business; Owner: mooi_user
--

ALTER TABLE ONLY business.business_preferencia
    ADD CONSTRAINT business_preferencia_fk_02 FOREIGN KEY (preferencia_id) REFERENCES catalog.preferencia(id) ON DELETE SET NULL;


--
-- TOC entry 3460 (class 2606 OID 81957)
-- Name: businesses businesses_owner_id_fkey; Type: FK CONSTRAINT; Schema: business; Owner: mooi_user
--

ALTER TABLE ONLY business.businesses
    ADD CONSTRAINT businesses_owner_id_fkey FOREIGN KEY (owner_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- TOC entry 3451 (class 2606 OID 24626)
-- Name: maestro_det maestro_det_fk01; Type: FK CONSTRAINT; Schema: catalog; Owner: mooi_user
--

ALTER TABLE ONLY catalog.maestro_det
    ADD CONSTRAINT maestro_det_fk01 FOREIGN KEY (maestro_id) REFERENCES catalog.maestro(id);


--
-- TOC entry 3452 (class 2606 OID 24647)
-- Name: preferencia preferencia_fk01; Type: FK CONSTRAINT; Schema: catalog; Owner: mooi_user
--

ALTER TABLE ONLY catalog.preferencia
    ADD CONSTRAINT preferencia_fk01 FOREIGN KEY (maestro_id) REFERENCES catalog.maestro(id);


--
-- TOC entry 3453 (class 2606 OID 24680)
-- Name: regions regions_country_id_fkey; Type: FK CONSTRAINT; Schema: location; Owner: mooi_user
--

ALTER TABLE ONLY location.regions
    ADD CONSTRAINT regions_country_id_fkey FOREIGN KEY (country_id) REFERENCES location.countries(id) ON DELETE CASCADE;


--
-- TOC entry 3458 (class 2606 OID 41004)
-- Name: notifications notifications_user_id_fkey; Type: FK CONSTRAINT; Schema: shared; Owner: mooi_user
--

ALTER TABLE ONLY shared.notifications
    ADD CONSTRAINT notifications_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE SET NULL;


--
-- TOC entry 3457 (class 2606 OID 24800)
-- Name: menus menus_parent_id_fkey; Type: FK CONSTRAINT; Schema: ui; Owner: mooi_user
--

ALTER TABLE ONLY ui.menus
    ADD CONSTRAINT menus_parent_id_fkey FOREIGN KEY (parent_id) REFERENCES ui.menus(id) ON DELETE SET NULL;


-- Completed on 2025-09-01 10:54:03 -05

--
-- PostgreSQL database dump complete
--

-- Completed on 2025-09-01 10:54:03 -05

--
-- PostgreSQL database cluster dump complete
--

