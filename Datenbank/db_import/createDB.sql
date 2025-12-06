--
-- PostgreSQL database dump
--

\restrict W5uDkSaDOAxVYNlrHarFHzFpfRSgir310veyoeBFgc1lCTGtncIzS3CI7j6InDc

-- Dumped from database version 18.1
-- Dumped by pg_dump version 18.1

-- Started on 2025-12-06 18:36:46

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
-- TOC entry 889 (class 1247 OID 25735)
-- Name: moderation_action; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.moderation_action AS ENUM (
    'WARNING',
    'SUSPENSION'
);


ALTER TYPE public.moderation_action OWNER TO postgres;

--
-- TOC entry 919 (class 1247 OID 26102)
-- Name: order_status; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.order_status AS ENUM (
    'ACCEPTED',
    'REJECTED',
    'PREPARING',
    'READY',
    'DISPATCHED',
    'PENDING',
    'CART'
);


ALTER TYPE public.order_status OWNER TO postgres;

--
-- TOC entry 892 (class 1247 OID 25818)
-- Name: restaurant_status; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.restaurant_status AS ENUM (
    'PENDING',
    'APPROVED',
    'REJECTED',
    'SUSPENDED'
);


ALTER TYPE public.restaurant_status OWNER TO postgres;

--
-- TOC entry 883 (class 1247 OID 25679)
-- Name: user_role; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.user_role AS ENUM (
    'SITE_MANAGER',
    'RESTAURANT_OWNER',
    'CUSTOMER'
);


ALTER TYPE public.user_role OWNER TO postgres;

--
-- TOC entry 886 (class 1247 OID 25686)
-- Name: user_status; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.user_status AS ENUM (
    'PENDING',
    'ACTIVE',
    'DELETED'
);


ALTER TYPE public.user_status OWNER TO postgres;

--
-- TOC entry 916 (class 1247 OID 25883)
-- Name: weekday; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.weekday AS ENUM (
    'MONDAY',
    'TUESDAY',
    'WEDNESDAY',
    'THURSDAY',
    'FRIDAY',
    'SATURDAY',
    'SUNDAY'
);


ALTER TYPE public.weekday OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 228 (class 1259 OID 25769)
-- Name: LOCATION_area_labels; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."LOCATION_area_labels" (
    id integer CONSTRAINT area_labels_id_not_null NOT NULL,
    label character varying(10) CONSTRAINT area_labels_label_not_null NOT NULL,
    "row" integer CONSTRAINT area_labels_row_not_null NOT NULL,
    col integer CONSTRAINT area_labels_col_not_null NOT NULL,
    CONSTRAINT area_labels_col_check CHECK (((col >= 0) AND (col <= 63))),
    CONSTRAINT area_labels_row_check CHECK ((("row" >= 0) AND ("row" <= 63)))
);


ALTER TABLE public."LOCATION_area_labels" OWNER TO postgres;

--
-- TOC entry 230 (class 1259 OID 25786)
-- Name: LOCATION_delivery_zones; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."LOCATION_delivery_zones" (
    id integer CONSTRAINT delivery_zones_id_not_null NOT NULL,
    name character varying(100) CONSTRAINT delivery_zones_name_not_null NOT NULL
);


ALTER TABLE public."LOCATION_delivery_zones" OWNER TO postgres;

--
-- TOC entry 231 (class 1259 OID 25798)
-- Name: LOCATION_labels_in_zone; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."LOCATION_labels_in_zone" (
    delivery_zone integer CONSTRAINT labels_in_zone_delivery_zone_not_null NOT NULL,
    area_label integer CONSTRAINT labels_in_zone_area_label_not_null NOT NULL
);


ALTER TABLE public."LOCATION_labels_in_zone" OWNER TO postgres;

--
-- TOC entry 243 (class 1259 OID 26116)
-- Name: ORDERS; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."ORDERS" (
    id integer CONSTRAINT orders_id_not_null NOT NULL,
    customer integer CONSTRAINT orders_customer_not_null NOT NULL,
    restaurant integer CONSTRAINT orders_restaurant_not_null NOT NULL,
    status public.order_status DEFAULT 'CART'::public.order_status CONSTRAINT orders_status_not_null NOT NULL,
    placed_at timestamp with time zone DEFAULT now() CONSTRAINT orders_placed_at_not_null NOT NULL,
    subtotal numeric(10,2) DEFAULT 0 CONSTRAINT orders_subtotal_not_null NOT NULL,
    service_fee numeric(10,2) DEFAULT 0 CONSTRAINT orders_service_fee_not_null NOT NULL,
    voucher integer,
    voucher_discount_amount numeric(10,2) DEFAULT 0 CONSTRAINT orders_voucher_discount_amount_not_null NOT NULL,
    total numeric(10,2) DEFAULT 0 CONSTRAINT orders_total_not_null NOT NULL,
    delivery_address integer CONSTRAINT orders_delivery_address_not_null NOT NULL,
    CONSTRAINT orders_non_negative_check CHECK (((subtotal >= (0)::numeric) AND (service_fee >= (0)::numeric) AND (voucher_discount_amount >= (0)::numeric) AND (total >= (0)::numeric))),
    CONSTRAINT orders_total_consistency_check CHECK ((total = ((subtotal + service_fee) - voucher_discount_amount)))
);


ALTER TABLE public."ORDERS" OWNER TO postgres;

--
-- TOC entry 245 (class 1259 OID 26153)
-- Name: ORDER_order_items; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."ORDER_order_items" (
    id integer CONSTRAINT order_items_id_not_null NOT NULL,
    order_id integer CONSTRAINT order_items_order_id_not_null NOT NULL,
    dish integer CONSTRAINT order_items_dish_not_null NOT NULL,
    name character varying(255) CONSTRAINT order_items_name_not_null NOT NULL,
    unit_price numeric(8,2) CONSTRAINT order_items_unit_price_not_null NOT NULL,
    quantity integer CONSTRAINT order_items_quantity_not_null NOT NULL,
    CONSTRAINT order_items_quantity_check CHECK ((quantity > 0)),
    CONSTRAINT order_items_unit_price_check CHECK ((unit_price >= (0)::numeric))
);


