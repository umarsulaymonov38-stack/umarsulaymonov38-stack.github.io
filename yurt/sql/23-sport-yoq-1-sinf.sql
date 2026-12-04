-- =====================================================================================
-- Yurt School: 23-yangilanish — 1-sinflarda ham kunlik vazifalarda «Sport» yo'q
--  Koordinator endi barcha sinflarda Sport qo'ymaydi:
--    1-sinf:    Davomat, Odoblar, Ota-onaga yaxshilik (ota-ona juma kuni)
--    2–9-sinf:  Davomat, Kitob o'qish, Odoblar, Ota-onaga yaxshilik (avvalgidek)
--  Kunlik maksimal 51 ball saqlanadi: 1-sinfda olib tashlangan mezonlar bali bazada avtomatik yoziladi
--  (Odoblar + Yaxshilik ×2.5) — reytinglar, tangalar va oylik natijalar o'zgarishsiz ishlaydi.
--  4-dekabr 2026 dan oldingi kunlar o'zgarmaydi (o'sha kunlari qo'yilgan Sport ballari saqlanadi).
-- yurt-school → SQL Editor → hammasini nusxalab → Run. Qayta ishga tushirish xavfsiz.
-- =====================================================================================

create or replace function public.yurt_daily_fill()
 returns trigger
 language plpgsql
 security definer
 set search_path to 'public'
as $function$
declare t text; s int;
begin
  -- Ota-ona shu hafta so'rovnomaga javob bergan bo'lsa — kelgan kunga "Ota-onaga yaxshilik" bali yoziladi
  if new.kindness is null and new.att = 1 then
    select w.score into new.kindness from public.weekly_kindness w
     where w.student_id = new.student_id and w.week_start = date_trunc('week', new.day)::date;
  end if;
  t := public.yurt_ctype(new.student_id);
  if t = 'g1' and new.day >= date '2026-12-04' then
    -- 1-sinf (Sportsiz): Odoblar, Yaxshilik (20) → sport va faollik ustunlariga jami shuncha; bazada ×1.25 → 50
    s := case when coalesce(new.behavior, new.kindness) is null then null
              else coalesce(new.behavior, 0) + coalesce(new.kindness, 0) end;
    new.sport := round(s::numeric / 2)::int;
    new.activity := s - round(s::numeric / 2)::int;
  elsif t = 'g1' then         -- 4-dekabrgacha: Sport, Odoblar, Yaxshilik (30) → faollik ustuniga 1/3; ×1.25 → 50
    s := case when coalesce(new.sport, new.behavior, new.kindness) is null then null
              else coalesce(new.sport, 0) + coalesce(new.behavior, 0) + coalesce(new.kindness, 0) end;
    new.activity := round(s::numeric / 3)::int;
  elsif t = 'yuqori' then     -- 2–9-sinf: Kitob, Odoblar, Yaxshilik (30) → sport va faollik ustunlariga jami 2/3 → 50
    s := case when coalesce(new.book, new.behavior, new.kindness) is null then null
              else coalesce(new.book, 0) + coalesce(new.behavior, 0) + coalesce(new.kindness, 0) end;
    new.sport := round(s::numeric / 3)::int;
    new.activity := round(s::numeric * 2 / 3)::int - round(s::numeric / 3)::int;
  end if;
  return new;
end $function$;
drop trigger if exists a_yurt_fill on public.daily_scores;
create trigger a_yurt_fill before insert or update on public.daily_scores for each row execute function public.yurt_daily_fill();

-- 4-dekabrdan beri 1-sinflarga qo'yilgan kunlik vazifalarni yangi qoida bo'yicha qayta hisoblash
update public.daily_scores d set att = d.att
 where d.day >= date '2026-12-04' and public.yurt_ctype(d.student_id) = 'g1';

notify pgrst, 'reload schema';

-- Natija: 1-sinflarda 4-dekabrdan beri kunlik ball 51 dan oshmagan bo'lishi kerak
select c.name as "Sinf", count(d.*) as "Kunlar", max(public.yk_day_total(true, d.att, d.book, d.sport, d.behavior, d.kindness, d.activity)) as "Eng yuqori kunlik ball"
  from public.classes c join public.students s on s.class_id = c.id
  left join public.daily_scores d on d.student_id = s.id and d.day >= date '2026-12-04'
 where c.kind = 'sinf' and coalesce(c.grp, '') = '' and coalesce(c.subject, '') = '' and c.grade = 1
 group by c.id, c.name order by c.id;
