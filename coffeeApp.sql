--
-- PostgreSQL database dump
--

\restrict EnqCjNFGHgTzZj5wYbGI5UPU9xmmZ9DWYcuem3tDhchQ7GLs7Gwjc9E9XqE6SK6

-- Dumped from database version 18.1
-- Dumped by pg_dump version 18.1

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

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: categories; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.categories (
    id integer NOT NULL,
    name text
);


ALTER TABLE public.categories OWNER TO postgres;

--
-- Name: categories_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.categories_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.categories_id_seq OWNER TO postgres;

--
-- Name: categories_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.categories_id_seq OWNED BY public.categories.id;


--
-- Name: drinks; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.drinks (
    id integer NOT NULL,
    name text,
    description text,
    image text,
    price_s numeric,
    price_m numeric,
    price_l numeric,
    rating numeric,
    category_id integer
);


ALTER TABLE public.drinks OWNER TO postgres;

--
-- Name: drinks_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.drinks_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.drinks_id_seq OWNER TO postgres;

--
-- Name: drinks_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.drinks_id_seq OWNED BY public.drinks.id;


--
-- Name: order_items; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_items (
    id integer NOT NULL,
    order_id integer NOT NULL,
    drink_id integer NOT NULL,
    size character varying(5) NOT NULL,
    quantity integer DEFAULT 1,
    sweetness integer DEFAULT 100,
    ice integer DEFAULT 100,
    notes text,
    is_favorite boolean DEFAULT false,
    price numeric(10,2) NOT NULL
);


ALTER TABLE public.order_items OWNER TO postgres;

--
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
-- Name: order_items_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.order_items_id_seq OWNED BY public.order_items.id;


--
-- Name: orders; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.orders (
    id integer NOT NULL,
    order_type character varying(20) NOT NULL,
    arrival_time character varying(20) NOT NULL,
    total_amount numeric(10,2) NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    paymentmethod character varying(50),
    user_id integer,
    status character varying(20) DEFAULT 'PENDING'::character varying,
    receipt_number character varying(50) NOT NULL,
    CONSTRAINT status_check CHECK (((status)::text = ANY ((ARRAY['PENDING'::character varying, 'PROCESSING'::character varying, 'COMPLETED'::character varying, 'DONE'::character varying])::text[])))
);


ALTER TABLE public.orders OWNER TO postgres;

--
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
-- Name: orders_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.orders_id_seq OWNED BY public.orders.id;


--
-- Name: users; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.users (
    id integer NOT NULL,
    username character varying(50) NOT NULL,
    email character varying(100) NOT NULL,
    password_hash character varying(255) NOT NULL,
    phone character varying(20),
    address text,
    avatar_url text,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now(),
    balance numeric(10,2) DEFAULT 0,
    role character varying(20) DEFAULT 'USER'::character varying
);


ALTER TABLE public.users OWNER TO postgres;

--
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
-- Name: users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.users_id_seq OWNED BY public.users.id;


--
-- Name: categories id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.categories ALTER COLUMN id SET DEFAULT nextval('public.categories_id_seq'::regclass);


--
-- Name: drinks id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.drinks ALTER COLUMN id SET DEFAULT nextval('public.drinks_id_seq'::regclass);


--
-- Name: order_items id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_items ALTER COLUMN id SET DEFAULT nextval('public.order_items_id_seq'::regclass);


--
-- Name: orders id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.orders ALTER COLUMN id SET DEFAULT nextval('public.orders_id_seq'::regclass);


--
-- Name: users id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);


--
-- Data for Name: categories; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.categories (id, name) FROM stdin;
1	SIGNATURE
2	TOP-SELLING
3	ICED
4	HOT
5	FRAPPED
7	PROMOTION
8	SeasonalDrink
\.


--
-- Data for Name: drinks; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.drinks (id, name, description, image, price_s, price_m, price_l, rating, category_id) FROM stdin;
1	Latte ☕	Smooth espresso with steamed milk	/uploads/1772295525655_tabitha-turner-3n3mPoGko8g-unsplash.jpg	3.5	4.5	5.5	4.8	3
2	Americano ☕	Espresso with hot water	/uploads/1772274970102_Screenshot 2026-01-27 094910.png	3.8	4.8	5.8	4.6	4
3	Espresso ☕	Espresso	/uploads/1772295531672_matt-hoffman-IE-gdqEg45M-unsplash.jpg	3.8	4.8	5.8	4.6	5
4	Mocha 🍫	Espresso with chocolate and milk	/uploads/1772295536872_phil-desforges-Nw8wbiDE3gU-unsplash.jpg	4	5	6	4.7	8
6	Matcha	Calm with Matcha 	/uploads/1772295539606_jason-leung-Z-hvocTfR_s-unsplash.jpg	2.5	3	3.5	4.8	3
7	Lemon Tea	Zen	/uploads/1772295664467_mockup-graphics-DJyffTDrXQI-unsplash.jpg	1.5	2	2.5	7.8	1
8	Chocolate 	Bitter Sweet	/uploads/1773162539866_choco.jpg	2	2.5	3	10	3
\.


