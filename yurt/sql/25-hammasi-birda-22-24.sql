-- =====================================================================================
-- Yurt School: 22 + 23 + 24 — HAMMASI BITTA FAYLDA
--  A) 6-, 7-, 8-, 9-sinf Rus tili guruhlariga o'quvchilar o'z sinfidan ko'chiriladi va avtomatik moslanadi
--     (22-rus-tili-guruhlari.sql).
--  B) Kunlik vazifalar bali Yuksalish maktabidagidek — kuniga 31, oyiga 620 (24-ball-yuksalishdek.sql):
--     Davomat ball bermaydi; 2–9-sinf: Kitob 0–10 + Odoblar 0–10 + Ota-onaga yaxshilik 0–11 = 31;
--     1-sinf: Odoblar ×2 + Ota-onaga yaxshilik = 31. Sport hech bir sinfda yo'q (23-fayl shu bilan almashtirildi).
--  22, 23, 24 fayllarini alohida ishga tushirish SHART EMAS — shu bittasi yetarli.
--  Avval 20-boshlangich-fan-guruhlari.sql ishga tushgan bo'lishi kerak.
-- yurt-school → SQL Editor → hammasini nusxalab → Run. Qayta ishga tushirish xavfsiz.
-- =====================================================================================

-- ################################ A) 6–9-sinf Rus tili guruhlari ################################
-- Asosiy sinfmi (har qanday sinf raqami; guruh/fan/repetitor emas)
create or replace function public.yurt_main(p_class bigint) returns boolean
language sql stable security definer set search_path = public as $$
  select coalesce((select c.kind = 'sinf' and coalesce(c.grp, '') = '' and coalesce(c.subject, '') = '' and c.grade is not null
                     from public.classes c where c.id = p_class), false)
$$;

-- Platforma o'zi moslaydigan guruhlar: boshlang'ich fan guruhlari (Arab tili, Matematika, Ingliz tili)
-- va 6–9-sinf Rus tili guruhlari
create or replace function public.yurt_sync_subj(p_grade int, p_subject text) returns boolean
language sql immutable as $$
  select (p_grade between 1 and 4 and p_subject in ('Arab tili', 'Matematika', 'Ingliz tili'))
      or (p_grade between 6 and 9 and coalesce(p_subject, '') ~* '^rus')
      or (p_grade = 5 and coalesce(p_subject, '') ~* '^ona tili')
$$;

-- ---------- 0) Avvalgi variant ishga tushirilgan bo'lsa — 5-sinf guruhini qaytarish ----------
do $$
declare g bigint;
begin
  -- yangi ochilgan «5-sinf Rus tili Ibn Sino»: bahosi va o'qituvchisi bo'lmasa — o'chiriladi
  for g in select id from public.classes where kind = 'sinf' and grade = 5 and subject ~* '^rus' and grp = 'Ibn Sino' loop
    if not exists (select 1 from public.daily_scores d join public.students s on s.id = d.student_id where s.class_id = g)
       and not exists (select 1 from public.teacher_classes t where t.class_id = g) then
      delete from public.student_links where gid in (select id::text from public.students where class_id = g);
      delete from public.student_private where student_id in (select id from public.students where class_id = g);
      delete from public.students where class_id = g;
      delete from public.classes where id = g;
    end if;
  end loop;
  -- «5-sinf Rus tili Marg'inoniy» → yana «5-sinf Rus tili» (Umumiy)
  update public.classes set name = '5-sinf Rus tili', grp = 'Umumiy'
   where kind = 'sinf' and grade = 5 and subject ~* '^rus' and grp = 'Marg''inoniy';
end $$;

-- ---------- 1) 6–9-sinf Rus tili guruhlarini sinflarga bog'lash ----------
do $$
declare m record; g bigint; short text;
begin
  for m in select c.id, c.name, c.grade from public.classes c
            where c.kind = 'sinf' and coalesce(c.grp, '') = '' and coalesce(c.subject, '') = '' and c.grade between 6 and 9
            order by c.grade, c.id loop
    short := btrim(regexp_replace(m.name, '^\s*\d+\s*-\s*', ''));
    if exists (select 1 from public.classes where kind = 'sinf' and grade = m.grade and subject ~* '^rus' and grp = short) then
      continue;                                                    -- allaqachon bog'langan
    end if;
    select id into g from public.classes
     where kind = 'sinf' and grade = m.grade and subject ~* '^rus' and grp = 'Umumiy' order by id limit 1;
    if g is not null then
      update public.classes set grp = short where id = g;         -- nomi o'zgarmaydi: «6-sinf Rus tili» va h.k.
    else
      raise notice '% uchun Rus tili guruhi topilmadi', m.name;
    end if;
  end loop;
end $$;

