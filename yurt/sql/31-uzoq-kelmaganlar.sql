-- Yurt School · 31: UZOQ KELMAGANLAR — ketma-ket 3 kun va undan ko'p kelmagan o'quvchilar + «Davomat mas'uli» xodimi.
--   1) long_absent(min_kun): asosiy sinflar bo'yicha har bir o'quvchining HOZIRGI ketma-ket kelmagan kunlari
--      (oxirgi marta «keldi» belgilangan kundan keyingi «kelmadi» kunlari; davomat belgilanmagan kun hisobga olinmaydi;
--      sababli kunlar ham hisoblanadi va alohida ko'rsatiladi).
--      Sinf, F.I.Sh, ota-ona telefoni, nechanchi kundan beri, oxirgi kelgan kuni, oxirgi qo'ng'iroq natijasi.
--   2) Qo'ng'iroqlar jurnali: mas'ul xodim qo'ng'iroq qilgach natija va izohni yozadi (abs_call), tarix — abs_calls.
--   3) Yangi xodim turi «Davomat mas'uli» (profiles.dav): kirganda faqat shu sahifani ko'radi.
--      Bosh admin uni «Xodimlar va ruxsatlar» bo'limida qo'shadi (telefon + parol).
--   Ko'rish: bosh admin, yordamchi admin, kuzatuvchi, davomat mas'uli. Qo'ng'iroq yozish: bosh admin, yordamchi admin, davomat mas'uli.
-- Supabase → SQL Editor: Ctrl+A, Delete → to'liq nusxalab qo'ying → Run. Avval 16 va 19 ishga tushgan bo'lsin. Qayta ishga tushirish xavfsiz.

-- ---------- 1) «Davomat mas'uli» belgisi ----------
alter table public.profiles add column if not exists dav boolean not null default false;

-- Hech kim o'z belgisini o'zi o'zgartira olmasin (19 dagi himoya + dav)
create or replace function public.yk_perms_guard() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if current_user in ('postgres', 'supabase_admin', 'service_role') or public.yk_role() = 'admin' then return new; end if;
  new.perms := old.perms; new.admin2 := old.admin2; new.obs := old.obs; new.bux := old.bux; new.dav := old.dav; new.role := old.role;
  return new;
end $$;

create or replace function public.yk_dav() returns boolean
language sql stable security definer set search_path = public as $$
  select coalesce((select p.dav from public.profiles p where p.id = auth.uid() and p.role = 'teacher'), false)
$$;
revoke all on function public.yk_dav() from public, anon;
grant execute on function public.yk_dav() to authenticated;

-- Ko'rish va yozish huquqi (har bir qism coalesce bilan: profili yo'q foydalanuvchida NULL → rad etiladi)
create or replace function public.yk_abs_read() returns boolean
language sql stable security definer set search_path = public as $$
  select coalesce(public.yk_role() = 'admin', false) or coalesce(public.yk_admin2(), false) or coalesce(public.yk_dav(), false)
$$;
create or replace function public.yk_abs_write() returns boolean
language sql stable security definer set search_path = public as $$
  select coalesce(public.yk_role() = 'admin', false) or coalesce(public.yk_dav(), false)
      or coalesce((select p.admin2 and not p.obs from public.profiles p where p.id = auth.uid() and p.role = 'teacher'), false)
$$;
revoke all on function public.yk_abs_read() from public, anon, authenticated;
revoke all on function public.yk_abs_write() from public, anon, authenticated;

-- Xodimlar ro'yxati: yangi tur 'dav'
create or replace function public.staff_list()
returns table (id uuid, full_name text, phone text, kind text, perms text[], last_sign_in timestamptz,
               created_at timestamptz, classes int)
language plpgsql stable security definer set search_path = public as $$
#variable_conflict use_column
begin
  if public.yk_role() is distinct from 'admin' then raise exception 'Faqat bosh admin' using errcode = '42501'; end if;
  return query
  select p.id, p.full_name::text, p.phone::text,
         case when p.bux then 'bux' when p.admin2 then 'admin2' when p.obs then 'obs' when p.dav then 'dav' else '' end,
         coalesce(p.perms, '{}'), u.last_sign_in_at, u.created_at,
         (select count(*) from public.teacher_classes t where t.user_id = p.id)::int
    from public.profiles p left join auth.users u on u.id = p.id
   where p.role = 'teacher'
   order by (p.bux or p.admin2 or p.obs or p.dav) desc, p.full_name;
end $$;
revoke all on function public.staff_list() from public, anon;
grant execute on function public.staff_list() to authenticated;