--
-- Data for Name: order_items; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_items (id, order_id, drink_id, size, quantity, sweetness, ice, notes, is_favorite, price) FROM stdin;
6	4	1	M	4	100	100		f	18.00
7	5	2	M	1	0	100		t	4.80
8	6	4	M	1	100	100		f	5.00
9	7	4	S	1	25	100	less coffee	f	4.00
10	7	4	L	1	50	100	normal coffee	f	6.00
11	8	1	M	1	100	100		f	4.50
12	8	1	M	1	100	100		f	4.50
13	9	1	M	4	100	100		f	18.00
14	10	1	M	1	100	100		f	4.50
15	11	1	M	1	100	100		t	4.50
16	12	2	M	1	100	100		f	4.80
17	13	1	M	1	100	100		f	4.50
18	14	1	M	1	100	100		f	4.50
19	14	2	M	1	100	100		f	4.80
20	15	1	M	1	100	100		f	4.50
21	16	1	M	2	100	100		f	9.00
22	17	1	M	2	100	100		f	9.00
23	18	1	M	2	100	100		f	9.00
24	19	1	M	1	100	100		f	4.50
25	20	1	M	1	100	100		f	4.50
26	21	1	L	1	50	100	chamnan 	f	5.50
27	22	1	M	1	100	100		f	4.50
28	23	1	M	1	100	100		f	4.50
29	24	1	M	1	100	100		f	4.50
30	25	1	M	1	100	100		f	4.50
31	26	2	M	1	100	100		f	4.80
32	27	2	M	1	100	100		f	4.80
33	28	2	M	1	100	100		f	4.80
34	29	1	M	1	100	100		f	4.50
35	30	1	M	1	100	100		f	4.50
36	32	2	M	1	50	50		f	4.80
37	33	7	M	1	100	100		f	2.00
38	34	7	M	1	100	100		f	2.00
39	35	7	M	1	100	100		f	2.00
40	36	6	M	1	50	50		f	3.00
41	37	4	M	1	100	100		f	5.00
42	38	3	M	1	100	100		f	4.80
43	39	3	M	2	100	100		f	9.60
44	39	2	M	2	100	100		f	9.60
45	39	1	M	2	100	100		f	9.00
46	40	6	S	1	50	100		f	2.50
47	41	6	M	1	100	100		f	3.00
48	42	3	M	2	100	100		f	9.60
49	42	2	M	1	100	100		f	4.80
50	43	4	M	1	100	100		f	5.00
\.