-- ---------- 2) Guruhlar ro'yxati va moslash funksiyalari (20-yangilanishdagilarni kengaytiradi) ----------
create or replace function public.yurt_bosh_groups(p_class bigint)
returns table (gid bigint, subject text)
language sql stable security definer set search_path = public as $$
  select g.id::bigint, g.subject::text from public.classes m
    join public.classes g on g.kind = 'sinf' and g.grade = m.grade and public.yurt_sync_subj(g.grade, g.subject)
     and (g.grp = btrim(regexp_replace(m.name, '^\s*\d+\s*-\s*', ''))
          or (g.grade = 5 and g.grp = 'Umumiy' and g.subject ~* '^ona tili'))
   where m.id = p_class
$$;

create or replace function public.yurt_bosh_sync_one(p_kid text) returns void
language plpgsql security definer set search_path = public as $$
declare s public.students; g record; cur record; nid public.students.id%type;
begin
  select * into s from public.students where id::text = p_kid;
  if not found or not public.yurt_main(s.class_id) then return; end if;
  for g in select * from public.yurt_bosh_groups(s.class_id) loop
    -- shu fan bo'yicha bog'langan guruh yozuvi (boshqa sinf guruhida bo'lsa ham)
    select gs.id, gs.class_id, gs.full_name into cur
      from public.student_links sl join public.students gs on gs.id::text = sl.gid join public.classes gc on gc.id = gs.class_id
     where sl.kid = p_kid and gc.subject = g.subject and coalesce(gc.grp, '') <> '' and public.yurt_sync_subj(gc.grade, gc.subject)
     order by (gs.class_id = g.gid) desc limit 1;
    if found then
      if cur.class_id <> g.gid then          -- o'quvchi boshqa sinfga o'tkazilgan: guruh yozuvi ham (baholari bilan) ko'chadi
        update public.students set class_id = g.gid,
               slot = (select coalesce(max(slot), 0) + 1 from public.students where class_id = g.gid), full_name = s.full_name
         where id = cur.id;
      elsif cur.full_name is distinct from s.full_name then
        update public.students set full_name = s.full_name where id = cur.id;
      end if;
    elsif btrim(coalesce(s.full_name, '')) <> '' then
      -- guruhda shu ismli, hali hech kimga bog'lanmagan yozuv bo'lsa — o'shani bog'laymiz, aks holda yangisini qo'shamiz
      nid := null;
      select gs.id into nid from public.students gs
       where gs.class_id = g.gid and public.yk_norm3(gs.full_name) = public.yk_norm3(s.full_name)
         and not exists (select 1 from public.student_links x where x.gid = gs.id::text and x.kid <> p_kid)
       order by gs.slot limit 1;
      if nid is null then
        select gs.id into nid from public.students gs where gs.class_id = g.gid and btrim(gs.full_name) = ''
           and not exists (select 1 from public.student_links x where x.gid = gs.id::text)
         order by gs.slot limit 1;
        if nid is not null then update public.students set full_name = s.full_name where id = nid;
        else
          insert into public.students (class_id, slot, full_name)
          values (g.gid, (select coalesce(max(slot), 0) + 1 from public.students where class_id = g.gid), s.full_name)
          returning id into nid;
        end if;
      end if;
      insert into public.student_private (student_id) values (nid) on conflict do nothing;
      insert into public.student_links (gid, kid, auto) values (nid::text, p_kid, false)
      on conflict (gid) do update set kid = excluded.kid, auto = false;
    end if;
  end loop;
  -- yangi sinfida bunday guruh yo'q (masalan, 4-sinfdan 5-sinfga o'tdi): eski boshlang'ich guruh yozuvi ro'yxatdan chiqadi
  update public.students gs set full_name = ''
    from public.student_links sl, public.classes gc
   where sl.kid = p_kid and gs.id::text = sl.gid and gc.id = gs.class_id and btrim(gs.full_name) <> ''
     and coalesce(gc.grp, '') <> '' and public.yurt_sync_subj(gc.grade, gc.subject)
     and gs.class_id not in (select b.gid from public.yurt_bosh_groups(s.class_id) b);
end $$;
revoke all on function public.yurt_bosh_sync_one(text) from public, anon, authenticated;

create or replace function public.yurt_bosh_trg() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if pg_trigger_depth() > 1 then return null; end if;   -- guruh yozuvlarini o'zgartirganda qayta ishlamasin
  if public.yurt_main(new.class_id) then
    perform public.yurt_bosh_sync_one(new.id::text);
  elsif tg_op = 'UPDATE' and public.yurt_main(old.class_id) then
    -- asosiy sinfdan chiqarilgan: platforma moslaydigan guruhlardagi yozuvlari ro'yxatdan chiqadi (baholari o'chmaydi)
    update public.students gs set full_name = ''
      from public.student_links sl, public.classes gc
     where sl.kid = new.id::text and gs.id::text = sl.gid and gc.id = gs.class_id
       and coalesce(gc.grp, '') <> '' and public.yurt_sync_subj(gc.grade, gc.subject);
  end if;
  return null;