ALTER TABLE public."ORDER_order_items" OWNER TO postgres;

--
-- TOC entry 220 (class 1259 OID 25665)
-- Name: ORDER_vouchers; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."ORDER_vouchers" (
    id integer CONSTRAINT vouchers_id_not_null NOT NULL,
    code character varying(20) CONSTRAINT vouchers_code_not_null NOT NULL,
    percentage numeric(4,2) CONSTRAINT vouchers_percentage_not_null NOT NULL,
    valid_until timestamp with time zone CONSTRAINT vouchers_valid_until_not_null NOT NULL,
    CONSTRAINT vouchers_percentage_check CHECK ((percentage > (0)::numeric)),
    CONSTRAINT vouchers_percentage_range_check CHECK (((percentage > (0)::numeric) AND (percentage <= (100)::numeric)))
);


ALTER TABLE public."ORDER_vouchers" OWNER TO postgres;

--
-- TOC entry 235 (class 1259 OID 25856)
-- Name: RESTAURANTS; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."RESTAURANTS" (
    id integer CONSTRAINT restaurants_id_not_null NOT NULL,
    owner_id integer CONSTRAINT restaurants_owner_id_not_null NOT NULL,
    name character varying(255) CONSTRAINT restaurants_name_not_null NOT NULL,
    description text,
    phone character varying(30),
    status public.restaurant_status DEFAULT 'PENDING'::public.restaurant_status CONSTRAINT restaurants_status_not_null NOT NULL,
    delivery_zone integer CONSTRAINT restaurants_delivery_zone_not_null NOT NULL,
    service_fee_percentage numeric(5,2) DEFAULT 0 CONSTRAINT restaurants_service_fee_percentage_not_null NOT NULL
);


ALTER TABLE public."RESTAURANTS" OWNER TO postgres;

--
-- TOC entry 247 (class 1259 OID 26233)
-- Name: RESTAURANT_cuisines; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."RESTAURANT_cuisines" (
    id integer CONSTRAINT cuisines_id_not_null NOT NULL,
    name character varying(100) CONSTRAINT cuisines_name_not_null NOT NULL
);


ALTER TABLE public."RESTAURANT_cuisines" OWNER TO postgres;

--
-- TOC entry 248 (class 1259 OID 26243)
-- Name: RESTAURANT_cuisines_relations; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."RESTAURANT_cuisines_relations" (
    restaurant integer CONSTRAINT restaurant_cuisines_restaurant_not_null NOT NULL,
    cuisine integer CONSTRAINT restaurant_cuisines_cuisine_not_null NOT NULL
);


ALTER TABLE public."RESTAURANT_cuisines_relations" OWNER TO postgres;

--
-- TOC entry 241 (class 1259 OID 25938)
-- Name: RESTAURANT_dishes; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."RESTAURANT_dishes" (
    id integer CONSTRAINT dishes_id_not_null NOT NULL,
    restaurant integer CONSTRAINT dishes_restaurant_not_null NOT NULL,
    category integer,
    name character varying(255) CONSTRAINT dishes_name_not_null NOT NULL,
    description text,
    price numeric(8,2) CONSTRAINT dishes_price_not_null NOT NULL,
    image_src text,
    sort_index integer DEFAULT 0 CONSTRAINT dishes_sort_index_not_null NOT NULL,
    CONSTRAINT dishes_price_check CHECK ((price >= (0)::numeric))
);


ALTER TABLE public."RESTAURANT_dishes" OWNER TO postgres;

--
-- TOC entry 239 (class 1259 OID 25920)
-- Name: RESTAURANT_menu_categories; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."RESTAURANT_menu_categories" (
    id integer CONSTRAINT menu_categories_id_not_null NOT NULL,
    restaurant integer CONSTRAINT menu_categories_restaurant_not_null NOT NULL,
    name character varying(100) CONSTRAINT menu_categories_name_not_null NOT NULL
);


ALTER TABLE public."RESTAURANT_menu_categories" OWNER TO postgres;

--
-- TOC entry 237 (class 1259 OID 25898)
-- Name: RESTAURANT_opening_hours; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."RESTAURANT_opening_hours" (
    id integer CONSTRAINT opening_hours_id_not_null NOT NULL,
    restaurant_id integer CONSTRAINT opening_hours_restaurant_id_not_null NOT NULL,
    weekday public.weekday CONSTRAINT opening_hours_weekday_not_null NOT NULL,
    opens_at time without time zone CONSTRAINT opening_hours_opens_at_not_null NOT NULL,
    closes_at time without time zone CONSTRAINT opening_hours_closes_at_not_null NOT NULL
);


ALTER TABLE public."RESTAURANT_opening_hours" OWNER TO postgres;

--
-- TOC entry 222 (class 1259 OID 25694)
-- Name: USERS; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."USERS" (
    id integer CONSTRAINT users_id_not_null NOT NULL,
    email character varying(255) CONSTRAINT users_email_not_null NOT NULL,
    password_hash text CONSTRAINT users_password_hash_not_null NOT NULL,
    role public.user_role CONSTRAINT users_role_not_null NOT NULL,
    status public.user_status DEFAULT 'PENDING'::public.user_status CONSTRAINT users_status_not_null NOT NULL,
    is_suspended boolean DEFAULT false CONSTRAINT users_is_suspended_not_null NOT NULL,
    suspended_until timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() CONSTRAINT users_created_at_not_null NOT NULL,
    last_login_at timestamp with time zone,
    CONSTRAINT users_check CHECK ((((is_suspended = false) AND (suspended_until IS NULL)) OR (is_suspended = true)))
);


ALTER TABLE public."USERS" OWNER TO postgres;

