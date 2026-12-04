-- =====================================================================================
-- Yurt School: 24-yangilanish — kunlik vazifalar bali Yuksalish maktabidagidek (kuniga 31, oyiga 620)
--  Davomat — ball bermaydi (faqat belgilanadi).
--  2–9-sinf:  Kitob o'qish 0–10 + Odoblar 0–10 + Ota-onaga yaxshilik (0–11)                 = 31
--  1-sinf:    Odoblar ×2 (0–20) + Ota-onaga yaxshilik (0–11)                                = 31
--  Ota-onaga yaxshilik — ota-onaning juma kungi so'rovnomasi javobi ×1.1:
--    😊 Juda xursand qildi 10 → 11 · 🙂 Xursand qildi 8 → 9 · 😐 Odatdagidek 6 → 7 · 😕 4 → 4 · 😟 2 → 2;
--    javob berilmagan bo'lsa — 0.
--  Misol: kitob 8, odob 9, yaxshilik javobi yo'q → 17 ball. Hammasi to'liq: 10 + 10 + 11 = 31.
--  Oylik maksimal: 20 o'quv kuni × 31 = 620 ball; tangalar foizi o'zgarmaydi (Oltin/Kumush/Bronza).
--  Barcha oylar (o'tganlari ham) yangi o'lchovda ko'rsatiladi. Sport va «Fanlardagi faollik» hisobga olinmaydi.
--  Fan guruhlari (Matematika, Ingliz tili va h.k.) baholashi o'zgarmaydi.
-- yurt-school → SQL Editor → hammasini nusxalab → Run. Qayta ishga tushirish xavfsiz.
-- =====================================================================================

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

-- Tekshiruv: kitob 8 + odob 9 (javob yo'q) = 17; 10 + 10 + juda xursand = 31; 1-sinf: odob 10 ×2 + juda xursand = 31
select public.yk_day_total(false, 1, 8, null, 9, null, null) as "8+9 (javob yo'q)",
       public.yk_day_total(false, 1, 10, null, 10, 10, null) as "10+10+juda xursand",
       public.yk_day_total(false, 1, 10, null, 10, 8, null) as "10+10+xursand",
       public.yk_day_total(true, 1, null, null, 10, 10, null) as "1-sinf: 10×2+juda xursand";