end $$;
drop trigger if exists yurt_bosh_sync on public.students;
create trigger yurt_bosh_sync after insert or update of full_name, class_id on public.students
  for each row execute function public.yurt_bosh_trg();

-- ---------- 3) 6–9-sinf o'quvchilarini ko'chirish (bor bo'lganlari qayta qo'shilmaydi) ----------
do $$
declare r record; n int := 0;
begin
  for r in select s.id from public.students s join public.classes c on c.id = s.class_id
            where c.kind = 'sinf' and coalesce(c.grp, '') = '' and coalesce(c.subject, '') = '' and c.grade between 6 and 9
              and btrim(s.full_name) <> '' order by c.grade, c.id, s.slot loop
    perform public.yurt_bosh_sync_one(r.id::text); n := n + 1;
  end loop;
  raise notice 'Tekshirilgan o''quvchilar: %', n;
end $$;

-- ################################ B) Kunlik ball — Yuksalishdagidek (31 / 620) ################################

-- 1) Kunlik ball (asosiy sinflar) — barcha reytinglar, oylik natijalar va ota-ona profili shu funksiyadan hisoblaydi
create or replace function public.yk_day_total(g1 boolean, att integer, book integer, sport integer, behavior integer, kindness integer, activity integer)
 returns integer language sql immutable
as $function$
  select case when g1 then coalesce(behavior, 0) * 2 + coalesce(round(kindness * 1.1)::int, 0)
              else coalesce(book, 0) + coalesce(behavior, 0) + coalesce(round(kindness * 1.1)::int, 0) end
$function$;

-- 2) Avtomatik «to'ldirish» endi kerak emas: faqat ota-ona so'rovnomasi javobi kelgan kunlarga yoziladi
create or replace function public.yurt_daily_fill()
 returns trigger language plpgsql security definer set search_path to 'public'
as $function$
begin
  -- Ota-ona shu hafta so'rovnomaga javob bergan bo'lsa — kelgan kunga "Ota-onaga yaxshilik" bali yoziladi
  if new.kindness is null and new.att = 1 then
    select w.score into new.kindness from public.weekly_kindness w
     where w.student_id = new.student_id and w.week_start = date_trunc('week', new.day)::date;
  end if;
  return new;
end $function$;
drop trigger if exists a_yurt_fill on public.daily_scores;
create trigger a_yurt_fill before insert or update on public.daily_scores for each row execute function public.yurt_daily_fill();

-- 3) Koordinator kunni yakunladi: asosiy sinfda — davomat va Odoblar (2–9-sinfda Kitob o'qish ham)
create or replace function public.yk_mark_done()
 returns trigger language plpgsql security definer set search_path to 'public'
as $function$
declare g text; cid bigint; t text; done boolean;
begin
  new.updated_at := now();
  if tg_table_name = 'rep_daily' then
    done := new.att is not null and (new.att = 0 or (new.hw is not null and new.test is not null and new.grade is not null));
  else
    select c.grp, c.id into g, cid from public.students s join public.classes c on c.id = s.class_id where s.id = new.student_id;
    if coalesce(g, '') <> '' and public.yurt_noatt(cid) then
      done := new.hw is not null and new.activity is not null and new.behavior is not null;
    elsif coalesce(g, '') <> '' then
      done := new.att is not null and (new.att = 0 or (new.hw is not null and new.activity is not null and new.behavior is not null));
    else
      t := public.yurt_ctype(new.student_id);
      done := new.att is not null and (new.att = 0 or (new.behavior is not null and (t = 'g1' or new.book is not null)));
    end if;
  end if;
  if not done then new.done_at := null;
  elsif new.done_at is null then new.done_at := now();
  end if;
  return new;
end $function$;

-- 4) Sinflar reytingi: asosiy sinfda o'quvchi boshiga kuniga 31 ball (guruhlarda avvalgidek 16 / 15)
create or replace function public.class_ranking2(p_day date)
 returns table (class_id bigint, students integer, marked integer, total integer, pct numeric)
 language plpgsql stable security definer set search_path to 'public'