--
-- TOC entry 233 (class 1259 OID 25828)
-- Name: USER_addresses; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."USER_addresses" (
    id integer CONSTRAINT addresses_id_not_null NOT NULL,
    "user" integer CONSTRAINT addresses_user_id_not_null NOT NULL,
    area_label integer CONSTRAINT addresses_area_label_id_not_null NOT NULL,
    line1 character varying(255) CONSTRAINT addresses_line1_not_null NOT NULL,
    line2 character varying(255),
    city character varying(50) CONSTRAINT addresses_city_not_null NOT NULL,
    postal_code character varying(10) CONSTRAINT addresses_postal_code_not_null NOT NULL,
    country character varying(2) CONSTRAINT addresses_country_not_null NOT NULL
);


ALTER TABLE public."USER_addresses" OWNER TO postgres;

--
-- TOC entry 226 (class 1259 OID 25740)
-- Name: USER_moderation_events; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."USER_moderation_events" (
    id integer CONSTRAINT moderation_events_id_not_null NOT NULL,
    "user" integer CONSTRAINT moderation_events_user_id_not_null NOT NULL,
    moderator integer CONSTRAINT moderation_events_moderator_id_not_null NOT NULL,
    action_type public.moderation_action CONSTRAINT moderation_events_action_type_not_null NOT NULL,
    reason text CONSTRAINT moderation_events_reason_not_null NOT NULL,
    created_at timestamp with time zone DEFAULT now() CONSTRAINT moderation_events_created_at_not_null NOT NULL,
    starts_at timestamp with time zone DEFAULT now() CONSTRAINT moderation_events_starts_at_not_null NOT NULL,
    ends_at timestamp with time zone,
    CONSTRAINT moderation_events_check CHECK (((ends_at IS NULL) OR (ends_at > starts_at)))
);


ALTER TABLE public."USER_moderation_events" OWNER TO postgres;

--
-- TOC entry 224 (class 1259 OID 25715)
-- Name: USER_password_resets; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."USER_password_resets" (
    id integer CONSTRAINT user_password_resets_id_not_null NOT NULL,
    "user" integer CONSTRAINT user_password_resets_user_id_not_null NOT NULL,
    token_hash text CONSTRAINT user_password_resets_token_hash_not_null NOT NULL,
    expires_at timestamp with time zone CONSTRAINT user_password_resets_expires_at_not_null NOT NULL
);


ALTER TABLE public."USER_password_resets" OWNER TO postgres;

--
-- TOC entry 250 (class 1259 OID 26324)
-- Name: USER_reviews; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."USER_reviews" (
    id integer NOT NULL,
    dish integer,
    customer integer NOT NULL,
    stars integer NOT NULL,
    review text,
    restaurant integer,
    CONSTRAINT "USER_reviews_check" CHECK ((((dish IS NOT NULL) AND (restaurant IS NULL)) OR ((dish IS NULL) AND (restaurant IS NOT NULL)))),
    CONSTRAINT "USER_reviews_stars_check" CHECK (((stars >= 1) AND (stars <= 5)))
);


ALTER TABLE public."USER_reviews" OWNER TO postgres;

--
-- TOC entry 249 (class 1259 OID 26323)
-- Name: USER_reviews_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public."USER_reviews_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public."USER_reviews_id_seq" OWNER TO postgres;

--
-- TOC entry 5277 (class 0 OID 0)
-- Dependencies: 249
-- Name: USER_reviews_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public."USER_reviews_id_seq" OWNED BY public."USER_reviews".id;


--
-- TOC entry 232 (class 1259 OID 25827)
-- Name: addresses_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.addresses_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.addresses_id_seq OWNER TO postgres;

--
-- TOC entry 5278 (class 0 OID 0)
-- Dependencies: 232
-- Name: addresses_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.addresses_id_seq OWNED BY public."USER_addresses".id;


--
-- TOC entry 227 (class 1259 OID 25768)
-- Name: area_labels_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.area_labels_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.area_labels_id_seq OWNER TO postgres;

--
-- TOC entry 5279 (class 0 OID 0)
-- Dependencies: 227
-- Name: area_labels_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.area_labels_id_seq OWNED BY public."LOCATION_area_labels".id;


--
-- TOC entry 246 (class 1259 OID 26232)
-- Name: cuisines_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.cuisines_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.cuisines_id_seq OWNER TO postgres;

--
-- TOC entry 5280 (class 0 OID 0)
-- Dependencies: 246
-- Name: cuisines_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.cuisines_id_seq OWNED BY public."RESTAURANT_cuisines".id;


--
-- TOC entry 229 (class 1259 OID 25785)
-- Name: delivery_zones_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.delivery_zones_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.delivery_zones_id_seq OWNER TO postgres;

--
-- TOC entry 5281 (class 0 OID 0)
-- Dependencies: 229
-- Name: delivery_zones_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.delivery_zones_id_seq OWNED BY public."LOCATION_delivery_zones".id;


--
-- TOC entry 240 (class 1259 OID 25937)
-- Name: dishes_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.dishes_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.dishes_id_seq OWNER TO postgres;

--
-- TOC entry 5282 (class 0 OID 0)
-- Dependencies: 240
-- Name: dishes_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.dishes_id_seq OWNED BY public."RESTAURANT_dishes".id;


--
-- TOC entry 238 (class 1259 OID 25919)
-- Name: menu_categories_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.menu_categories_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.menu_categories_id_seq OWNER TO postgres;

--
-- TOC entry 5283 (class 0 OID 0)
-- Dependencies: 238
-- Name: menu_categories_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.menu_categories_id_seq OWNED BY public."RESTAURANT_menu_categories".id;


--
-- TOC entry 225 (class 1259 OID 25739)
-- Name: moderation_events_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.moderation_events_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.moderation_events_id_seq OWNER TO postgres;

--
-- TOC entry 5284 (class 0 OID 0)
-- Dependencies: 225
-- Name: moderation_events_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.moderation_events_id_seq OWNED BY public."USER_moderation_events".id;


--
-- TOC entry 236 (class 1259 OID 25897)
-- Name: opening_hours_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.opening_hours_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.opening_hours_id_seq OWNER TO postgres;

--
-- TOC entry 5285 (class 0 OID 0)
-- Dependencies: 236
-- Name: opening_hours_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.opening_hours_id_seq OWNED BY public."RESTAURANT_opening_hours".id;