--
-- Data for Name: orders; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.orders (id, order_type, arrival_time, total_amount, created_at, paymentmethod, user_id, status, receipt_number) FROM stdin;
43	pickup	arrived	5.00	2026-03-11 02:46:29.333057	CARD	1	COMPLETED	RCPT-989288
40	pickup	arrived	2.50	2026-03-09 15:57:07.607876	TOP_UP	1	COMPLETED	RCPT-40
4	pickup	arrived	18.00	2026-02-16 14:17:11.618562	ABA BANK	\N	PENDING	RCPT-4
5	pickup	fiveMin	4.80	2026-02-17 07:30:58.925699	ABA BANK	\N	PENDING	RCPT-5
6	tableIn	arrived	5.00	2026-02-17 07:31:40.681918	ABA BANK	\N	PENDING	RCPT-6
7	tableIn	arrived	10.00	2026-02-17 08:43:03.428978	VISA / MasterCard	\N	PENDING	RCPT-7
8	pickup	arrived	9.00	2026-02-17 09:06:35.945661	ABA BANK	\N	PENDING	RCPT-8
9	pickup	arrived	18.00	2026-02-17 09:32:39.095544	VISA / MasterCard	\N	PENDING	RCPT-9
10	pickup	arrived	4.50	2026-02-17 10:41:38.294516	ABA BANK	\N	PENDING	RCPT-10
11	pickup	arrived	4.50	2026-02-17 10:46:35.57141	ABA BANK	\N	PENDING	RCPT-11
12	pickup	arrived	4.80	2026-02-17 10:50:58.561694	Cash	\N	PENDING	RCPT-12
13	pickup	arrived	4.50	2026-02-17 11:10:43.429745	Cash	\N	PENDING	RCPT-13
14	pickup	arrived	9.30	2026-02-17 11:15:56.016573	Cash	\N	PENDING	RCPT-14
15	pickup	arrived	4.50	2026-02-17 11:26:36.117142	Cash	\N	PENDING	RCPT-15
38	pickup	arrived	4.80	2026-03-07 17:42:15.834295	CASH	1	PROCESSING	RCPT-38
33	pickup	arrived	2.00	2026-03-02 07:48:14.657768	TOP_UP	1	PENDING	RCPT-33
35	pickup	arrived	2.00	2026-03-07 14:44:09.981618	TOP_UP	1	PENDING	RCPT-35
29	pickup	arrived	4.50	2026-02-24 00:56:04.455033	TOP_UP	1	PENDING	RCPT-29
27	pickup	arrived	4.80	2026-02-23 09:12:25.232523	ABA BANK	1	PENDING	RCPT-27
26	pickup	arrived	4.80	2026-02-23 06:29:21.524	ABA BANK	1	PENDING	RCPT-26
25	pickup	arrived	4.50	2026-02-23 06:26:46.537218	ABA BANK	1	PENDING	RCPT-25
23	pickup	arrived	4.50	2026-02-23 06:10:06.088946	ABA BANK	1	PENDING	RCPT-23
22	pickup	arrived	4.50	2026-02-23 04:39:43.119697	ABA BANK	1	PENDING	RCPT-22
21	pickup	fiveMin	5.50	2026-02-22 06:45:35.718519	Cash	1	PENDING	RCPT-21
20	pickup	arrived	4.50	2026-02-22 06:43:45.809445	ABA BANK	1	PENDING	RCPT-20
19	pickup	fiveMin	4.50	2026-02-17 12:29:56.495249	ABA BANK	\N	PENDING	RCPT-19
18	pickup	arrived	9.00	2026-02-17 11:37:00.968894	ABA BANK	\N	PENDING	RCPT-18
17	pickup	arrived	9.00	2026-02-17 11:36:40.747016	Cash	\N	PENDING	RCPT-17
24	pickup	arrived	4.50	2026-02-23 06:19:48.159079	ABA BANK	1	PENDING	RCPT-24
28	pickup	arrived	4.80	2026-02-24 00:16:34.888098	ABA BANK	1	PENDING	RCPT-28
16	pickup	arrived	9.00	2026-02-17 11:27:20.306537	Cash	\N	PENDING	RCPT-16
30	pickup	arrived	4.50	2026-02-24 00:56:42.621646	TOP_UP	1	PENDING	RCPT-30
32	pickup	arrived	4.80	2026-02-28 18:06:31.661009	TOP_UP	1	PENDING	RCPT-32
34	pickup	arrived	2.00	2026-03-02 22:22:32.105679	TOP_UP	1	PENDING	RCPT-34
37	pickup	arrived	5.00	2026-03-07 15:27:50.034726	CASH	1	PENDING	RCPT-37
36	pickup	arrived	3.00	2026-03-07 14:53:49.933201	TOP_UP	1	PENDING	RCPT-36
39	pickup	arrived	28.20	2026-03-08 17:16:09.783195	TOP_UP	1	COMPLETED	RCPT-39
41	pickup	arrived	3.00	2026-03-09 17:59:52.135578	TOP_UP	1	COMPLETED	RCPT-41
42	pickup	arrived	14.40	2026-03-11 02:25:55.338756	TOP_UP	1	PENDING	RCPT-755274
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.users (id, username, email, password_hash, phone, address, avatar_url, created_at, updated_at, balance, role) FROM stdin;
5	Ben	Ben@gmail.com	123	098765	Phnom Penh	https://example.com/avatar.jpg	2026-02-23 01:07:05.285296	2026-02-23 03:16:41.889224	0.00	USER
1	Jessi	jessi@gmail.com	123	0999	Phnom Penh	http://10.0.2.2:3000/uploads/avatars/1772280989050.png?ts=1773171174455	2026-02-17 19:35:52.127627	2026-03-11 02:33:03.872779	135.40	USER
10	Jonh	Jonh@gmail.com	123	099999	KEP	https://example.com/avatar.jpg	2026-02-26 17:29:34.104848	2026-02-26 17:29:34.104848	0.00	USER
7	admin	admin@example.com	admin123	000		\N	2026-02-24 08:23:50.545237	2026-02-24 23:15:28.616314	0.00	ADMIN
\.


--
-- Name: categories_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.categories_id_seq', 13, true);


--
-- Name: drinks_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.drinks_id_seq', 8, true);


--
-- Name: order_items_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.order_items_id_seq', 50, true);


--
-- Name: orders_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.orders_id_seq', 43, true);


--
-- Name: users_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.users_id_seq', 10, true);


--
-- Name: categories categories_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_name_key UNIQUE (name);


--
-- Name: categories categories_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_pkey PRIMARY KEY (id);


--
-- Name: drinks drinks_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.drinks
    ADD CONSTRAINT drinks_pkey PRIMARY KEY (id);


--
-- Name: order_items order_items_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_pkey PRIMARY KEY (id);


--
-- Name: orders orders_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_pkey PRIMARY KEY (id);


--
-- Name: orders orders_receipt_number_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_receipt_number_key UNIQUE (receipt_number);


--
-- Name: users users_email_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key UNIQUE (email);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: users users_username_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_username_key UNIQUE (username);


--
-- Name: drinks drinks_category_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.drinks
    ADD CONSTRAINT drinks_category_id_fkey FOREIGN KEY (category_id) REFERENCES public.categories(id);


--
-- Name: order_items fk_drink; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT fk_drink FOREIGN KEY (drink_id) REFERENCES public.drinks(id);


--
-- Name: order_items fk_order; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT fk_order FOREIGN KEY (order_id) REFERENCES public.orders(id) ON DELETE CASCADE;


--
-- Name: orders fk_orders_user; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT fk_orders_user FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict EnqCjNFGHgTzZj5wYbGI5UPU9xmmZ9DWYcuem3tDhchQ7GLs7Gwjc9E9XqE6SK6

