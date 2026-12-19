-- Склад: поля матеріалів (категорія, колір, бренд, постачальник, артикул, термін, упаковка, фото),
-- інвентаризація, облік обладнання.
-- Виконати один раз у Supabase -> SQL Editor ДО оновлення crm_index.html.
-- Скрипт можна запускати повторно: існуючі дані не змінюються і не видаляються.

begin;

-- 1. Додаткові поля матеріалу (усі необов'язкові) і оновлений v_stock.
--    К-сть (упаковок) = Залишок / pack_size; якщо pack_size не задано, К-сть у таблиці не показується.
alter table public.materials
  add column if not exists category   text,
  add column if not exists color      text,
  add column if not exists brand      text,
  add column if not exists supplier   text,
  add column if not exists sku        text,
  add column if not exists expires_at date,
  add column if not exists pack_size  numeric check (pack_size is null or pack_size > 0),
  add column if not exists image_path text;

--    Нові колонки додаються лише в кінець, наявні колонки в'ю не змінюються.
create or replace view public.v_stock with (security_invoker = true) as
 select m.id,
        m.name,
        m.unit,
        m.min_stock,
        m.active,
        coalesce(sum(s.qty), 0::numeric) as balance,
        coalesce(sum(s.qty * s.unit_cost_uah) filter (where s.kind = 'in')
                 / nullif(sum(s.qty) filter (where s.kind = 'in'), 0::numeric), 0::numeric) as avg_cost,
        m.category,
        m.color,
        m.brand,
        m.supplier,
        m.sku,
        m.expires_at,
        m.pack_size,
        m.image_path,
        max(s.created_at) as last_move_at
   from public.materials m
   left join public.stock_moves s on s.material_id = m.id
  group by m.id;

--    Фото матеріалів: приватний бакет, доступ лише команді.
insert into storage.buckets (id, name, public) values ('material-images', 'material-images', false)
on conflict (id) do nothing;
drop policy if exists "material images staff" on storage.objects;
create policy "material images staff" on storage.objects for all to authenticated
  using (bucket_id = 'material-images' and public.is_staff())
  with check (bucket_id = 'material-images' and public.is_staff());

-- 2. Обладнання (окремо від матеріалів: має інвентарний номер і живе роками).
create table if not exists public.equipment (
  id             bigint generated always as identity primary key,
  name           text not null,
  inv_number     text,
  serial_number  text,
  category       text,
  supplier       text,
  purchased_at   date,
  cost_uah       numeric not null default 0 check (cost_uah >= 0),
  box_id         bigint references public.boxes(id) on delete set null,
  master_id      bigint references public.masters(id) on delete set null,
  warranty_until date,
  status         text not null default 'active' check (status in ('active', 'repair', 'written_off')),
  note           text,
  created_by     uuid,
  created_at     timestamptz not null default now()
);
create unique index if not exists equipment_inv_number_key on public.equipment (inv_number) where inv_number is not null;

-- 3. Інвентаризація: сесія + знімок залишків на момент старту.
create table if not exists public.inventory_sessions (
  id          bigint generated always as identity primary key,
  status      text not null default 'open' check (status in ('open', 'done')),
  note        text,
  started_at  timestamptz not null default now(),
  finished_at timestamptz,
  created_by  uuid
);
-- Не більше однієї відкритої інвентаризації одночасно.
create unique index if not exists inventory_one_open on public.inventory_sessions ((true)) where status = 'open';

create table if not exists public.inventory_lines (
  id           bigint generated always as identity primary key,
  session_id   bigint not null references public.inventory_sessions(id) on delete cascade,
  material_id  bigint not null references public.materials(id) on delete cascade,
  name         text not null,
  unit         text not null,
  category     text,
  book_qty     numeric not null,
  avg_cost_uah numeric not null default 0,
  actual_qty   numeric check (actual_qty is null or actual_qty >= 0),
  unique (session_id, material_id)
);
-- Знімок також зберігає поля, що показуються в аркуші інвентаризації.
alter table public.inventory_lines
  add column if not exists color      text,
  add column if not exists sku        text,
  add column if not exists expires_at date,
  add column if not exists pack_size  numeric,
  add column if not exists image_path text;

-- 4. Доступ: як в усіх інших таблицях, тільки команда.
alter table public.equipment          enable row level security;
alter table public.inventory_sessions enable row level security;
alter table public.inventory_lines    enable row level security;

drop policy if exists "лише команда" on public.equipment;
create policy "лише команда" on public.equipment          to authenticated using (public.is_staff()) with check (public.is_staff());
drop policy if exists "лише команда" on public.inventory_sessions;
create policy "лише команда" on public.inventory_sessions to authenticated using (public.is_staff()) with check (public.is_staff());
drop policy if exists "лише команда" on public.inventory_lines;
create policy "лише команда" on public.inventory_lines    to authenticated using (public.is_staff()) with check (public.is_staff());

-- Явні права на нові таблиці (безпечно повторювати; потрібні, якщо проєкт не видає їх автоматично).
grant select, insert, update, delete on public.equipment, public.inventory_sessions, public.inventory_lines to authenticated;

-- 5. Старт інвентаризації: атомарно робить знімок поточних залишків активних матеріалів.
create or replace function public.inventory_start(p_note text default null)
returns bigint
language plpgsql
set search_path = public
as $$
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

-- 6. Завершення: одним кроком створює корекції в stock_moves (факт мінус залишок на момент старту)
--    для порахованих позицій з розбіжністю, і закриває сесію. Непораховані позиції не чіпає.
create or replace function public.inventory_finish(p_session bigint)
returns integer
language plpgsql
set search_path = public
as $$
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

revoke all on function public.inventory_start(text) from public, anon;
revoke all on function public.inventory_finish(bigint) from public, anon;
grant execute on function public.inventory_start(text) to authenticated;
grant execute on function public.inventory_finish(bigint) to authenticated;

commit;