--
-- TOC entry 244 (class 1259 OID 26152)
-- Name: order_items_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.order_items_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.order_items_id_seq OWNER TO postgres;

--
-- TOC entry 5286 (class 0 OID 0)
-- Dependencies: 244
-- Name: order_items_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.order_items_id_seq OWNED BY public."ORDER_order_items".id;


--
-- TOC entry 242 (class 1259 OID 26115)
-- Name: orders_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.orders_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.orders_id_seq OWNER TO postgres;

--
-- TOC entry 5287 (class 0 OID 0)
-- Dependencies: 242
-- Name: orders_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.orders_id_seq OWNED BY public."ORDERS".id;


--
-- TOC entry 234 (class 1259 OID 25855)
-- Name: restaurants_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.restaurants_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.restaurants_id_seq OWNER TO postgres;

--
-- TOC entry 5288 (class 0 OID 0)
-- Dependencies: 234
-- Name: restaurants_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.restaurants_id_seq OWNED BY public."RESTAURANTS".id;


--
-- TOC entry 223 (class 1259 OID 25714)
-- Name: user_password_resets_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.user_password_resets_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.user_password_resets_id_seq OWNER TO postgres;

--
-- TOC entry 5289 (class 0 OID 0)
-- Dependencies: 223
-- Name: user_password_resets_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.user_password_resets_id_seq OWNED BY public."USER_password_resets".id;


--
-- TOC entry 221 (class 1259 OID 25693)
-- Name: users_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.users_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.users_id_seq OWNER TO postgres;

--
-- TOC entry 5290 (class 0 OID 0)
-- Dependencies: 221
-- Name: users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.users_id_seq OWNED BY public."USERS".id;


--
-- TOC entry 219 (class 1259 OID 25664)
-- Name: vouchers_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.vouchers_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.vouchers_id_seq OWNER TO postgres;

--
-- TOC entry 5291 (class 0 OID 0)
-- Dependencies: 219
-- Name: vouchers_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.vouchers_id_seq OWNED BY public."ORDER_vouchers".id;


--
-- TOC entry 4961 (class 2604 OID 25772)
-- Name: LOCATION_area_labels id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."LOCATION_area_labels" ALTER COLUMN id SET DEFAULT nextval('public.area_labels_id_seq'::regclass);


--
-- TOC entry 4962 (class 2604 OID 25789)
-- Name: LOCATION_delivery_zones id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."LOCATION_delivery_zones" ALTER COLUMN id SET DEFAULT nextval('public.delivery_zones_id_seq'::regclass);


--
-- TOC entry 4971 (class 2604 OID 26119)
-- Name: ORDERS id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."ORDERS" ALTER COLUMN id SET DEFAULT nextval('public.orders_id_seq'::regclass);


--
-- TOC entry 4978 (class 2604 OID 26156)
-- Name: ORDER_order_items id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."ORDER_order_items" ALTER COLUMN id SET DEFAULT nextval('public.order_items_id_seq'::regclass);


--
-- TOC entry 4952 (class 2604 OID 25668)
-- Name: ORDER_vouchers id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."ORDER_vouchers" ALTER COLUMN id SET DEFAULT nextval('public.vouchers_id_seq'::regclass);


--
-- TOC entry 4964 (class 2604 OID 25859)
-- Name: RESTAURANTS id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."RESTAURANTS" ALTER COLUMN id SET DEFAULT nextval('public.restaurants_id_seq'::regclass);


--
-- TOC entry 4979 (class 2604 OID 26236)
-- Name: RESTAURANT_cuisines id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."RESTAURANT_cuisines" ALTER COLUMN id SET DEFAULT nextval('public.cuisines_id_seq'::regclass);


--
-- TOC entry 4969 (class 2604 OID 25941)
-- Name: RESTAURANT_dishes id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."RESTAURANT_dishes" ALTER COLUMN id SET DEFAULT nextval('public.dishes_id_seq'::regclass);


--
-- TOC entry 4968 (class 2604 OID 25923)
-- Name: RESTAURANT_menu_categories id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."RESTAURANT_menu_categories" ALTER COLUMN id SET DEFAULT nextval('public.menu_categories_id_seq'::regclass);


--
-- TOC entry 4967 (class 2604 OID 25901)
-- Name: RESTAURANT_opening_hours id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."RESTAURANT_opening_hours" ALTER COLUMN id SET DEFAULT nextval('public.opening_hours_id_seq'::regclass);


--
-- TOC entry 4953 (class 2604 OID 25697)
-- Name: USERS id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."USERS" ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);


--
-- TOC entry 4963 (class 2604 OID 25831)
-- Name: USER_addresses id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."USER_addresses" ALTER COLUMN id SET DEFAULT nextval('public.addresses_id_seq'::regclass);


--
-- TOC entry 4958 (class 2604 OID 25743)
-- Name: USER_moderation_events id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."USER_moderation_events" ALTER COLUMN id SET DEFAULT nextval('public.moderation_events_id_seq'::regclass);


--
-- TOC entry 4957 (class 2604 OID 25718)
-- Name: USER_password_resets id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."USER_password_resets" ALTER COLUMN id SET DEFAULT nextval('public.user_password_resets_id_seq'::regclass);


--
-- TOC entry 4980 (class 2604 OID 26327)
-- Name: USER_reviews id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."USER_reviews" ALTER COLUMN id SET DEFAULT nextval('public."USER_reviews_id_seq"'::regclass);


--
-- TOC entry 5249 (class 0 OID 25769)
-- Dependencies: 228
-- Data for Name: LOCATION_area_labels; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."LOCATION_area_labels" (id, label, "row", col) FROM stdin;
\.


--
-- TOC entry 5251 (class 0 OID 25786)
-- Dependencies: 230
-- Data for Name: LOCATION_delivery_zones; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."LOCATION_delivery_zones" (id, name) FROM stdin;
\.


--
-- TOC entry 5252 (class 0 OID 25798)
-- Dependencies: 231
-- Data for Name: LOCATION_labels_in_zone; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."LOCATION_labels_in_zone" (delivery_zone, area_label) FROM stdin;
\.


