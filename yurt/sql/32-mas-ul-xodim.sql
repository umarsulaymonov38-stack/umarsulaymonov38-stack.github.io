-- Yurt School · 32: «Davomat mas'uli» xodimini biriktirish (Yuksalishdagidek) + yangi uzoq kelmaganlar haqida avtomatik bildirishnoma.
--   1) Uzoq kelmaganlar jadvalining ostida bosh admin xodim biriktiradi: ism, telefon, parol → profil ochiladi.
--      Xodim faqat «Uzoq kelmaganlar» sahifasini ko'radi. «Faol» tugmasi bilan profilni o'chirib/yoqib turish, parolni almashtirish mumkin.
--   2) Har kuni 10:30 (Toshkent, dushanba–shanba) faol xodimning telefoniga xabar: yangi uzoq kelmagan o'quvchilar va hali
--      qo'ng'iroq qilinmaganlar soni. Bir o'quvchi uchun «yangi» xabar faqat bir marta yuboriladi.
--      Xodim o'z sahifasida «Bildirishnomani yoqish» tugmasini bir marta bosgan bo'lishi kerak.
-- Supabase → SQL Editor: Ctrl+A, Delete → to'liq nusxalab qo'ying → Run. Avval 31 ishga tushgan bo'lsin. Qayta ishga tushirish xavfsiz.

-- ---------- 1) Profilni o'chirib/yoqib turish ----------
alter table public.profiles add column if not exists dav_active boolean not null default true;

create or replace function public.yk_perms_guard() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if current_user in ('postgres', 'supabase_admin', 'service_role') or public.yk_role() = 'admin' then return new; end if;
  new.perms := old.perms; new.admin2 := old.admin2; new.obs := old.obs; new.bux := old.bux; new.dav := old.dav; new.dav_active := old.dav_active; new.role := old.role;
  return new;
end $$;

-- O'chirilgan (faol emas) xodim hech narsani ko'ra olmaydi
create or replace function public.yk_dav() returns boolean
language sql stable security definer set search_path = public as $$
  select coalesce((select p.dav and p.dav_active from public.profiles p where p.id = auth.uid() and p.role = 'teacher'), false)
$$;
revoke all on function public.yk_dav() from public, anon;
grant execute on function public.yk_dav() to authenticated;

-- ---------- 2) Bosh admin: xodimlarni boshqarish ----------
create or replace function public.dav_staff_list() returns jsonb
language plpgsql stable security definer set search_path = public, auth as $$
begin
  if public.yk_role() is distinct from 'admin' then raise exception 'Faqat bosh admin' using errcode = '42501'; end if;
  return coalesce((select jsonb_agg(jsonb_build_object('user_id', p.id, 'name', p.full_name, 'phone', p.phone, 'active', p.dav_active,
            'last_sign_in', u.last_sign_in_at, 'calls', (select count(*) from public.absence_calls c where c.called_by = p.id)) order by p.full_name)
          from public.profiles p left join auth.users u on u.id = p.id where p.role = 'teacher' and p.dav), '[]'::jsonb);
end $$;
revoke all on function public.dav_staff_list() from public, anon;
grant execute on function public.dav_staff_list() to authenticated;

create or replace function public.dav_staff_add(p_user uuid, p_name text, p_phone text) returns void
language plpgsql security definer set search_path = public, auth as $$
begin
  if public.yk_role() is distinct from 'admin' then raise exception 'Faqat bosh admin' using errcode = '42501'; end if;
  if not exists (select 1 from auth.users where id = p_user) then raise exception 'Akkaunt topilmadi'; end if;
  if exists (select 1 from public.profiles where id = p_user and role = 'admin') then raise exception 'Bu akkauntni xodim qilib bo''lmaydi'; end if;
  insert into public.profiles (id, role, full_name, phone) values (p_user, 'teacher', nullif(btrim(p_name), ''), p_phone)
  on conflict (id) do update set role = 'teacher', full_name = excluded.full_name, phone = excluded.phone;
  update public.profiles set dav = true, dav_active = true, bux = false, obs = false, admin2 = false, perms = '{}' where id = p_user;
  delete from public.teacher_classes where user_id = p_user;
