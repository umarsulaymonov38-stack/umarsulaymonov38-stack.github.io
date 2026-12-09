-- =====================================================================================
-- Yurt School: 27-yangilanish — O'qituvchilar va ota-onalar profilini vaqtincha to'xtatish
--  Bosh admin «Platformani to'xtatish» bo'limida BITTA TUGMA bilan o'qituvchilar va/yoki ota-onalar
--  profilini to'xtatadi va BITTA TUGMA bilan qayta ishga tushiradi (ixtiyoriy: ma'lum vaqtgacha).
--  To'xtatilganda:
--   • ilovada «Platforma vaqtincha to'xtatilgan» oynasi chiqadi (adminning xabari bilan), boshqa hech narsa ochilmaydi;
--   • server ham (har bir so'rovda) ularga ma'lumot bermaydi va hech narsa yozdirmaydi;
--   • bosh admin, yordamchi admin, buxgalter va kuzatuvchi ishlashda davom etadi;
--   • hech qanday ma'lumot o'chmaydi — qayta ishga tushirilgach hammasi avvalgidek.
-- yurt-school → SQL Editor → hammasini nusxalab → Run. Qayta ishga tushirish xavfsiz.
-- =====================================================================================

-- ---------- 1) Holat (bitta qator) ----------
create table if not exists public.platform_pause (
  id         int primary key default 1 check (id = 1),
  teachers   boolean not null default false,       -- o'qituvchilar to'xtatilgan
  parents    boolean not null default false,       -- ota-onalar to'xtatilgan
  msg        text,                                 -- ularga ko'rsatiladigan xabar
  until_at   timestamptz,                          -- shu vaqtda o'zi qayta yoqiladi (bo'sh — qo'lda yoqilguncha)
  updated_at timestamptz not null default now(),
  updated_by text
);
insert into public.platform_pause (id) values (1) on conflict do nothing;
alter table public.platform_pause enable row level security;   -- to'g'ridan-to'g'ri o'qish/yozish yo'q, faqat funksiyalar orqali
revoke all on public.platform_pause from anon, authenticated;

-- ---------- 2) Joriy foydalanuvchi to'xtatilganmi ----------
create or replace function public.yk_paused() returns boolean
language sql stable security definer set search_path = public as $$
  select coalesce((
    select (pr.role = 'teacher' and pp.teachers and not (coalesce(pr.admin2, false) or coalesce(pr.obs, false) or coalesce(pr.bux, false)))
        or (pr.role = 'parent' and pp.parents)
      from public.platform_pause pp, public.profiles pr
     where pp.id = 1 and pr.id = auth.uid()
       and (pp.teachers or pp.parents) and (pp.until_at is null or now() < pp.until_at)), false)
$$;
revoke all on function public.yk_paused() from public, anon;
grant execute on function public.yk_paused() to authenticated;

-- ---------- 3) Holatni o'qish (ilova har kirishda va har daqiqada tekshiradi) ----------
create or replace function public.pause_status() returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
           'teachers', pp.teachers and act, 'parents', pp.parents and act,
           'msg', pp.msg, 'until', pp.until_at, 'at', pp.updated_at,
           'by', case when public.yk_role() = 'admin' then pp.updated_by end,
           'me', public.yk_paused())
    from public.platform_pause pp,
         lateral (select (pp.until_at is null or now() < pp.until_at) as act) a
   where pp.id = 1
$$;
revoke all on function public.pause_status() from public;
grant execute on function public.pause_status() to anon, authenticated;

-- ---------- 4) To'xtatish / qayta ishga tushirish — faqat bosh admin ----------
create or replace function public.pause_set(p_teachers boolean, p_parents boolean, p_msg text default null, p_until timestamptz default null)
returns jsonb language plpgsql security definer set search_path = public as $$
begin
  if public.yk_role() is distinct from 'admin' then
    raise exception 'Faqat bosh admin' using errcode = '42501';
  end if;
  update public.platform_pause
     set teachers = coalesce(p_teachers, false), parents = coalesce(p_parents, false),
         msg = nullif(btrim(coalesce(p_msg, '')), ''),
         until_at = case when coalesce(p_teachers, false) or coalesce(p_parents, false) then p_until end,
         updated_at = now(),
         updated_by = (select coalesce(nullif(btrim(full_name), ''), 'Admin') from public.profiles where id = auth.uid())
   where id = 1;
  return public.pause_status();
end $$;
revoke all on function public.pause_set(boolean, boolean, text, timestamptz) from public, anon;
grant execute on function public.pause_set(boolean, boolean, text, timestamptz) to authenticated;

-- ---------- 5) Server himoyasi: har bir API so'rovidan oldin tekshiruv ----------
-- To'xtatilgan o'qituvchi/ota-onaning barcha so'rovlari (jadvallar va funksiyalar) rad etiladi;
-- faqat holatni o'qish (pause_status) ruxsat. Tekshiruvda kutilmagan xato bo'lsa — so'rov o'tkaziladi
-- (platforma hech qachon o'zi «qulflanib» qolmaydi).
create or replace function public.yk_pre_request() returns void
language plpgsql stable security definer set search_path = public as $$
declare stop boolean := false;
begin
  begin
    if exists (select 1 from public.platform_pause where id = 1 and (teachers or parents)
                 and (until_at is null or now() < until_at))
       and coalesce(current_setting('request.path', true), '') not in ('/rpc/pause_status', '/rest/v1/rpc/pause_status') then
      stop := public.yk_paused();
    end if;
  exception when others then
    stop := false;
  end;
  if stop then
    raise exception 'PLATFORMA_TOXTATILGAN' using errcode = '42501',
      hint = 'Platforma vaqtincha to''xtatilgan. Admin qayta ishga tushirgach, ilova o''zi ochiladi.';
  end if;
end $$;
revoke all on function public.yk_pre_request() from public;
grant execute on function public.yk_pre_request() to anon, authenticated;

do $$
declare cur text;
begin
  select split_part(c, '=', 2) into cur
    from pg_roles r, unnest(coalesce(r.rolconfig, '{}')) c
   where r.rolname = 'authenticator' and c like 'pgrst.db_pre_request=%';
  if cur is not null and cur not in ('public.yk_pre_request', 'yk_pre_request') then
    raise notice 'Diqqat: avvaldan boshqa pre-request funksiyasi bor (%), u almashtirilmadi', cur;
  else
    execute 'alter role authenticator set pgrst.db_pre_request = ''public.yk_pre_request''';
  end if;
exception when others then
  raise notice 'Server himoyasini yoqib bo''lmadi (%): ilovadagi to''xtatish baribir ishlaydi', sqlerrm;
end $$;

notify pgrst, 'reload config';
notify pgrst, 'reload schema';

-- Natija
select case when pp.teachers or pp.parents then '⏸ To''xtatilgan' else '▶️ Ishlayapti' end as "Platforma",
       case when exists (select 1 from pg_roles r, unnest(coalesce(r.rolconfig, '{}')) c
                          where r.rolname = 'authenticator' and c = 'pgrst.db_pre_request=public.yk_pre_request')
            then '✅ yoqilgan' else '⚠️ yoqilmadi (faqat ilovada)' end as "Server himoyasi"
  from public.platform_pause pp where pp.id = 1;