as $function$
begin
  if coalesce(public.yk_role(), '') not in ('admin', 'teacher') and not coalesce(public.yk_admin2(), false) then
    raise exception 'Ruxsat yo''q' using errcode = '42501';
  end if;
  return query
  with c as (
    select cl.id, cl.kind = 'rep' as rep, coalesce(cl.grp, '') <> '' or coalesce(cl.subject, '') ~* '^(arab|koreys)' as grp,
           public.yurt_noatt(cl.id) as na, public.yk_g1(cl.id) as g1,
           (select count(*) from public.students s where s.class_id = cl.id and coalesce(btrim(s.full_name), '') <> '')::int as n
      from public.classes cl),
  d as (
    select s.class_id, count(*)::int as m,
           sum(case when c.grp then (case when x.att = 1 and not c.na then 1 else 0 end) + coalesce(x.hw, 0) + coalesce(x.activity, 0) + coalesce(x.behavior, 0)
                    else public.yk_day_total(c.g1, x.att, x.book, x.sport, x.behavior, x.kindness, x.activity) end)::int as t
      from public.daily_scores x join public.students s on s.id = x.student_id join c on c.id = s.class_id
     where x.day = p_day and not c.rep group by s.class_id),
  r as (
    select s.class_id, count(*)::int as m,
           avg((select avg(v) from unnest(array[case when x.att is null then null else x.att * 100.0 end,
                                               case when x.hw is null then null else x.hw * 10.0 end,
                                               x.test::numeric]) v)) as p
      from public.rep_daily x join public.students s on s.id = x.student_id
     where x.day = p_day group by s.class_id)
  select c.id::bigint, c.n,
         coalesce(case when c.rep then r.m else d.m end, 0),
         case when c.rep then null else coalesce(d.t, 0) end,
         case when c.rep then round(r.p, 1)
              when coalesce(d.m, 0) = 0 or c.n = 0 then null
              else round(d.t * 100.0 / (c.n * case when c.na then 15 when c.grp then 16 else 31 end), 1) end
    from c left join d on d.class_id = c.id left join r on r.class_id = c.id;
end $function$;

-- 5) Ota-ona: farzandning sinfdagi va maktabdagi o'rni (kunlik vazifalar bali) — yangi hisob bo'yicha
create or replace function public.my_task_rank(p_from date, p_to date)
 returns table (total integer, class_rank integer, class_size integer, school_rank integer, school_size integer)
 language sql stable security definer set search_path to 'public'
as $function$
  with t as (select s.id sid, s.class_id cid, case when c.grp is null and coalesce(c.grade, 99) <= 7 then 'p' else 'u' end cat,
      coalesce(sum(case when coalesce(c.grp, '') = '' and coalesce(c.subject, '') = ''
                        then public.yk_day_total(public.yk_g1(c.id), d.att, d.book, d.sport, d.behavior, d.kindness, d.activity)
                        else coalesce(d.att, 0) + coalesce(d.hw, 0) + coalesce(d.activity, 0) + coalesce(d.behavior, 0) + coalesce(d.test, 0) end), 0)::int pts
    from public.students s join public.classes c on c.id = s.class_id and c.kind = 'sinf'
    left join public.daily_scores d on d.student_id = s.id and d.day between p_from and p_to
    where btrim(s.full_name) <> '' group by s.id, s.class_id, c.id, c.grp, c.grade),
  r as (select sid, cat, pts, rank() over (partition by cid order by pts desc) cr, count(*) over (partition by cid) cs,
               rank() over (partition by cat order by pts desc) sr, count(*) over (partition by cat) ss from t)
  select pts, cr::int, cs::int, sr::int, ss::int from r where sid = public.my_student()
$function$;

notify pgrst, 'reload schema';

-- Natija: har bir qatorda «Holat» ustuni ✅ bo'lishi kerak
select 'Rus tili: ' || m.name || ' → ' || coalesce(g.name, '—') as "Tekshiruv",
       (select count(*) from public.students s where s.class_id = m.id and btrim(s.full_name) <> '') || ' / ' ||
       (select count(*) from public.students s where s.class_id = g.id and btrim(s.full_name) <> '') as "Sinfda / Guruhda",
       case when g.id is not null and (select count(*) from public.students s where s.class_id = m.id and btrim(s.full_name) <> '')
                 = (select count(*) from public.students s where s.class_id = g.id and btrim(s.full_name) <> '') then '✅' else '⚠️' end as "Holat"
  from public.classes m
  left join public.classes g on g.kind = 'sinf' and g.grade = m.grade and g.subject ~* '^rus'
   and g.grp = btrim(regexp_replace(m.name, '^\s*\d+\s*-\s*', ''))
 where public.yurt_main(m.id) and m.grade between 6 and 9
union all
select 'Kunlik ball (kitob 8 + odob 9 = 17; to''liq = 31; 1-sinf to''liq = 31)',
       public.yk_day_total(false, 1, 8, null, 9, null, null) || ' · ' || public.yk_day_total(false, 1, 10, null, 10, 10, null)
         || ' · ' || public.yk_day_total(true, 1, null, null, 10, 10, null),
       case when public.yk_day_total(false, 1, 8, null, 9, null, null) = 17 and public.yk_day_total(false, 1, 10, null, 10, 10, null) = 31
             and public.yk_day_total(true, 1, null, null, 10, 10, null) = 31 then '✅' else '⚠️' end;