end $$;
revoke all on function public.dav_staff_add(uuid, text, text) from public, anon;
grant execute on function public.dav_staff_add(uuid, text, text) to authenticated;

create or replace function public.dav_staff_set(p_user uuid, p_active boolean) returns void
language plpgsql security definer set search_path = public as $$
begin
  if public.yk_role() is distinct from 'admin' then raise exception 'Faqat bosh admin' using errcode = '42501'; end if;
  update public.profiles set dav_active = coalesce(p_active, true) where id = p_user and dav;
  if not found then raise exception 'Xodim topilmadi'; end if;
end $$;
revoke all on function public.dav_staff_set(uuid, boolean) from public, anon;
grant execute on function public.dav_staff_set(uuid, boolean) to authenticated;

-- ---------- 3) Uzoq kelmaganlar: ichki ro'yxat (ruxsatsiz, faqat server uchun) va ochiq funksiya ----------
create or replace function public.yk_long_rows(p_min int default 3)
returns table (class_id bigint, class_name text, student_id uuid, full_name text, phone text,
               days int, excused_days int, since date, last_present date, last_day date,
               calls int, last_call_at timestamptz, last_call_by text, last_call_result text, last_call_note text)
language plpgsql stable security definer set search_path = public as $$
#variable_conflict use_column
declare t date := (now() at time zone 'Asia/Tashkent')::date;
begin
  return query
  with st as (
    select s.id, s.class_id::bigint as cid, s.full_name::text as nm, s.slot, c.name::text as cname
      from public.students s join public.classes c on c.id = s.class_id
     where c.kind = 'sinf' and coalesce(c.grp, '') = '' and coalesce(c.subject, '') = ''
       and coalesce(btrim(s.full_name), '') <> ''),
  ds as (  -- oxirgi 120 kundagi davomat
    select d.student_id, d.day, d.att, d.excused from public.daily_scores d
     where d.day between t - 120 and t and d.att is not null and d.student_id in (select id from st)),
  cd as (  -- sinfning maktab kunlari (davomat belgilangan kunlar), yangisidan eskisiga
    select x.cid, x.day, row_number() over (partition by x.cid order by x.day desc) as k
      from (select distinct st.cid, ds.day from ds join st on st.id = ds.student_id) x),
  sd as (
    select st.id, cd.cid, cd.day, cd.k, ds.att, coalesce(ds.excused, false) as exc
      from st join cd on cd.cid = st.cid
      left join ds on ds.student_id = st.id and ds.day = cd.day),
  agg as (  -- oxirgi «keldi» belgisidan keyingi «kelmadi» kunlari; belgilanmagan kun hisobga olinmaydi (zanjirni ham uzmaydi)
    select sd.id,
           max(sd.day) filter (where sd.att = 1) as lp,
           max(sd.day) as ld,
           min(sd.k) filter (where sd.att is not null) as mk
      from sd group by sd.id),
  res as (
    select a.id, a.lp, a.ld, x.n, x.since, x.ex
      from agg a
      cross join lateral (
        select count(*)::int as n, min(sd.day) as since, (count(*) filter (where sd.exc))::int as ex
          from sd where sd.id = a.id and sd.att = 0 and (a.lp is null or sd.day > a.lp)) x
     where a.mk <= 3  -- oxirgi belgisi yaqinda qo'yilgan (sinfning oxirgi 3 maktab kunidan birida) — ketib qolganlar chiqmaydi
       and x.n >= greatest(coalesce(p_min, 3), 1))
  select st.cid, st.cname, st.id, st.nm, nullif(btrim(sp.parent_phone), '')::text,
         r.n, r.ex, r.since, r.lp, r.ld,
         (select count(*) from public.absence_calls ac where ac.student_id = st.id
             and ac.called_at >= (r.since::timestamp at time zone 'Asia/Tashkent'))::int,
         lc.called_at, lc.by_name, lc.result, lc.note
    from res r join st on st.id = r.id
    left join public.student_private sp on sp.student_id = st.id
    left join lateral (
      select ac.called_at, p.full_name::text as by_name, ac.result, ac.note
        from public.absence_calls ac left join public.profiles p on p.id = ac.called_by
       where ac.student_id = st.id and ac.called_at >= (r.since::timestamp at time zone 'Asia/Tashkent')
       order by ac.called_at desc limit 1) lc on true
   order by r.n desc, st.cname, st.slot;