--
-- TOC entry 5264 (class 0 OID 26116)
-- Dependencies: 243
-- Data for Name: ORDERS; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."ORDERS" (id, customer, restaurant, status, placed_at, subtotal, service_fee, voucher, voucher_discount_amount, total, delivery_address) FROM stdin;
\.


--
-- TOC entry 5266 (class 0 OID 26153)
-- Dependencies: 245
-- Data for Name: ORDER_order_items; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."ORDER_order_items" (id, order_id, dish, name, unit_price, quantity) FROM stdin;
\.


--
-- TOC entry 5241 (class 0 OID 25665)
-- Dependencies: 220
-- Data for Name: ORDER_vouchers; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."ORDER_vouchers" (id, code, percentage, valid_until) FROM stdin;
\.


--
-- TOC entry 5256 (class 0 OID 25856)
-- Dependencies: 235
-- Data for Name: RESTAURANTS; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."RESTAURANTS" (id, owner_id, name, description, phone, status, delivery_zone, service_fee_percentage) FROM stdin;
\.


--
-- TOC entry 5268 (class 0 OID 26233)
-- Dependencies: 247
-- Data for Name: RESTAURANT_cuisines; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."RESTAURANT_cuisines" (id, name) FROM stdin;
\.


--
-- TOC entry 5269 (class 0 OID 26243)
-- Dependencies: 248
-- Data for Name: RESTAURANT_cuisines_relations; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."RESTAURANT_cuisines_relations" (restaurant, cuisine) FROM stdin;
\.


--
-- TOC entry 5262 (class 0 OID 25938)
-- Dependencies: 241
-- Data for Name: RESTAURANT_dishes; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."RESTAURANT_dishes" (id, restaurant, category, name, description, price, image_src, sort_index) FROM stdin;
\.


--
-- TOC entry 5260 (class 0 OID 25920)
-- Dependencies: 239
-- Data for Name: RESTAURANT_menu_categories; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."RESTAURANT_menu_categories" (id, restaurant, name) FROM stdin;
\.


--
-- TOC entry 5258 (class 0 OID 25898)
-- Dependencies: 237
-- Data for Name: RESTAURANT_opening_hours; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."RESTAURANT_opening_hours" (id, restaurant_id, weekday, opens_at, closes_at) FROM stdin;
\.


--
-- TOC entry 5243 (class 0 OID 25694)
-- Dependencies: 222
-- Data for Name: USERS; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."USERS" (id, email, password_hash, role, status, is_suspended, suspended_until, created_at, last_login_at) FROM stdin;
\.


--
-- TOC entry 5254 (class 0 OID 25828)
-- Dependencies: 233
-- Data for Name: USER_addresses; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."USER_addresses" (id, "user", area_label, line1, line2, city, postal_code, country) FROM stdin;
\.


--
-- TOC entry 5247 (class 0 OID 25740)
-- Dependencies: 226
-- Data for Name: USER_moderation_events; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."USER_moderation_events" (id, "user", moderator, action_type, reason, created_at, starts_at, ends_at) FROM stdin;
\.


--
-- TOC entry 5245 (class 0 OID 25715)
-- Dependencies: 224
-- Data for Name: USER_password_resets; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."USER_password_resets" (id, "user", token_hash, expires_at) FROM stdin;
\.


--
-- TOC entry 5271 (class 0 OID 26324)
-- Dependencies: 250
-- Data for Name: USER_reviews; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."USER_reviews" (id, dish, customer, stars, review, restaurant) FROM stdin;
\.


--
-- TOC entry 5292 (class 0 OID 0)
-- Dependencies: 249
-- Name: USER_reviews_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public."USER_reviews_id_seq"', 1, false);


--
-- TOC entry 5293 (class 0 OID 0)
-- Dependencies: 232
-- Name: addresses_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.addresses_id_seq', 1, false);


--
-- TOC entry 5294 (class 0 OID 0)
-- Dependencies: 227
-- Name: area_labels_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.area_labels_id_seq', 1, false);


--
-- TOC entry 5295 (class 0 OID 0)
-- Dependencies: 246
-- Name: cuisines_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.cuisines_id_seq', 1, false);


--
-- TOC entry 5296 (class 0 OID 0)
-- Dependencies: 229
-- Name: delivery_zones_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.delivery_zones_id_seq', 1, false);


--
-- TOC entry 5297 (class 0 OID 0)
-- Dependencies: 240
-- Name: dishes_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.dishes_id_seq', 1, false);


--
-- TOC entry 5298 (class 0 OID 0)
-- Dependencies: 238
-- Name: menu_categories_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.menu_categories_id_seq', 1, false);


--
-- TOC entry 5299 (class 0 OID 0)
-- Dependencies: 225
-- Name: moderation_events_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.moderation_events_id_seq', 1, false);


--
-- TOC entry 5300 (class 0 OID 0)
-- Dependencies: 236
-- Name: opening_hours_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.opening_hours_id_seq', 1, false);


--
-- TOC entry 5301 (class 0 OID 0)
-- Dependencies: 244
-- Name: order_items_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.order_items_id_seq', 1, false);


--
-- TOC entry 5302 (class 0 OID 0)
-- Dependencies: 242
-- Name: orders_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.orders_id_seq', 1, false);


--
-- TOC entry 5303 (class 0 OID 0)
-- Dependencies: 234
-- Name: restaurants_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.restaurants_id_seq', 1, false);


--
-- TOC entry 5304 (class 0 OID 0)
-- Dependencies: 223
-- Name: user_password_resets_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.user_password_resets_id_seq', 1, false);


--
-- TOC entry 5305 (class 0 OID 0)
-- Dependencies: 221
-- Name: users_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.users_id_seq', 1, false);


--
-- TOC entry 5306 (class 0 OID 0)
-- Dependencies: 219
-- Name: vouchers_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.vouchers_id_seq', 1, false);


