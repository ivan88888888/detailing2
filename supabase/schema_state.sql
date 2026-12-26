--
-- PostgreSQL database dump
--

\restrict XZsrhTlfOeXSCUXFRsdVmDK93pGjQivvnvNlbKleKqAapaonX9GQQgooSVWpkqs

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
-- Name: accrue_birthday_bonuses(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.accrue_birthday_bonuses() RETURNS integer
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
declare
  s record;
  today date := (now() at time zone 'Europe/Kyiv')::date;
  added integer;
begin
  select * into s from loyalty_settings where id = 1;
  if coalesce(s.birthday_bonus_uah, 0) <= 0 then return 0; end if;

  insert into bonus_moves (client_id, kind, amount_uah, expires_at, note)
  select c.id, 'birthday', s.birthday_bonus_uah, today + s.birthday_valid_days, 'Бонус до дня народження'
  from clients c
  where exists (
      select 1 from generate_series(0, s.birthday_days_before) i
      where c.birth_md = to_char(today + i, 'MM-DD')
         -- 29 лютого у невисокосний рік рахуємо як 28-ме
         or (c.birth_md = '02-29' and to_char(today + i, 'MM-DD') = '02-28'
             and extract(day from today + i + 1) = 1))
    and not exists (
      select 1 from bonus_moves m
      where m.client_id = c.id and m.kind = 'birthday' and m.created_at > now() - interval '300 days');

  get diagnostics added = row_count;
  return added;
end $$;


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
-- Name: appt_reschedule(uuid, jsonb); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.appt_reschedule(p_appointment uuid, p_stages jsonb) RETURNS void
    LANGUAGE plpgsql
    SET search_path TO 'public'
    AS $$
declare n int;
begin
  perform 1 from public.appointments
    where id = p_appointment and status not in ('cancelled', 'no_show', 'done') for update;
  if not found then
    raise exception 'Запис не знайдено, скасований, завершений або з неявкою';
  end if;
  update public.appointment_stages s
     set starts_at = v.starts_at, ends_at = v.ends_at, box_id = v.box_id, master_id = v.master_id
    from jsonb_to_recordset(p_stages)
         as v(id uuid, starts_at timestamptz, ends_at timestamptz, box_id bigint, master_id bigint)
   where s.id = v.id and s.appointment_id = p_appointment and s.status <> 'done';
  get diagnostics n = row_count;
  if n <> jsonb_array_length(p_stages) then
    raise exception 'Етапи змінилися, відкрийте запис ще раз';
  end if;
end $$;


--
-- Name: appt_shift(uuid, timestamp with time zone); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.appt_shift(p_appointment uuid, p_start timestamp with time zone) RETURNS void
    LANGUAGE plpgsql
    SET search_path TO 'public'
    AS $$
declare d interval;
begin
  perform 1 from public.appointment_stages where appointment_id = p_appointment for update;
  if exists (select 1 from public.appointment_stages where appointment_id = p_appointment and status <> 'planned') then
    raise exception 'Роботу вже розпочато, такий запис не переноситься';
  end if;
  select p_start - min(starts_at) into d from public.appointment_stages where appointment_id = p_appointment;
  if d is null then raise exception 'У запису немає етапів'; end if;
  update public.appointment_stages
     set starts_at = starts_at + d, ends_at = ends_at + d
   where appointment_id = p_appointment;
end $$;


--
-- Name: appt_stage_advance(uuid); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.appt_stage_advance(p_stage uuid) RETURNS jsonb
    LANGUAGE plpgsql
    SET search_path TO 'public'
    AS $$
declare s public.appointment_stages; nx public.appointment_stages; n timestamptz := now();
begin
  select * into s from public.appointment_stages where id = p_stage for update;
  if not found then raise exception 'Етап не знайдено'; end if;
  if s.status = 'done' then raise exception 'Етап уже завершено'; end if;
  if s.status = 'planned' then
    if exists (select 1 from public.appointment_stages where appointment_id = s.appointment_id and seq < s.seq and status <> 'done') then
      raise exception 'Спершу завершіть попередні етапи';
    end if;
    update public.appointment_stages set status = 'in_progress', started_at = n where id = s.id;
    update public.appointments set status = 'in_progress' where id = s.appointment_id and status in ('new', 'confirmed', 'waiting');
    return jsonb_build_object('action', 'started');
  end if;
  update public.appointment_stages set status = 'done', finished_at = n where id = s.id;
  select * into nx from public.appointment_stages where appointment_id = s.appointment_id and seq > s.seq order by seq limit 1;
  if found then
    update public.appointment_stages set status = 'in_progress', started_at = n where id = nx.id;
    insert into public.timeline (client_id, kind, text, created_by)
      select a.client_id, 'visit', 'Авто переведено: ' || coalesce(b1.name, 'без боксу') || ' → ' || coalesce(b2.name, 'без боксу'), auth.uid()
        from public.appointments a
        left join public.boxes b1 on b1.id = s.box_id
        left join public.boxes b2 on b2.id = nx.box_id
       where a.id = s.appointment_id and a.client_id is not null;
    return jsonb_build_object('action', 'moved', 'to', nx.id);
  end if;
  update public.appointments set status = 'done' where id = s.appointment_id;
  return jsonb_build_object('action', 'finished');
end $$;


--
-- Name: appt_sync_from_stages(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.appt_sync_from_stages() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
declare a uuid := coalesce(new.appointment_id, old.appointment_id);
begin
  update public.appointments p
     set starts_at = s.mn, ends_at = s.mx, box_id = c.box_id, master_id = c.master_id
    from (select min(starts_at) as mn, max(ends_at) as mx from public.appointment_stages where appointment_id = a) s,
         lateral (select box_id, master_id from public.appointment_stages where appointment_id = a
                   order by (status = 'done'), seq * case when status = 'done' then -1 else 1 end limit 1) c
   where p.id = a and s.mn is not null;
  return null;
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
-- Name: inventory_finish(bigint); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.inventory_finish(p_session bigint) RETURNS integer
    LANGUAGE plpgsql
    SET search_path TO 'public'
    AS $$
declare s inventory_sessions; n integer;
begin
  select * into s from inventory_sessions where id = p_session for update;
  if not found then raise exception 'Інвентаризацію не знайдено'; end if;
  if s.status <> 'open' then raise exception 'Інвентаризацію вже завершено'; end if;
  insert into stock_moves (material_id, kind, qty, unit_cost_uah, note, created_by)
  select l.material_id, 'adjust', l.actual_qty - l.book_qty, null,
         'Інвентаризація від ' || to_char(s.started_at at time zone 'Europe/Kiev', 'DD.MM.YYYY'), auth.uid()
    from inventory_lines l
   where l.session_id = p_session and l.actual_qty is not null and l.actual_qty <> l.book_qty;
  get diagnostics n = row_count;
  update inventory_sessions set status = 'done', finished_at = now() where id = p_session;
  return n;
end $$;


--
-- Name: inventory_start(text); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.inventory_start(p_note text DEFAULT NULL::text) RETURNS bigint
    LANGUAGE plpgsql
    SET search_path TO 'public'
    AS $$
declare sid bigint;
begin
  if exists (select 1 from inventory_sessions where status = 'open') then
    raise exception 'Є незавершена інвентаризація. Завершіть або скасуйте її.';
  end if;
  insert into inventory_sessions (note, created_by) values (nullif(btrim(p_note), ''), auth.uid()) returning id into sid;
  insert into inventory_lines (session_id, material_id, name, unit, category, book_qty, avg_cost_uah, color, sku, expires_at, pack_size, image_path)
  select sid, v.id, v.name, v.unit, v.category, v.balance, v.avg_cost, v.color, v.sku, v.expires_at, v.pack_size, v.image_path from v_stock v where v.active;
  return sid;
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
-- Name: appointment_stages; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.appointment_stages (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    appointment_id uuid NOT NULL,
    seq integer NOT NULL,
    kind text NOT NULL,
    box_id bigint,
    master_id bigint,
    starts_at timestamp with time zone NOT NULL,
    ends_at timestamp with time zone NOT NULL,
    status text DEFAULT 'planned'::text NOT NULL,
    started_at timestamp with time zone,
    finished_at timestamp with time zone,
    items text,
    CONSTRAINT appointment_stages_kind_check CHECK ((kind = ANY (ARRAY['wet'::text, 'dry'::text, 'outdoor'::text]))),
    CONSTRAINT appointment_stages_status_check CHECK ((status = ANY (ARRAY['planned'::text, 'in_progress'::text, 'done'::text]))),
    CONSTRAINT appointment_stages_time_chk CHECK ((ends_at > starts_at))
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
    created_at timestamp with time zone DEFAULT now() NOT NULL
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
    CONSTRAINT boxes_kind_check CHECK ((kind = ANY (ARRAY['wet'::text, 'dry'::text, 'outdoor'::text])))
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
    vin text,
    photo_path text,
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
    referred_by uuid,
    birth_md text,
    photo_path text,
    CONSTRAINT clients_birth_md_chk CHECK (((birth_md IS NULL) OR (birth_md ~ '^(0[1-9]|1[0-2])-(0[1-9]|[12][0-9]|3[01])$'::text)))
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
    lead_id uuid,
    avatar_url text,
    CONSTRAINT conversations_channel_check CHECK ((channel = ANY (ARRAY['telegram'::text, 'viber'::text, 'whatsapp'::text, 'instagram'::text])))
);


--
-- Name: equipment; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.equipment (
    id bigint NOT NULL,
    name text NOT NULL,
    inv_number text,
    serial_number text,
    category text,
    supplier text,
    purchased_at date,
    cost_uah numeric DEFAULT 0 NOT NULL,
    box_id bigint,
    master_id bigint,
    warranty_until date,
    status text DEFAULT 'active'::text NOT NULL,
    note text,
    created_by uuid,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    asset_kind text DEFAULT 'equipment'::text NOT NULL,
    CONSTRAINT equipment_asset_kind_check CHECK ((asset_kind = ANY (ARRAY['equipment'::text, 'machinery'::text, 'tmc'::text]))),
    CONSTRAINT equipment_cost_uah_check CHECK ((cost_uah >= (0)::numeric)),
    CONSTRAINT equipment_status_check CHECK ((status = ANY (ARRAY['active'::text, 'repair'::text, 'written_off'::text])))
);


--
-- Name: equipment_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.equipment ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.equipment_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: equipment_inventories; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.equipment_inventories (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    started_at timestamp with time zone DEFAULT now() NOT NULL,
    finished_at timestamp with time zone,
    status text DEFAULT 'open'::text NOT NULL,
    lines jsonb DEFAULT '[]'::jsonb NOT NULL,
    created_by uuid,
    asset_kind text DEFAULT 'equipment'::text NOT NULL,
    CONSTRAINT equipment_inventories_status_check CHECK ((status = ANY (ARRAY['open'::text, 'done'::text])))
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
-- Name: inventory_lines; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.inventory_lines (
    id bigint NOT NULL,
    session_id bigint NOT NULL,
    material_id bigint NOT NULL,
    name text NOT NULL,
    unit text NOT NULL,
    category text,
    book_qty numeric NOT NULL,
    avg_cost_uah numeric DEFAULT 0 NOT NULL,
    actual_qty numeric,
    color text,
    sku text,
    expires_at date,
    pack_size numeric,
    image_path text,
    CONSTRAINT inventory_lines_actual_qty_check CHECK (((actual_qty IS NULL) OR (actual_qty >= (0)::numeric)))
);


--
-- Name: inventory_lines_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.inventory_lines ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.inventory_lines_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: inventory_sessions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.inventory_sessions (
    id bigint NOT NULL,
    status text DEFAULT 'open'::text NOT NULL,
    note text,
    started_at timestamp with time zone DEFAULT now() NOT NULL,
    finished_at timestamp with time zone,
    created_by uuid,
    CONSTRAINT inventory_sessions_status_check CHECK ((status = ANY (ARRAY['open'::text, 'done'::text])))
);


--
-- Name: inventory_sessions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.inventory_sessions ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.inventory_sessions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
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
    birthday_bonus_uah numeric DEFAULT 0 NOT NULL,
    birthday_days_before integer DEFAULT 7 NOT NULL,
    birthday_valid_days integer DEFAULT 14,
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
    category text,
    color text,
    brand text,
    supplier text,
    sku text,
    expires_at date,
    pack_size numeric,
    image_path text,
    CONSTRAINT materials_pack_size_check CHECK (((pack_size IS NULL) OR (pack_size > (0)::numeric))),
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
-- Name: service_class_prices; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.service_class_prices (
    service_id bigint NOT NULL,
    car_class text NOT NULL,
    price_from numeric,
    work_minutes integer,
    duration_text text,
    CONSTRAINT service_class_prices_car_class_check CHECK ((car_class = ANY (ARRAY['Кросовер'::text, 'Позашляховик'::text]))),
    CONSTRAINT service_class_prices_price_from_check CHECK (((price_from IS NULL) OR (price_from >= (0)::numeric))),
    CONSTRAINT service_class_prices_work_minutes_check CHECK (((work_minutes IS NULL) OR (work_minutes >= 0)))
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
    box_kind text,
    after_gap_min integer DEFAULT 0 NOT NULL,
    variant text,
    image_path text,
    info_short text,
    info_includes text,
    info_price text,
    info_faq text,
    CONSTRAINT services_box_kind_check CHECK (((box_kind IS NULL) OR (box_kind = ANY (ARRAY['wet'::text, 'dry'::text, 'outdoor'::text])))),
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
    transfer_min integer DEFAULT 20 NOT NULL,
    class_coef_cross numeric DEFAULT 1 NOT NULL,
    class_coef_suv numeric DEFAULT 1 NOT NULL,
    CONSTRAINT settings_class_coef_check CHECK (((class_coef_cross > (0)::numeric) AND (class_coef_suv > (0)::numeric))),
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
-- Name: v_clients_table; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.v_clients_table WITH (security_invoker='true') AS
 SELECT c.id,
    c.name,
    c.phone,
    c.telegram,
    c.viber,
    c.email,
    c.source,
    c.utm_source,
    c.utm_medium,
    c.utm_campaign,
    c.consent_marketing,
    c.birth_md,
    c.referred_by,
    c.created_at,
    COALESCE(o.cnt, (0)::bigint) AS orders_count,
    COALESCE(o.sum, (0)::numeric) AS orders_sum,
    COALESCE(ca.cars, '[]'::jsonb) AS cars,
    n.text AS last_note,
    n.created_at AS last_note_at,
    c.photo_path
   FROM (((public.clients c
     LEFT JOIN ( SELECT orders.client_id,
            count(*) AS cnt,
            sum(COALESCE(orders.total_uah, (0)::numeric)) AS sum
           FROM public.orders
          WHERE (orders.status = 'delivered'::text)
          GROUP BY orders.client_id) o ON ((o.client_id = c.id)))
     LEFT JOIN ( SELECT x.client_id,
            jsonb_agg(jsonb_build_object('brand', x.brand, 'model', x.model, 'plate', x.plate, 'vin', x.vin, 'photo_path', x.photo_path) ORDER BY x.id) AS cars
           FROM public.cars x
          GROUP BY x.client_id) ca ON ((ca.client_id = c.id)))
     LEFT JOIN LATERAL ( SELECT t.text,
            t.created_at
           FROM public.timeline t
          WHERE ((t.client_id = c.id) AND (t.kind = 'note'::text))
          ORDER BY t.created_at DESC
         LIMIT 1) n ON (true));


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
    NULL::numeric AS avg_cost,
    NULL::text AS category,
    NULL::text AS color,
    NULL::text AS brand,
    NULL::text AS supplier,
    NULL::text AS sku,
    NULL::date AS expires_at,
    NULL::numeric AS pack_size,
    NULL::text AS image_path,
    NULL::timestamp with time zone AS last_move_at;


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
-- Name: appointment_stages appointment_stages_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.appointment_stages
    ADD CONSTRAINT appointment_stages_pkey PRIMARY KEY (id);


--
-- Name: appointment_stages appointment_stages_seq_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.appointment_stages
    ADD CONSTRAINT appointment_stages_seq_key UNIQUE (appointment_id, seq);


--
-- Name: appointments appointments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.appointments
    ADD CONSTRAINT appointments_pkey PRIMARY KEY (id);


--
-- Name: bonus_moves bonus_moves_kind_chk; Type: CHECK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE public.bonus_moves
    ADD CONSTRAINT bonus_moves_kind_chk CHECK ((kind = ANY (ARRAY['cashback'::text, 'referral'::text, 'redeem'::text, 'adjust'::text, 'birthday'::text]))) NOT VALID;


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
-- Name: cars cars_vin_chk; Type: CHECK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE public.cars
    ADD CONSTRAINT cars_vin_chk CHECK (((vin IS NULL) OR (vin ~ '^[A-HJ-NPR-Z0-9]{17}$'::text))) NOT VALID;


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
-- Name: equipment_inventories equipment_inventories_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.equipment_inventories
    ADD CONSTRAINT equipment_inventories_pkey PRIMARY KEY (id);


--
-- Name: equipment equipment_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.equipment
    ADD CONSTRAINT equipment_pkey PRIMARY KEY (id);


--
-- Name: integration_tokens integration_tokens_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.integration_tokens
    ADD CONSTRAINT integration_tokens_pkey PRIMARY KEY (channel);


--
-- Name: inventory_lines inventory_lines_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.inventory_lines
    ADD CONSTRAINT inventory_lines_pkey PRIMARY KEY (id);


--
-- Name: inventory_lines inventory_lines_session_id_material_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.inventory_lines
    ADD CONSTRAINT inventory_lines_session_id_material_id_key UNIQUE (session_id, material_id);


--
-- Name: inventory_sessions inventory_sessions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.inventory_sessions
    ADD CONSTRAINT inventory_sessions_pkey PRIMARY KEY (id);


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
-- Name: service_class_prices service_class_prices_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.service_class_prices
    ADD CONSTRAINT service_class_prices_pkey PRIMARY KEY (service_id, car_class);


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
-- Name: appt_stages_appt_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX appt_stages_appt_idx ON public.appointment_stages USING btree (appointment_id);


--
-- Name: appt_stages_box_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX appt_stages_box_idx ON public.appointment_stages USING btree (box_id);


--
-- Name: appt_stages_master_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX appt_stages_master_idx ON public.appointment_stages USING btree (master_id);


--
-- Name: appt_stages_starts_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX appt_stages_starts_idx ON public.appointment_stages USING btree (starts_at);


--
-- Name: cars_client_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX cars_client_idx ON public.cars USING btree (client_id);


--
-- Name: equipment_inv_number_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX equipment_inv_number_key ON public.equipment USING btree (inv_number) WHERE (inv_number IS NOT NULL);


--
-- Name: equipment_inventories_one_open; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX equipment_inventories_one_open ON public.equipment_inventories USING btree (asset_kind) WHERE (status = 'open'::text);


--
-- Name: inventory_one_open; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX inventory_one_open ON public.inventory_sessions USING btree ((true)) WHERE (status = 'open'::text);


--
-- Name: messages_conv_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX messages_conv_idx ON public.messages USING btree (conversation_id, created_at);


--
-- Name: orders_client_delivered_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX orders_client_delivered_idx ON public.orders USING btree (client_id) WHERE (status = 'delivered'::text);


--
-- Name: orders_public_token_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX orders_public_token_idx ON public.orders USING btree (public_token);


--
-- Name: timeline_client_note_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX timeline_client_note_idx ON public.timeline USING btree (client_id, created_at DESC) WHERE (kind = 'note'::text);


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
    COALESCE((sum((s.qty * s.unit_cost_uah)) FILTER (WHERE (s.kind = 'in'::text)) / NULLIF(sum(s.qty) FILTER (WHERE (s.kind = 'in'::text)), (0)::numeric)), (0)::numeric) AS avg_cost,
    m.category,
    m.color,
    m.brand,
    m.supplier,
    m.sku,
    m.expires_at,
    m.pack_size,
    m.image_path,
    max(s.created_at) AS last_move_at
   FROM (public.materials m
     LEFT JOIN public.stock_moves s ON ((s.material_id = m.id)))
  GROUP BY m.id;


--
-- Name: appointments appt_fill_end; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER appt_fill_end BEFORE INSERT OR UPDATE ON public.appointments FOR EACH ROW EXECUTE FUNCTION public.appt_fill_end();


--
-- Name: appointment_stages appt_sync_from_stages; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER appt_sync_from_stages AFTER INSERT OR DELETE OR UPDATE ON public.appointment_stages FOR EACH ROW EXECUTE FUNCTION public.appt_sync_from_stages();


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
-- Name: appointment_stages appointment_stages_appointment_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.appointment_stages
    ADD CONSTRAINT appointment_stages_appointment_id_fkey FOREIGN KEY (appointment_id) REFERENCES public.appointments(id) ON DELETE CASCADE;


--
-- Name: appointment_stages appointment_stages_box_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.appointment_stages
    ADD CONSTRAINT appointment_stages_box_id_fkey FOREIGN KEY (box_id) REFERENCES public.boxes(id) ON DELETE SET NULL;


--
-- Name: appointment_stages appointment_stages_master_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.appointment_stages
    ADD CONSTRAINT appointment_stages_master_id_fkey FOREIGN KEY (master_id) REFERENCES public.masters(id) ON DELETE SET NULL;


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
-- Name: conversations conversations_lead_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conversations
    ADD CONSTRAINT conversations_lead_id_fkey FOREIGN KEY (lead_id) REFERENCES public.leads(id) ON DELETE SET NULL;


--
-- Name: equipment equipment_box_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.equipment
    ADD CONSTRAINT equipment_box_id_fkey FOREIGN KEY (box_id) REFERENCES public.boxes(id) ON DELETE SET NULL;


--
-- Name: equipment equipment_master_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.equipment
    ADD CONSTRAINT equipment_master_id_fkey FOREIGN KEY (master_id) REFERENCES public.masters(id) ON DELETE SET NULL;


--
-- Name: inventory_lines inventory_lines_material_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.inventory_lines
    ADD CONSTRAINT inventory_lines_material_id_fkey FOREIGN KEY (material_id) REFERENCES public.materials(id) ON DELETE CASCADE;


--
-- Name: inventory_lines inventory_lines_session_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.inventory_lines
    ADD CONSTRAINT inventory_lines_session_id_fkey FOREIGN KEY (session_id) REFERENCES public.inventory_sessions(id) ON DELETE CASCADE;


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
-- Name: service_class_prices service_class_prices_service_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.service_class_prices
    ADD CONSTRAINT service_class_prices_service_id_fkey FOREIGN KEY (service_id) REFERENCES public.services(id) ON DELETE CASCADE;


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
-- Name: appointment_stages; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.appointment_stages ENABLE ROW LEVEL SECURITY;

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
-- Name: equipment; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.equipment ENABLE ROW LEVEL SECURITY;

--
-- Name: equipment_inventories; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.equipment_inventories ENABLE ROW LEVEL SECURITY;

--
-- Name: equipment_inventories equipment_inventories_staff; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY equipment_inventories_staff ON public.equipment_inventories TO authenticated USING ((EXISTS ( SELECT 1
   FROM public.staff s
  WHERE (s.user_id = auth.uid())))) WITH CHECK ((EXISTS ( SELECT 1
   FROM public.staff s
  WHERE (s.user_id = auth.uid()))));


--
-- Name: integration_tokens; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.integration_tokens ENABLE ROW LEVEL SECURITY;

--
-- Name: inventory_lines; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.inventory_lines ENABLE ROW LEVEL SECURITY;

--
-- Name: inventory_sessions; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.inventory_sessions ENABLE ROW LEVEL SECURITY;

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
-- Name: service_class_prices; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.service_class_prices ENABLE ROW LEVEL SECURITY;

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
-- Name: appointment_stages лише команда; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "лише команда" ON public.appointment_stages TO authenticated USING (public.is_staff()) WITH CHECK (public.is_staff());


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
-- Name: equipment лише команда; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "лише команда" ON public.equipment TO authenticated USING (public.is_staff()) WITH CHECK (public.is_staff());


--
-- Name: inventory_lines лише команда; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "лише команда" ON public.inventory_lines TO authenticated USING (public.is_staff()) WITH CHECK (public.is_staff());


--
-- Name: inventory_sessions лише команда; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "лише команда" ON public.inventory_sessions TO authenticated USING (public.is_staff()) WITH CHECK (public.is_staff());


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
-- Name: service_class_prices лише команда; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "лише команда" ON public.service_class_prices TO authenticated USING (public.is_staff()) WITH CHECK (public.is_staff());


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

\unrestrict XZsrhTlfOeXSCUXFRsdVmDK93pGjQivvnvNlbKleKqAapaonX9GQQgooSVWpkqs