end $$;
revoke all on function public.yk_long_rows(int) from public, anon, authenticated;

create or replace function public.long_absent(p_min int default 3)
returns table (class_id bigint, class_name text, student_id uuid, full_name text, phone text,
               days int, excused_days int, since date, last_present date, last_day date,
               calls int, last_call_at timestamptz, last_call_by text, last_call_result text, last_call_note text)
language plpgsql stable security definer set search_path = public as $$
begin
  if not public.yk_abs_read() then raise exception 'Ruxsat yo''q' using errcode = '42501'; end if;
  return query select * from public.yk_long_rows(p_min);
end $$;
revoke all on function public.long_absent(int) from public, anon;
grant execute on function public.long_absent(int) to authenticated;

-- ---------- 4) Har kuni 10:30: faol xodimga bildirishnoma ----------
create table if not exists public.absence_notified (student_id uuid not null, since date not null, at timestamptz not null default now(), primary key (student_id, since));
alter table public.absence_notified enable row level security;
revoke all on public.absence_notified from public, anon, authenticated;

create or replace function public.yk_dav_notify() returns int
language plpgsql security definer set search_path = public as $$
declare t date := (now() at time zone 'Asia/Tashkent')::date; nn int; nu int; lst text; n int := 0;
begin
  if extract(isodow from t) = 7 then return 0; end if;
  if not exists (select 1 from public.profiles s where s.role = 'teacher' and s.dav and s.dav_active
                   and exists (select 1 from public.push_subs x where x.user_id = s.id)) then return 0; end if;
  drop table if exists _dav_rows;
  create temp table _dav_rows on commit drop as select * from public.yk_long_rows(3);
  select count(*) filter (where not exists (select 1 from public.absence_notified a where a.student_id = r.student_id and a.since = r.since)),
         count(*) filter (where r.calls = 0) into nn, nu from _dav_rows r;
  if nu = 0 then return 0; end if;
  select string_agg(x.full_name || ' (' || x.class_name || ', ' || x.days || ' kun)', '; ') into lst
    from (select * from _dav_rows r where r.calls = 0
           order by (not exists (select 1 from public.absence_notified a where a.student_id = r.student_id and a.since = r.since)), r.days desc limit 8) x;
  insert into public.push_queue (user_id, kind, student_id, title, body, day)
  select s.id, 'tk', 'dav:' || t, '📞 Uzoq kelmagan o''quvchilar',
         case when nn > 0 then 'Yangi: ' || nn || ' ta o''quvchi 3 kun va undan ko''p kelmayapti. ' else '' end
         || 'Qo''ng''iroq qilinmagan: ' || nu || ' ta. ' || lst || case when nu > 8 then ' …' else '' end, t
    from public.profiles s
   where s.role = 'teacher' and s.dav and s.dav_active and exists (select 1 from public.push_subs x where x.user_id = s.id)
  on conflict do nothing;
  get diagnostics n = row_count;
  insert into public.absence_notified (student_id, since) select r.student_id, r.since from _dav_rows r on conflict do nothing;
  return n;
end $$;
revoke all on function public.yk_dav_notify() from public, anon, authenticated;

do $$ begin perform cron.unschedule('yk-dav-bildirish'); exception when others then null; end $$;
do $$ begin
  perform cron.schedule('yk-dav-bildirish', '30 5 * * 1-6', 'select public.yk_dav_notify()');
exception when others then raise notice 'pg_cron topilmadi — jadval qo''yilmadi: %', sqlerrm;
end $$;

notify pgrst, 'reload schema';
select 'Davomat mas''uli biriktirish tayyor' as natija,
       (select count(*) from public.profiles where dav) as "xodimlar",
       (select schedule from cron.job where jobname = 'yk-dav-bildirish') as "bildirishnoma jadvali (UTC, 10:30 Toshkent)";