--
-- TOC entry 5065 (class 2606 OID 26336)
-- Name: USER_reviews USER_reviews_customer_dish_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."USER_reviews"
    ADD CONSTRAINT "USER_reviews_customer_dish_key" UNIQUE (customer, dish);


--
-- TOC entry 5067 (class 2606 OID 26338)
-- Name: USER_reviews USER_reviews_customer_restaurant_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."USER_reviews"
    ADD CONSTRAINT "USER_reviews_customer_restaurant_key" UNIQUE (customer, restaurant);


--
-- TOC entry 5026 (class 2606 OID 25842)
-- Name: USER_addresses addresses_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."USER_addresses"
    ADD CONSTRAINT addresses_pkey PRIMARY KEY (id);


--
-- TOC entry 5010 (class 2606 OID 25782)
-- Name: LOCATION_area_labels area_labels_label_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."LOCATION_area_labels"
    ADD CONSTRAINT area_labels_label_key UNIQUE (label);


--
-- TOC entry 5012 (class 2606 OID 25780)
-- Name: LOCATION_area_labels area_labels_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."LOCATION_area_labels"
    ADD CONSTRAINT area_labels_pkey PRIMARY KEY (id);


--
-- TOC entry 5014 (class 2606 OID 25784)
-- Name: LOCATION_area_labels area_labels_row_col_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."LOCATION_area_labels"
    ADD CONSTRAINT area_labels_row_col_key UNIQUE ("row", col);


--
-- TOC entry 5057 (class 2606 OID 26242)
-- Name: RESTAURANT_cuisines cuisines_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."RESTAURANT_cuisines"
    ADD CONSTRAINT cuisines_name_key UNIQUE (name);


--
-- TOC entry 5059 (class 2606 OID 26240)
-- Name: RESTAURANT_cuisines cuisines_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."RESTAURANT_cuisines"
    ADD CONSTRAINT cuisines_pkey PRIMARY KEY (id);


--
-- TOC entry 5016 (class 2606 OID 25797)
-- Name: LOCATION_delivery_zones delivery_zones_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."LOCATION_delivery_zones"
    ADD CONSTRAINT delivery_zones_name_key UNIQUE (name);


--
-- TOC entry 5018 (class 2606 OID 25795)
-- Name: LOCATION_delivery_zones delivery_zones_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."LOCATION_delivery_zones"
    ADD CONSTRAINT delivery_zones_pkey PRIMARY KEY (id);


--
-- TOC entry 5045 (class 2606 OID 25952)
-- Name: RESTAURANT_dishes dishes_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."RESTAURANT_dishes"
    ADD CONSTRAINT dishes_pkey PRIMARY KEY (id);


--
-- TOC entry 5047 (class 2606 OID 25954)
-- Name: RESTAURANT_dishes dishes_restaurant_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."RESTAURANT_dishes"
    ADD CONSTRAINT dishes_restaurant_name_key UNIQUE (restaurant, name);


--
-- TOC entry 5021 (class 2606 OID 25804)
-- Name: LOCATION_labels_in_zone labels_in_zone_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."LOCATION_labels_in_zone"
    ADD CONSTRAINT labels_in_zone_pkey PRIMARY KEY (delivery_zone, area_label);


--
-- TOC entry 5039 (class 2606 OID 25928)
-- Name: RESTAURANT_menu_categories menu_categories_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."RESTAURANT_menu_categories"
    ADD CONSTRAINT menu_categories_pkey PRIMARY KEY (id);


--
-- TOC entry 5041 (class 2606 OID 25930)
-- Name: RESTAURANT_menu_categories menu_categories_restaurant_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."RESTAURANT_menu_categories"
    ADD CONSTRAINT menu_categories_restaurant_name_key UNIQUE (restaurant, name);


--
-- TOC entry 5008 (class 2606 OID 25757)
-- Name: USER_moderation_events moderation_events_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."USER_moderation_events"
    ADD CONSTRAINT moderation_events_pkey PRIMARY KEY (id);


--
-- TOC entry 5033 (class 2606 OID 25910)
-- Name: RESTAURANT_opening_hours opening_hours_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."RESTAURANT_opening_hours"
    ADD CONSTRAINT opening_hours_pkey PRIMARY KEY (id);


--
-- TOC entry 5055 (class 2606 OID 26165)
-- Name: ORDER_order_items order_items_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."ORDER_order_items"
    ADD CONSTRAINT order_items_pkey PRIMARY KEY (id);


--
-- TOC entry 5050 (class 2606 OID 26136)
-- Name: ORDERS orders_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."ORDERS"
    ADD CONSTRAINT orders_pkey PRIMARY KEY (id);


--
-- TOC entry 5063 (class 2606 OID 26249)
-- Name: RESTAURANT_cuisines_relations restaurant_cuisines_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."RESTAURANT_cuisines_relations"
    ADD CONSTRAINT restaurant_cuisines_pkey PRIMARY KEY (restaurant, cuisine);


--
-- TOC entry 5030 (class 2606 OID 25869)
-- Name: RESTAURANTS restaurants_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."RESTAURANTS"
    ADD CONSTRAINT restaurants_pkey PRIMARY KEY (id);


--
-- TOC entry 5036 (class 2606 OID 25912)
-- Name: RESTAURANT_opening_hours uniq_weekday; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."RESTAURANT_opening_hours"
    ADD CONSTRAINT uniq_weekday UNIQUE (restaurant_id, weekday);


--
-- TOC entry 5002 (class 2606 OID 25726)
-- Name: USER_password_resets user_password_resets_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."USER_password_resets"
    ADD CONSTRAINT user_password_resets_pkey PRIMARY KEY (id);


--
-- TOC entry 5004 (class 2606 OID 25728)
-- Name: USER_password_resets user_password_resets_token_hash_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."USER_password_resets"
    ADD CONSTRAINT user_password_resets_token_hash_key UNIQUE (token_hash);


--
-- TOC entry 5000 (class 2606 OID 25712)
-- Name: USERS users_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."USERS"
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- TOC entry 4995 (class 2606 OID 25677)
-- Name: ORDER_vouchers vouchers_code_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."ORDER_vouchers"
    ADD CONSTRAINT vouchers_code_key UNIQUE (code);


