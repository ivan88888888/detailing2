-- clients_table.sql — розділ «Клієнти» (таблиця): день народження, тип бонусу birthday, агрегати.
-- Виконати в Supabase → SQL Editor. Скрипт можна запускати повторно.

-- 1) День народження: лише місяць і день, формат 'MM-DD' (рік не зберігаємо — мінімум персональних даних)
alter table public.clients add column if not exists birth_md text;
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'clients_birth_md_chk') then
    alter table public.clients add constraint clients_birth_md_chk
      check (birth_md is null or birth_md ~ '^(0[1-9]|1[0-2])-(0[1-9]|[12][0-9]|3[01])$');
  end if;
end $$;

-- 2) Дозволити тип бонусу 'birthday' (знижка/бонус на день народження)
do $$
declare c record;
begin
  if to_regclass('public.bonus_moves') is null then
    raise notice 'bonus_moves не знайдено — спершу loyalty.sql'; return;
  end if;
  if exists (select 1 from information_schema.columns
             where table_schema = 'public' and table_name = 'bonus_moves' and column_name = 'kind'
               and data_type in ('text', 'character varying')) then
    for c in select conname from pg_constraint
             where conrelid = 'public.bonus_moves'::regclass and contype = 'c' and pg_get_constraintdef(oid) ilike '%kind%'
    loop execute format('alter table public.bonus_moves drop constraint %I', c.conname); end loop;
    alter table public.bonus_moves add constraint bonus_moves_kind_chk
      check (kind in ('cashback', 'referral', 'redeem', 'adjust', 'birthday')) not valid;
  else
    raise notice 'bonus_moves.kind — enum: виконайте alter type <назва_enum> add value ''birthday'';';
  end if;
end $$;

-- 3) Індекси під агрегати
create index if not exists orders_client_delivered_idx on public.orders (client_id) where status = 'delivered';
create index if not exists timeline_client_note_idx on public.timeline (client_id, created_at desc) where kind = 'note';
create index if not exists cars_client_idx on public.cars (client_id);

-- 4) Одне view для таблиці. security_invoker = діють RLS-політики того, хто робить запит.
--    Замовлення рахуємо лише status = 'delivered' і за total_uah — так само, як в Аналітиці.
create or replace view public.v_clients_table with (security_invoker = true) as
select c.id, c.name, c.phone, c.telegram, c.viber, c.email, c.source,
       c.utm_source, c.utm_medium, c.utm_campaign,
       c.consent_marketing, c.birth_md, c.referred_by, c.created_at,
       coalesce(o.cnt, 0)  as orders_count,
       coalesce(o.sum, 0)  as orders_sum,
       coalesce(ca.cars, '[]'::jsonb) as cars,
       n.text as last_note, n.created_at as last_note_at
from public.clients c
left join (select client_id, count(*) as cnt, sum(coalesce(total_uah, 0)) as sum
           from public.orders where status = 'delivered' group by client_id) o on o.client_id = c.id
left join (select x.client_id,
                  jsonb_agg(jsonb_build_object('brand', x.brand, 'model', x.model, 'plate', x.plate) order by x.id) as cars
           from public.cars x group by x.client_id) ca on ca.client_id = c.id
left join lateral (select t.text, t.created_at from public.timeline t
                    where t.client_id = c.id and t.kind = 'note' order by t.created_at desc limit 1) n on true;

grant select on public.v_clients_table to authenticated;
