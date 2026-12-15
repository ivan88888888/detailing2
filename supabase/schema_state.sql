--
-- PostgreSQL database dump
--

\restrict BjjdGL7KZ4Hhee2yUyOtbyZixozebSstSBnMxmgKmaAFIcMJhrP2b8k5Zttg4Ua

-- Dumped from database version 17.12
-- Dumped by pg_dump version 17.12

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
-- Name: public; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA public;


--
-- Name: SCHEMA public; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON SCHEMA public IS 'standard public schema';


--
-- Name: appt_fill_end(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.appt_fill_end() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
begin
  if new.ends_at is null or new.ends_at <= new.starts_at then
    new.ends_at := new.starts_at + make_interval(mins => coalesce(new.duration_min, 60));
  end if;
  new.duration_min := round(extract(epoch from (new.ends_at - new.starts_at)) / 60);
  return new;
end $$;


--
-- Name: inbox_add_message(text, text, text, text, text, text, text, text, timestamp with time zone, uuid); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.inbox_add_message(p_channel text, p_external_id text, p_name text, p_username text, p_direction text, p_text text, p_ext_msg_id text, p_conn text, p_at timestamp with time zone, p_sent_by uuid DEFAULT NULL::uuid) RETURNS uuid
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
declare cid uuid; n int;
begin
  insert into conversations (channel, external_id, display_name, username, business_connection_id, client_id)
  values (p_channel, p_external_id, p_name, p_username, p_conn,
    (select c.id from clients c where
       (p_channel = 'telegram' and p_username is not null and lower(replace(coalesce(c.telegram, ''), '@', '')) = lower(p_username)) or
       (p_channel = 'instagram' and p_username is not null and lower(regexp_replace(coalesce(c.instagram, ''), '^.*instagram\.com/|[@/]', '', 'g')) = lower(p_username)) or
       (p_channel = 'whatsapp' and regexp_replace(coalesce(c.phone, ''), '\D', '', 'g') = p_external_id)
     limit 1))
  on conflict (channel, external_id) do update set display_name = coalesce(excluded.display_name, conversations.display_name),
    username = coalesce(excluded.username, conversations.username), business_connection_id = coalesce(excluded.business_connection_id, conversations.business_connection_id)
  returning id into cid;
  insert into messages (conversation_id, direction, text, ext_msg_id, sent_by, created_at) values (cid, p_direction, p_text, p_ext_msg_id, p_sent_by, p_at)
  on conflict (conversation_id, ext_msg_id) do nothing;
  get diagnostics n = row_count;
  if n = 1 then
    update conversations set last_text = left(coalesce(p_text, ''), 200), last_message_at = p_at, unread = case when p_direction = 'out' then 0 else unread + 1 end where id = cid;
  end if;
  return cid;
end $$;


--
-- Name: is_staff(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.is_staff() RETURNS boolean
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO 'public'
    AS $$ select exists (select 1 from staff where user_id = auth.uid()) $$;


--
-- Name: on_lead_created(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.on_lead_created() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$ begin insert into timeline (lead_id, kind, text) values (new.id, 'lead', 'Заявку отримано з сайту'); return new; end $$;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: ad_spend; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ad_spend (
    id bigint NOT NULL,
    month date NOT NULL,
    channel text NOT NULL,
    amount_uah numeric NOT NULL,
    note text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ad_spend_amount_uah_check CHECK ((amount_uah >= (0)::numeric))
);


--
-- Name: ad_spend_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.ad_spend ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.ad_spend_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: appointment_items; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.appointment_items (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    appointment_id uuid NOT NULL,
    service_id bigint,
    name text NOT NULL,
    price numeric DEFAULT 0 NOT NULL,
    currency text DEFAULT 'UAH'::text NOT NULL,
    qty numeric DEFAULT 1 NOT NULL
);


--
-- Name: appointments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.appointments (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    client_id uuid,
    car_id uuid,
    lead_id uuid,
    kind text DEFAULT 'inspection'::text NOT NULL,
    starts_at timestamp with time zone NOT NULL,
    duration_min integer,
    assignee uuid,
    status text DEFAULT 'new'::text NOT NULL,
    notes text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    master_id bigint,
    box_id bigint,
    ends_at timestamp with time zone,
    CONSTRAINT appointments_kind_check CHECK ((kind = ANY (ARRAY['inspection'::text, 'work'::text]))),
    CONSTRAINT appointments_status_check CHECK ((status = ANY (ARRAY['planned'::text, 'done'::text, 'cancelled'::text, 'no_show'::text]))),
    CONSTRAINT appointments_status_chk CHECK ((status = ANY (ARRAY['new'::text, 'confirmed'::text, 'waiting'::text, 'in_progress'::text, 'done'::text, 'cancelled'::text, 'no_show'::text])))
);


--
-- Name: bonus_moves; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.bonus_moves (
    id bigint NOT NULL,
    client_id uuid NOT NULL,
    kind text NOT NULL,
    amount_uah numeric NOT NULL,
    order_id uuid,
    expires_at date,
    note text,
    created_by uuid,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT bonus_moves_kind_check CHECK ((kind = ANY (ARRAY['cashback'::text, 'referral'::text, 'redeem'::text, 'adjust'::text])))
);


--
-- Name: bonus_moves_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.bonus_moves ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.bonus_moves_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: boxes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.boxes (
    id bigint NOT NULL,
    name text NOT NULL,
    kind text NOT NULL,
    active boolean DEFAULT true NOT NULL,
    sort integer DEFAULT 0 NOT NULL,
    CONSTRAINT boxes_kind_check CHECK ((kind = ANY (ARRAY['wet'::text, 'dry'::text])))
);


--
-- Name: boxes_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.boxes ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.boxes_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: cars; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cars (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    client_id uuid NOT NULL,
    brand text,
    model text,
    car_class text,
    color text,
    plate text,
    year integer,
    notes text,
    CONSTRAINT cars_car_class_check CHECK ((car_class = ANY (ARRAY['Седан'::text, 'Кросовер'::text, 'Позашляховик'::text])))
);


--
-- Name: clients; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.clients (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL,
    phone text,
    telegram text,
    viber text,
    whatsapp text,
    instagram text,
    email text,
    source text,
    utm_source text,
    utm_medium text,
    utm_campaign text,
    consent_processing boolean DEFAULT false NOT NULL,
    consent_processing_at timestamp with time zone,
    consent_marketing boolean DEFAULT false NOT NULL,
    consent_marketing_at timestamp with time zone,
    consent_version text,
    notes text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    referred_by uuid
);


--
-- Name: conversations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.conversations (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    channel text NOT NULL,
    external_id text NOT NULL,
    display_name text,
    username text,
    business_connection_id text,
    client_id uuid,
    last_text text,
    last_message_at timestamp with time zone DEFAULT now() NOT NULL,
    unread integer DEFAULT 0 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT conversations_channel_check CHECK ((channel = ANY (ARRAY['telegram'::text, 'viber'::text, 'whatsapp'::text, 'instagram'::text])))
);


--
-- Name: integration_tokens; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.integration_tokens (
    channel text NOT NULL,
    account_id text,
    token text NOT NULL,
    expires_at timestamp with time zone,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: leads; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.leads (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    lead_id_site text,
    name text NOT NULL,
    contact_method text,
    contact text,
    service_interest text,
    status text DEFAULT 'new'::text NOT NULL,
    lost_reason text,
    assignee uuid,
    first_response_at timestamp with time zone,
    next_contact_at date,
    utm_source text,
    utm_medium text,
    utm_campaign text,
    utm_content text,
    utm_term text,
    landing_page text,
    referrer text,
    consent_processing boolean DEFAULT false,
    consent_marketing boolean DEFAULT false,
    consent_version text,
    car text,
    car_class text,
    preferred_time text,
    comment text,
    client_id uuid,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    alert_level integer DEFAULT 0 NOT NULL,
    tg_message_id bigint,
    CONSTRAINT leads_status_check CHECK ((status = ANY (ARRAY['new'::text, 'no_answer'::text, 'in_progress'::text, 'booked'::text, 'client'::text, 'lost'::text])))
);


--
-- Name: loyalty_settings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.loyalty_settings (
    id integer DEFAULT 1 NOT NULL,
    cashback_percent numeric DEFAULT 0 NOT NULL,
    bonus_valid_days integer,
    max_pay_share_percent numeric DEFAULT 100 NOT NULL,
    referral_referrer_uah numeric DEFAULT 0 NOT NULL,
    referral_referred_uah numeric DEFAULT 0 NOT NULL,
    referral_min_order_uah numeric DEFAULT 0 NOT NULL,
    referral_max_per_referrer integer,
    CONSTRAINT loyalty_settings_id_check CHECK ((id = 1))
);


--
-- Name: masters; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.masters (
    id bigint NOT NULL,
    name text NOT NULL,
    staff_user_id uuid,
    active boolean DEFAULT true NOT NULL,
    sort integer DEFAULT 0 NOT NULL
);


--
-- Name: masters_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.masters ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.masters_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: materials; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.materials (
    id bigint NOT NULL,
    name text NOT NULL,
    unit text NOT NULL,
    min_stock numeric DEFAULT 0 NOT NULL,
    active boolean DEFAULT true NOT NULL,
    note text,
    CONSTRAINT materials_unit_check CHECK ((unit = ANY (ARRAY['мл'::text, 'л'::text, 'г'::text, 'кг'::text, 'шт'::text, 'м'::text, 'м²'::text])))
);


--
-- Name: materials_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.materials ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.materials_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: messages; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.messages (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    conversation_id uuid NOT NULL,
    direction text NOT NULL,
    text text,
    ext_msg_id text,
    sent_by uuid,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT messages_direction_check CHECK ((direction = ANY (ARRAY['in'::text, 'out'::text])))
);


--
-- Name: order_items; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.order_items (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    order_id uuid NOT NULL,
    service_id bigint,
    name text NOT NULL,
    price numeric NOT NULL,
    currency text DEFAULT 'UAH'::text NOT NULL,
    qty numeric DEFAULT 1 NOT NULL,
    remind_at date,
    revenue_uah numeric,
    materials_cost_uah numeric,
    labor_cost_uah numeric,
    CONSTRAINT order_items_currency_check CHECK ((currency = ANY (ARRAY['UAH'::text, 'USD'::text])))
);


--
-- Name: order_photos; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.order_photos (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    order_id uuid NOT NULL,
    kind text NOT NULL,
    path text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT order_photos_kind_check CHECK ((kind = ANY (ARRAY['before'::text, 'during'::text, 'after'::text])))
);


--
-- Name: orders; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.orders (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    client_id uuid NOT NULL,
    car_id uuid,
    appointment_id uuid,
    status text DEFAULT 'accepted'::text NOT NULL,
    discount_uah numeric DEFAULT 0 NOT NULL,
    usd_rate numeric,
    payment_method text,
    paid_uah numeric,
    paid_at timestamp with time zone,
    intake_notes text,
    delivery_notes text,
    delivered_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    share_status boolean DEFAULT false NOT NULL,
    public_token text DEFAULT replace((gen_random_uuid())::text, '-'::text, ''::text) NOT NULL,
    material_factor numeric DEFAULT 1 NOT NULL,
    stock_deducted boolean DEFAULT false NOT NULL,
    materials_cost_uah numeric,
    total_uah numeric,
    labor_cost_uah numeric,
    bonus_used_uah numeric(12,2) DEFAULT 0 NOT NULL,
    bonus_accrued_uah numeric,
    CONSTRAINT orders_payment_method_check CHECK ((payment_method = ANY (ARRAY['cash'::text, 'card'::text, 'transfer'::text]))),
    CONSTRAINT orders_status_check CHECK ((status = ANY (ARRAY['accepted'::text, 'in_progress'::text, 'ready'::text, 'delivered'::text])))
);


--
-- Name: service_norms; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.service_norms (
    id bigint NOT NULL,
    service_id bigint NOT NULL,
    material_id bigint NOT NULL,
    qty numeric NOT NULL,
    CONSTRAINT service_norms_qty_check CHECK ((qty >= (0)::numeric))
);


--
-- Name: service_norms_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.service_norms ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.service_norms_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: services; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.services (
    id bigint NOT NULL,
    category text NOT NULL,
    name text NOT NULL,
    price_from numeric,
    currency text DEFAULT 'UAH'::text NOT NULL,
    price_text text,
    duration_text text,
    return_interval_days integer,
    active boolean DEFAULT true NOT NULL,
    sort integer DEFAULT 0 NOT NULL,
    work_minutes integer,
    CONSTRAINT services_currency_check CHECK ((currency = ANY (ARRAY['UAH'::text, 'USD'::text])))
);


--
-- Name: services_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.services ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.services_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: settings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.settings (
    id integer DEFAULT 1 NOT NULL,
    hourly_cost_uah numeric DEFAULT 0 NOT NULL,
    usd_rate numeric,
    CONSTRAINT settings_id_check CHECK ((id = 1))
);


--
-- Name: staff; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.staff (
    user_id uuid NOT NULL,
    name text NOT NULL,
    role text DEFAULT 'owner'::text NOT NULL
);


--
-- Name: stock_moves; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.stock_moves (
    id bigint NOT NULL,
    material_id bigint NOT NULL,
    kind text NOT NULL,
    qty numeric NOT NULL,
    unit_cost_uah numeric,
    order_id uuid,
    note text,
    created_by uuid,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT stock_moves_kind_check CHECK ((kind = ANY (ARRAY['in'::text, 'out'::text, 'adjust'::text])))
);


--
-- Name: stock_moves_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.stock_moves ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.stock_moves_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: tg_connections; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tg_connections (
    id text NOT NULL,
    user_id bigint NOT NULL,
    can_reply boolean DEFAULT true NOT NULL,
    is_enabled boolean DEFAULT true NOT NULL
);


--
-- Name: timeline; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.timeline (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    client_id uuid,
    lead_id uuid,
    kind text NOT NULL,
    text text,
    created_by uuid,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: v_stock; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.v_stock AS
SELECT
    NULL::bigint AS id,
    NULL::text AS name,
    NULL::text AS unit,
    NULL::numeric AS min_stock,
    NULL::boolean AS active,
    NULL::numeric AS balance,
    NULL::numeric AS avg_cost;


--
-- Name: ad_spend ad_spend_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ad_spend
    ADD CONSTRAINT ad_spend_pkey PRIMARY KEY (id);


--
-- Name: appointment_items appointment_items_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.appointment_items
    ADD CONSTRAINT appointment_items_pkey PRIMARY KEY (id);


--
-- Name: appointments appointments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.appointments
    ADD CONSTRAINT appointments_pkey PRIMARY KEY (id);


--
-- Name: bonus_moves bonus_moves_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bonus_moves
    ADD CONSTRAINT bonus_moves_pkey PRIMARY KEY (id);


--
-- Name: boxes boxes_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.boxes
    ADD CONSTRAINT boxes_name_key UNIQUE (name);


--
-- Name: boxes boxes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.boxes
    ADD CONSTRAINT boxes_pkey PRIMARY KEY (id);


--
-- Name: cars cars_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cars
    ADD CONSTRAINT cars_pkey PRIMARY KEY (id);


--
-- Name: clients clients_phone_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients
    ADD CONSTRAINT clients_phone_key UNIQUE (phone);


--
-- Name: clients clients_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients
    ADD CONSTRAINT clients_pkey PRIMARY KEY (id);


--
-- Name: conversations conversations_channel_external_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conversations
    ADD CONSTRAINT conversations_channel_external_id_key UNIQUE (channel, external_id);


--
-- Name: conversations conversations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conversations
    ADD CONSTRAINT conversations_pkey PRIMARY KEY (id);


--
-- Name: integration_tokens integration_tokens_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.integration_tokens
    ADD CONSTRAINT integration_tokens_pkey PRIMARY KEY (channel);


--
-- Name: leads leads_lead_id_site_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.leads
    ADD CONSTRAINT leads_lead_id_site_key UNIQUE (lead_id_site);


--
-- Name: leads leads_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.leads
    ADD CONSTRAINT leads_pkey PRIMARY KEY (id);


--
-- Name: loyalty_settings loyalty_settings_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.loyalty_settings
    ADD CONSTRAINT loyalty_settings_pkey PRIMARY KEY (id);


--
-- Name: masters masters_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.masters
    ADD CONSTRAINT masters_name_key UNIQUE (name);


--
-- Name: masters masters_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.masters
    ADD CONSTRAINT masters_pkey PRIMARY KEY (id);


--
-- Name: materials materials_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.materials
    ADD CONSTRAINT materials_pkey PRIMARY KEY (id);


--
-- Name: messages messages_conversation_id_ext_msg_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.messages
    ADD CONSTRAINT messages_conversation_id_ext_msg_id_key UNIQUE (conversation_id, ext_msg_id);


--
-- Name: messages messages_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.messages
    ADD CONSTRAINT messages_pkey PRIMARY KEY (id);


--
-- Name: order_items order_items_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_pkey PRIMARY KEY (id);


--
-- Name: order_photos order_photos_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_photos
    ADD CONSTRAINT order_photos_pkey PRIMARY KEY (id);


--
-- Name: orders orders_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_pkey PRIMARY KEY (id);


--
-- Name: service_norms service_norms_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.service_norms
    ADD CONSTRAINT service_norms_pkey PRIMARY KEY (id);


--
-- Name: service_norms service_norms_service_id_material_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.service_norms
    ADD CONSTRAINT service_norms_service_id_material_id_key UNIQUE (service_id, material_id);


--
-- Name: services services_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.services
    ADD CONSTRAINT services_pkey PRIMARY KEY (id);


--
-- Name: settings settings_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.settings
    ADD CONSTRAINT settings_pkey PRIMARY KEY (id);


--
-- Name: staff staff_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.staff
    ADD CONSTRAINT staff_pkey PRIMARY KEY (user_id);


--
-- Name: stock_moves stock_moves_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stock_moves
    ADD CONSTRAINT stock_moves_pkey PRIMARY KEY (id);


--
-- Name: tg_connections tg_connections_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tg_connections
    ADD CONSTRAINT tg_connections_pkey PRIMARY KEY (id);


--
-- Name: timeline timeline_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.timeline
    ADD CONSTRAINT timeline_pkey PRIMARY KEY (id);


--
-- Name: appointments_box_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX appointments_box_idx ON public.appointments USING btree (box_id);


--
-- Name: appointments_created_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX appointments_created_idx ON public.appointments USING btree (created_at);


--
-- Name: appointments_master_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX appointments_master_idx ON public.appointments USING btree (master_id);


--
-- Name: appointments_starts_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX appointments_starts_idx ON public.appointments USING btree (starts_at);


--
-- Name: appointments_status_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX appointments_status_idx ON public.appointments USING btree (status);


--
-- Name: appt_items_appt_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX appt_items_appt_idx ON public.appointment_items USING btree (appointment_id);


--
-- Name: messages_conv_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX messages_conv_idx ON public.messages USING btree (conversation_id, created_at);


--
-- Name: orders_public_token_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX orders_public_token_idx ON public.orders USING btree (public_token);


--
-- Name: v_stock _RETURN; Type: RULE; Schema: public; Owner: -
--

CREATE OR REPLACE VIEW public.v_stock WITH (security_invoker='true') AS
 SELECT m.id,
    m.name,
    m.unit,
    m.min_stock,
    m.active,
    COALESCE(sum(s.qty), (0)::numeric) AS balance,
    COALESCE((sum((s.qty * s.unit_cost_uah)) FILTER (WHERE (s.kind = 'in'::text)) / NULLIF(sum(s.qty) FILTER (WHERE (s.kind = 'in'::text)), (0)::numeric)), (0)::numeric) AS avg_cost
   FROM (public.materials m
     LEFT JOIN public.stock_moves s ON ((s.material_id = m.id)))
  GROUP BY m.id;


--
-- Name: appointments appt_fill_end; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER appt_fill_end BEFORE INSERT OR UPDATE ON public.appointments FOR EACH ROW EXECUTE FUNCTION public.appt_fill_end();


--
-- Name: leads lead_created; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER lead_created AFTER INSERT ON public.leads FOR EACH ROW EXECUTE FUNCTION public.on_lead_created();


--
-- Name: appointment_items appointment_items_appointment_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.appointment_items
    ADD CONSTRAINT appointment_items_appointment_id_fkey FOREIGN KEY (appointment_id) REFERENCES public.appointments(id) ON DELETE CASCADE;


--
-- Name: appointment_items appointment_items_service_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.appointment_items
    ADD CONSTRAINT appointment_items_service_id_fkey FOREIGN KEY (service_id) REFERENCES public.services(id);


--
-- Name: appointments appointments_assignee_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.appointments
    ADD CONSTRAINT appointments_assignee_fkey FOREIGN KEY (assignee) REFERENCES public.staff(user_id);


--
-- Name: appointments appointments_box_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.appointments
    ADD CONSTRAINT appointments_box_id_fkey FOREIGN KEY (box_id) REFERENCES public.boxes(id) ON DELETE SET NULL;


--
-- Name: appointments appointments_car_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.appointments
    ADD CONSTRAINT appointments_car_id_fkey FOREIGN KEY (car_id) REFERENCES public.cars(id) ON DELETE SET NULL;


--
-- Name: appointments appointments_client_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.appointments
    ADD CONSTRAINT appointments_client_id_fkey FOREIGN KEY (client_id) REFERENCES public.clients(id) ON DELETE CASCADE;


--
-- Name: appointments appointments_lead_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.appointments
    ADD CONSTRAINT appointments_lead_id_fkey FOREIGN KEY (lead_id) REFERENCES public.leads(id) ON DELETE SET NULL;


--
-- Name: appointments appointments_master_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.appointments
    ADD CONSTRAINT appointments_master_id_fkey FOREIGN KEY (master_id) REFERENCES public.masters(id) ON DELETE SET NULL;


--
-- Name: bonus_moves bonus_moves_client_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bonus_moves
    ADD CONSTRAINT bonus_moves_client_id_fkey FOREIGN KEY (client_id) REFERENCES public.clients(id) ON DELETE CASCADE;


--
-- Name: bonus_moves bonus_moves_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bonus_moves
    ADD CONSTRAINT bonus_moves_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.orders(id) ON DELETE SET NULL;


--
-- Name: cars cars_client_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cars
    ADD CONSTRAINT cars_client_id_fkey FOREIGN KEY (client_id) REFERENCES public.clients(id) ON DELETE CASCADE;


--
-- Name: clients clients_referred_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients
    ADD CONSTRAINT clients_referred_by_fkey FOREIGN KEY (referred_by) REFERENCES public.clients(id) ON DELETE SET NULL;


--
-- Name: conversations conversations_client_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conversations
    ADD CONSTRAINT conversations_client_id_fkey FOREIGN KEY (client_id) REFERENCES public.clients(id) ON DELETE SET NULL;


--
-- Name: leads leads_assignee_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.leads
    ADD CONSTRAINT leads_assignee_fkey FOREIGN KEY (assignee) REFERENCES public.staff(user_id);


--
-- Name: leads leads_client_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.leads
    ADD CONSTRAINT leads_client_id_fkey FOREIGN KEY (client_id) REFERENCES public.clients(id) ON DELETE SET NULL;


--
-- Name: masters masters_staff_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.masters
    ADD CONSTRAINT masters_staff_user_id_fkey FOREIGN KEY (staff_user_id) REFERENCES public.staff(user_id) ON DELETE SET NULL;


--
-- Name: messages messages_conversation_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.messages
    ADD CONSTRAINT messages_conversation_id_fkey FOREIGN KEY (conversation_id) REFERENCES public.conversations(id) ON DELETE CASCADE;


--
-- Name: order_items order_items_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.orders(id) ON DELETE CASCADE;


--
-- Name: order_items order_items_service_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_service_id_fkey FOREIGN KEY (service_id) REFERENCES public.services(id);


--
-- Name: order_photos order_photos_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_photos
    ADD CONSTRAINT order_photos_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.orders(id) ON DELETE CASCADE;


--
-- Name: orders orders_appointment_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_appointment_id_fkey FOREIGN KEY (appointment_id) REFERENCES public.appointments(id) ON DELETE SET NULL;


--
-- Name: orders orders_car_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_car_id_fkey FOREIGN KEY (car_id) REFERENCES public.cars(id) ON DELETE SET NULL;


--
-- Name: orders orders_client_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_client_id_fkey FOREIGN KEY (client_id) REFERENCES public.clients(id) ON DELETE CASCADE;


--
-- Name: service_norms service_norms_material_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.service_norms
    ADD CONSTRAINT service_norms_material_id_fkey FOREIGN KEY (material_id) REFERENCES public.materials(id) ON DELETE CASCADE;


--
-- Name: service_norms service_norms_service_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.service_norms
    ADD CONSTRAINT service_norms_service_id_fkey FOREIGN KEY (service_id) REFERENCES public.services(id) ON DELETE CASCADE;


--
-- Name: staff staff_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.staff
    ADD CONSTRAINT staff_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: stock_moves stock_moves_material_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stock_moves
    ADD CONSTRAINT stock_moves_material_id_fkey FOREIGN KEY (material_id) REFERENCES public.materials(id) ON DELETE CASCADE;


--
-- Name: stock_moves stock_moves_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stock_moves
    ADD CONSTRAINT stock_moves_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.orders(id) ON DELETE SET NULL;


--
-- Name: timeline timeline_client_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.timeline
    ADD CONSTRAINT timeline_client_id_fkey FOREIGN KEY (client_id) REFERENCES public.clients(id) ON DELETE CASCADE;


--
-- Name: timeline timeline_lead_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.timeline
    ADD CONSTRAINT timeline_lead_id_fkey FOREIGN KEY (lead_id) REFERENCES public.leads(id) ON DELETE CASCADE;


--
-- Name: ad_spend; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.ad_spend ENABLE ROW LEVEL SECURITY;

--
-- Name: appointment_items; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.appointment_items ENABLE ROW LEVEL SECURITY;

--
-- Name: appointments; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.appointments ENABLE ROW LEVEL SECURITY;

--
-- Name: bonus_moves; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.bonus_moves ENABLE ROW LEVEL SECURITY;

--
-- Name: boxes; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.boxes ENABLE ROW LEVEL SECURITY;

--
-- Name: cars; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.cars ENABLE ROW LEVEL SECURITY;

--
-- Name: clients; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.clients ENABLE ROW LEVEL SECURITY;

--
-- Name: conversations; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.conversations ENABLE ROW LEVEL SECURITY;

--
-- Name: integration_tokens; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.integration_tokens ENABLE ROW LEVEL SECURITY;

--
-- Name: leads; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.leads ENABLE ROW LEVEL SECURITY;

--
-- Name: loyalty_settings; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.loyalty_settings ENABLE ROW LEVEL SECURITY;

--
-- Name: masters; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.masters ENABLE ROW LEVEL SECURITY;

--
-- Name: materials; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.materials ENABLE ROW LEVEL SECURITY;

--
-- Name: messages; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.messages ENABLE ROW LEVEL SECURITY;

--
-- Name: order_items; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.order_items ENABLE ROW LEVEL SECURITY;

--
-- Name: order_photos; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.order_photos ENABLE ROW LEVEL SECURITY;

--
-- Name: orders; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.orders ENABLE ROW LEVEL SECURITY;

--
-- Name: service_norms; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.service_norms ENABLE ROW LEVEL SECURITY;

--
-- Name: services; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.services ENABLE ROW LEVEL SECURITY;

--
-- Name: settings; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.settings ENABLE ROW LEVEL SECURITY;

--
-- Name: staff; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.staff ENABLE ROW LEVEL SECURITY;

--
-- Name: staff staff_select_team; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY staff_select_team ON public.staff FOR SELECT TO authenticated USING (public.is_staff());


--
-- Name: stock_moves; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.stock_moves ENABLE ROW LEVEL SECURITY;

--
-- Name: tg_connections; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.tg_connections ENABLE ROW LEVEL SECURITY;

--
-- Name: timeline; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.timeline ENABLE ROW LEVEL SECURITY;

--
-- Name: ad_spend лише команда; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "лише команда" ON public.ad_spend TO authenticated USING (public.is_staff()) WITH CHECK (public.is_staff());


--
-- Name: appointment_items лише команда; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "лише команда" ON public.appointment_items TO authenticated USING (public.is_staff()) WITH CHECK (public.is_staff());


--
-- Name: appointments лише команда; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "лише команда" ON public.appointments TO authenticated USING (public.is_staff()) WITH CHECK (public.is_staff());


--
-- Name: bonus_moves лише команда; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "лише команда" ON public.bonus_moves TO authenticated USING (public.is_staff()) WITH CHECK (public.is_staff());


--
-- Name: boxes лише команда; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "лише команда" ON public.boxes TO authenticated USING (public.is_staff()) WITH CHECK (public.is_staff());


--
-- Name: cars лише команда; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "лише команда" ON public.cars TO authenticated USING (public.is_staff()) WITH CHECK (public.is_staff());


--
-- Name: clients лише команда; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "лише команда" ON public.clients TO authenticated USING (public.is_staff()) WITH CHECK (public.is_staff());


--
-- Name: conversations лише команда; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "лише команда" ON public.conversations TO authenticated USING (public.is_staff()) WITH CHECK (public.is_staff());


--
-- Name: leads лише команда; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "лише команда" ON public.leads TO authenticated USING (public.is_staff()) WITH CHECK (public.is_staff());


--
-- Name: loyalty_settings лише команда; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "лише команда" ON public.loyalty_settings TO authenticated USING (public.is_staff()) WITH CHECK (public.is_staff());


--
-- Name: masters лише команда; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "лише команда" ON public.masters TO authenticated USING (public.is_staff()) WITH CHECK (public.is_staff());


--
-- Name: materials лише команда; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "лише команда" ON public.materials TO authenticated USING (public.is_staff()) WITH CHECK (public.is_staff());


--
-- Name: messages лише команда; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "лише команда" ON public.messages TO authenticated USING (public.is_staff()) WITH CHECK (public.is_staff());


--
-- Name: order_items лише команда; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "лише команда" ON public.order_items TO authenticated USING (public.is_staff()) WITH CHECK (public.is_staff());


--
-- Name: order_photos лише команда; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "лише команда" ON public.order_photos TO authenticated USING (public.is_staff()) WITH CHECK (public.is_staff());


--
-- Name: orders лише команда; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "лише команда" ON public.orders TO authenticated USING (public.is_staff()) WITH CHECK (public.is_staff());


--
-- Name: service_norms лише команда; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "лише команда" ON public.service_norms TO authenticated USING (public.is_staff()) WITH CHECK (public.is_staff());


--
-- Name: services лише команда; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "лише команда" ON public.services TO authenticated USING (public.is_staff()) WITH CHECK (public.is_staff());


--
-- Name: settings лише команда; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "лише команда" ON public.settings TO authenticated USING (public.is_staff()) WITH CHECK (public.is_staff());


--
-- Name: stock_moves лише команда; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "лише команда" ON public.stock_moves TO authenticated USING (public.is_staff()) WITH CHECK (public.is_staff());


--
-- Name: tg_connections лише команда; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "лише команда" ON public.tg_connections TO authenticated USING (public.is_staff()) WITH CHECK (public.is_staff());


--
-- Name: timeline лише команда; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "лише команда" ON public.timeline TO authenticated USING (public.is_staff()) WITH CHECK (public.is_staff());


--
-- PostgreSQL database dump complete
--

\unrestrict BjjdGL7KZ4Hhee2yUyOtbyZixozebSstSBnMxmgKmaAFIcMJhrP2b8k5Zttg4Ua