--
-- TOC entry 4997 (class 2606 OID 25675)
-- Name: ORDER_vouchers vouchers_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."ORDER_vouchers"
    ADD CONSTRAINT vouchers_pkey PRIMARY KEY (id);


--
-- TOC entry 5023 (class 1259 OID 25854)
-- Name: addresses_by_area_lable; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX addresses_by_area_lable ON public."USER_addresses" USING btree (area_label);


--
-- TOC entry 5024 (class 1259 OID 25853)
-- Name: addresses_by_user; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX addresses_by_user ON public."USER_addresses" USING btree ("user");


--
-- TOC entry 5037 (class 1259 OID 25936)
-- Name: categories_by_restaurant; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX categories_by_restaurant ON public."RESTAURANT_menu_categories" USING btree (restaurant);


--
-- TOC entry 5060 (class 1259 OID 26260)
-- Name: cuisine_by_restaurant; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX cuisine_by_restaurant ON public."RESTAURANT_cuisines_relations" USING btree (restaurant);


--
-- TOC entry 5042 (class 1259 OID 25966)
-- Name: dishes_by_category; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX dishes_by_category ON public."RESTAURANT_dishes" USING btree (category);


--
-- TOC entry 5043 (class 1259 OID 25965)
-- Name: dishes_by_restaurant; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX dishes_by_restaurant ON public."RESTAURANT_dishes" USING btree (restaurant);


--
-- TOC entry 4998 (class 1259 OID 25713)
-- Name: email_lower; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX email_lower ON public."USERS" USING btree (lower((email)::text));


--
-- TOC entry 5005 (class 1259 OID 26280)
-- Name: events_by_moderator; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX events_by_moderator ON public."USER_moderation_events" USING btree (moderator);


--
-- TOC entry 5006 (class 1259 OID 26279)
-- Name: events_by_user; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX events_by_user ON public."USER_moderation_events" USING btree ("user");


--
-- TOC entry 5019 (class 1259 OID 25816)
-- Name: label_to_zone; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX label_to_zone ON public."LOCATION_labels_in_zone" USING btree (area_label);


--
-- TOC entry 5052 (class 1259 OID 26278)
-- Name: order_items_dish_idx; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX order_items_dish_idx ON public."ORDER_order_items" USING btree (dish);


--
-- TOC entry 5053 (class 1259 OID 26277)
-- Name: order_items_order_id_idx; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX order_items_order_id_idx ON public."ORDER_order_items" USING btree (order_id);


--
-- TOC entry 5048 (class 1259 OID 26230)
-- Name: orders_customer; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX orders_customer ON public."ORDERS" USING btree (customer);


--
-- TOC entry 5051 (class 1259 OID 26231)
-- Name: orders_restaurant; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX orders_restaurant ON public."ORDERS" USING btree (restaurant);


--
-- TOC entry 5061 (class 1259 OID 26261)
-- Name: restaurant_by_cuisine; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX restaurant_by_cuisine ON public."RESTAURANT_cuisines_relations" USING btree (cuisine);


--
-- TOC entry 5034 (class 1259 OID 25918)
-- Name: restaurant_opening_hours; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX restaurant_opening_hours ON public."RESTAURANT_opening_hours" USING btree (restaurant_id);


--
-- TOC entry 5027 (class 1259 OID 26281)
-- Name: restaurants_delivery_zone; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX restaurants_delivery_zone ON public."RESTAURANTS" USING btree (delivery_zone);


--
-- TOC entry 5028 (class 1259 OID 25880)
-- Name: restaurants_owner; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX restaurants_owner ON public."RESTAURANTS" USING btree (owner_id);


--
-- TOC entry 5031 (class 1259 OID 25881)
-- Name: restaurants_status; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX restaurants_status ON public."RESTAURANTS" USING btree (status);


--
-- TOC entry 5068 (class 1259 OID 26349)
-- Name: reviews_by_dish; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX reviews_by_dish ON public."USER_reviews" USING btree (dish);


--
-- TOC entry 5069 (class 1259 OID 26350)
-- Name: reviews_by_restaurant; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX reviews_by_restaurant ON public."USER_reviews" USING btree (restaurant);


--
-- TOC entry 5022 (class 1259 OID 25815)
-- Name: zone_to_label; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX zone_to_label ON public."LOCATION_labels_in_zone" USING btree (delivery_zone);


--
-- TOC entry 5091 (class 2606 OID 26339)
-- Name: USER_reviews USER_reviews_dish_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."USER_reviews"
    ADD CONSTRAINT "USER_reviews_dish_fkey" FOREIGN KEY (dish) REFERENCES public."RESTAURANT_dishes"(id);


--
-- TOC entry 5092 (class 2606 OID 26344)
-- Name: USER_reviews USER_reviews_restaurant_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."USER_reviews"
    ADD CONSTRAINT "USER_reviews_restaurant_fkey" FOREIGN KEY (restaurant) REFERENCES public."RESTAURANTS"(id);


--
-- TOC entry 5075 (class 2606 OID 25848)
-- Name: USER_addresses addresses_area_label_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."USER_addresses"
    ADD CONSTRAINT addresses_area_label_fkey FOREIGN KEY (area_label) REFERENCES public."LOCATION_area_labels"(id);


--
-- TOC entry 5076 (class 2606 OID 25843)
-- Name: USER_addresses addresses_user_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."USER_addresses"
    ADD CONSTRAINT addresses_user_fkey FOREIGN KEY ("user") REFERENCES public."USERS"(id) ON DELETE CASCADE;


--
-- TOC entry 5073 (class 2606 OID 25810)
-- Name: LOCATION_labels_in_zone area_label_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."LOCATION_labels_in_zone"
    ADD CONSTRAINT area_label_fkey FOREIGN KEY (area_label) REFERENCES public."LOCATION_area_labels"(id) ON DELETE CASCADE;