-- Turini belgilash. p_kind: '' (oddiy o'qituvchi), 'bux', 'obs', 'admin2', 'dav'
create or replace function public.set_staff(p_id uuid, p_kind text, p_perms text[]) returns void
language plpgsql security definer set search_path = public as $$
declare k text := coalesce(p_kind, ''); ps text[];
begin
  if public.yk_role() is distinct from 'admin' then raise exception 'Faqat bosh admin' using errcode = '42501'; end if;
  if k not in ('', 'bux', 'obs', 'admin2', 'dav') then raise exception 'Noma''lum xodim turi: %', k; end if;
  select coalesce(array_agg(distinct x order by x), '{}') into ps from unnest(coalesce(p_perms, '{}')) x
   where x in ('parol', 'telefon', 'baho', 'tolov', 'taom', 'fikr', 'zaxira')
     and (k <> 'bux' or x in ('parol', 'taom', 'fikr'));
  if k in ('', 'dav') then ps := '{}'; end if;
  update public.profiles set bux = (k = 'bux'), obs = (k = 'obs'), admin2 = (k = 'admin2'), dav = (k = 'dav'), perms = ps
   where id = p_id and role = 'teacher';
  if not found then raise exception 'Akkaunt topilmadi'; end if;
  -- Kuzatuvchi va yordamchi admin boshqaruv panelida ishlaydi: sinf biriktirishlari olib tashlanadi
  if k in ('obs', 'admin2') then delete from public.teacher_classes where user_id = p_id; end if;
end $$;
revoke all on function public.set_staff(uuid, text, text[]) from public, anon;
grant execute on function public.set_staff(uuid, text, text[]) to authenticated;

-- Platforma vaqtincha to'xtatilganda (27) davomat mas'uli ham boshqa xodimlar kabi ishlashda davom etadi
do $do$ begin
  if to_regclass('public.platform_pause') is not null then
    execute $f$
    create or replace function public.yk_paused() returns boolean
    language sql stable security definer set search_path = public as $$
      select coalesce((
        select (pr.role = 'teacher' and pp.teachers and not (coalesce(pr.admin2, false) or coalesce(pr.obs, false) or coalesce(pr.bux, false) or coalesce(pr.dav, false)))
            or (pr.role = 'parent' and pp.parents)
          from public.platform_pause pp, public.profiles pr
         where pp.id = 1 and pr.id = auth.uid()
           and (pp.teachers or pp.parents) and (pp.until_at is null or now() < pp.until_at)), false)
    $$ $f$;
  end if;
end $do$;

-- ---------- 2) Qo'ng'iroqlar jurnali ----------
create table if not exists public.absence_calls (
  id bigint generated by default as identity primary key,
  student_id uuid not null references public.students(id) on delete cascade,
  called_by uuid,
  called_at timestamptz not null default now(),
  result text not null check (result in ('gaplashildi', 'javobsiz', 'notogri')),
  note text
);
create index if not exists absence_calls_sid_idx on public.absence_calls (student_id, called_at desc);
alter table public.absence_calls enable row level security;
revoke all on public.absence_calls from public, anon, authenticated;

-- ---------- 3) Uzoq kelmaganlar ro'yxati ----------
create or replace function public.long_absent(p_min int default 3)
returns table (class_id bigint, class_name text, student_id uuid, full_name text, phone text,
               days int, excused_days int, since date, last_present date, last_day date,
               calls int, last_call_at timestamptz, last_call_by text, last_call_result text, last_call_note text)
language plpgsql stable security definer set search_path = public as $$
#variable_conflict use_column
declare t date := (now() at time zone 'Asia/Tashkent')::date;
begin
  if not public.yk_abs_read() then raise exception 'Ruxsat yo''q' using errcode = '42501'; end if;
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
revoke all on function public.long_absent(int) from public, anon;
grant execute on function public.long_absent(int) to authenticated;

-- Qo'ng'iroq natijasini yozish
create or replace function public.abs_call(p_sid uuid, p_result text, p_note text default null) returns bigint
language plpgsql security definer set search_path = public as $$
declare nid bigint;
begin
  if not public.yk_abs_write() then raise exception 'Ruxsat yo''q' using errcode = '42501'; end if;
  if p_result not in ('gaplashildi', 'javobsiz', 'notogri') then raise exception 'Natijani tanlang'; end if;
  if not exists (select 1 from public.students where id = p_sid) then raise exception 'O''quvchi topilmadi'; end if;
  insert into public.absence_calls (student_id, called_by, result, note)
  values (p_sid, auth.uid(), p_result, nullif(btrim(left(coalesce(p_note, ''), 500)), ''))
  returning id into nid;
  return nid;
end $$;
revoke all on function public.abs_call(uuid, text, text) from public, anon;
grant execute on function public.abs_call(uuid, text, text) to authenticated;

-- O'quvchi bo'yicha qo'ng'iroqlar tarixi
create or replace function public.abs_calls(p_sid uuid)
returns table (called_at timestamptz, by_name text, result text, note text)
language plpgsql stable security definer set search_path = public as $$
begin
  if not public.yk_abs_read() then raise exception 'Ruxsat yo''q' using errcode = '42501'; end if;
  return query
  select ac.called_at, p.full_name::text, ac.result, ac.note
    from public.absence_calls ac left join public.profiles p on p.id = ac.called_by
   where ac.student_id = p_sid order by ac.called_at desc limit 50;
end $$;
revoke all on function public.abs_calls(uuid) from public, anon;
grant execute on function public.abs_calls(uuid) to authenticated;

notify pgrst, 'reload schema';
select 'Uzoq kelmaganlar tayyor' as natija,
       (select count(*) from public.profiles where dav) as "davomat mas'ullari",
       (select count(*) from public.absence_calls) as "qo'ng'iroqlar";