--
-- TOC entry 5074 (class 2606 OID 25805)
-- Name: LOCATION_labels_in_zone delivery_zone_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."LOCATION_labels_in_zone"
    ADD CONSTRAINT delivery_zone_fkey FOREIGN KEY (delivery_zone) REFERENCES public."LOCATION_delivery_zones"(id) ON DELETE CASCADE;


--
-- TOC entry 5081 (class 2606 OID 25960)
-- Name: RESTAURANT_dishes dishes_category_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."RESTAURANT_dishes"
    ADD CONSTRAINT dishes_category_fkey FOREIGN KEY (category) REFERENCES public."RESTAURANT_menu_categories"(id) ON DELETE SET NULL;


--
-- TOC entry 5082 (class 2606 OID 25955)
-- Name: RESTAURANT_dishes dishes_restaurant_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."RESTAURANT_dishes"
    ADD CONSTRAINT dishes_restaurant_fkey FOREIGN KEY (restaurant) REFERENCES public."RESTAURANTS"(id) ON DELETE CASCADE;


--
-- TOC entry 5080 (class 2606 OID 25931)
-- Name: RESTAURANT_menu_categories menu_categories_restaurant_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."RESTAURANT_menu_categories"
    ADD CONSTRAINT menu_categories_restaurant_fkey FOREIGN KEY (restaurant) REFERENCES public."RESTAURANTS"(id) ON DELETE CASCADE;


--
-- TOC entry 5071 (class 2606 OID 25763)
-- Name: USER_moderation_events moderation_events_moderator_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."USER_moderation_events"
    ADD CONSTRAINT moderation_events_moderator_id_fkey FOREIGN KEY (moderator) REFERENCES public."USERS"(id);


--
-- TOC entry 5072 (class 2606 OID 25758)
-- Name: USER_moderation_events moderation_events_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."USER_moderation_events"
    ADD CONSTRAINT moderation_events_user_id_fkey FOREIGN KEY ("user") REFERENCES public."USERS"(id) ON DELETE CASCADE;


--
-- TOC entry 5079 (class 2606 OID 25913)
-- Name: RESTAURANT_opening_hours opening_hours_restaurant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."RESTAURANT_opening_hours"
    ADD CONSTRAINT opening_hours_restaurant_id_fkey FOREIGN KEY (restaurant_id) REFERENCES public."RESTAURANTS"(id) ON DELETE CASCADE;


--
-- TOC entry 5087 (class 2606 OID 26171)
-- Name: ORDER_order_items order_items_dish_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."ORDER_order_items"
    ADD CONSTRAINT order_items_dish_fkey FOREIGN KEY (dish) REFERENCES public."RESTAURANT_dishes"(id);


--
-- TOC entry 5088 (class 2606 OID 26166)
-- Name: ORDER_order_items order_items_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."ORDER_order_items"
    ADD CONSTRAINT order_items_order_id_fkey FOREIGN KEY (order_id) REFERENCES public."ORDERS"(id) ON DELETE CASCADE;


--
-- TOC entry 5083 (class 2606 OID 26137)
-- Name: ORDERS orders_customer_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."ORDERS"
    ADD CONSTRAINT orders_customer_fkey FOREIGN KEY (customer) REFERENCES public."USERS"(id) ON DELETE RESTRICT;


--
-- TOC entry 5084 (class 2606 OID 26265)
-- Name: ORDERS orders_delivery_address_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."ORDERS"
    ADD CONSTRAINT orders_delivery_address_fkey FOREIGN KEY (delivery_address) REFERENCES public."USER_addresses"(id);


--
-- TOC entry 5085 (class 2606 OID 26142)
-- Name: ORDERS orders_restaurant_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."ORDERS"
    ADD CONSTRAINT orders_restaurant_fkey FOREIGN KEY (restaurant) REFERENCES public."RESTAURANTS"(id) ON DELETE RESTRICT;


--
-- TOC entry 5086 (class 2606 OID 26147)
-- Name: ORDERS orders_voucher_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."ORDERS"
    ADD CONSTRAINT orders_voucher_fkey FOREIGN KEY (voucher) REFERENCES public."ORDER_vouchers"(id);


--
-- TOC entry 5089 (class 2606 OID 26255)
-- Name: RESTAURANT_cuisines_relations restaurant_cuisines_cuisine_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."RESTAURANT_cuisines_relations"
    ADD CONSTRAINT restaurant_cuisines_cuisine_fkey FOREIGN KEY (cuisine) REFERENCES public."RESTAURANT_cuisines"(id) ON DELETE CASCADE;


--
-- TOC entry 5090 (class 2606 OID 26250)
-- Name: RESTAURANT_cuisines_relations restaurant_cuisines_restaurant_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."RESTAURANT_cuisines_relations"
    ADD CONSTRAINT restaurant_cuisines_restaurant_fkey FOREIGN KEY (restaurant) REFERENCES public."RESTAURANTS"(id) ON DELETE CASCADE;


--
-- TOC entry 5077 (class 2606 OID 25875)
-- Name: RESTAURANTS restaurants_delivery_zone_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."RESTAURANTS"
    ADD CONSTRAINT restaurants_delivery_zone_fkey FOREIGN KEY (delivery_zone) REFERENCES public."LOCATION_delivery_zones"(id);


--
-- TOC entry 5078 (class 2606 OID 25870)
-- Name: RESTAURANTS restaurants_owner_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."RESTAURANTS"
    ADD CONSTRAINT restaurants_owner_id_fkey FOREIGN KEY (owner_id) REFERENCES public."USERS"(id) ON DELETE CASCADE;


--
-- TOC entry 5070 (class 2606 OID 25729)
-- Name: USER_password_resets user_password_resets_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."USER_password_resets"
    ADD CONSTRAINT user_password_resets_user_id_fkey FOREIGN KEY ("user") REFERENCES public."USERS"(id) ON DELETE CASCADE;


-- Completed on 2025-12-06 18:36:46

--
-- PostgreSQL database dump complete
--

\unrestrict W5uDkSaDOAxVYNlrHarFHzFpfRSgir310veyoeBFgc1lCTGtncIzS3CI7j6InDc

