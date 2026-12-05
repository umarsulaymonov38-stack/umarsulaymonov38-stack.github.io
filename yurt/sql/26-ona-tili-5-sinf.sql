-- =====================================================================================
-- Yurt School: 26-yangilanish — «5-sinf Ona tili va Adabiyot» guruhi
--  1) 6-guruhga (Arab tili va Ona tili) yangi guruh: «5-sinf Ona tili va Adabiyot».
--     Avval qo'lda ochilgan 5-sinf Ona tili guruhi bo'lsa — yangisi ochilmaydi, o'sha guruh shu nomga keltiriladi.
--  2) 5-Marg'inoniy va 5-Ibn Sino (barcha 5-sinflar) o'quvchilarining ism-familiyasi guruhga ko'chiriladi va
--     asosiy sinfdagi farzand bilan bog'lanadi — baholar ota-ona profilida, reytingda va sinf rahbarining
--     «Fan baholari»da ko'rinadi. Guruhda shu ismli o'quvchi bo'lsa — qayta qo'shilmaydi (baholari saqlanadi).
--  3) Avtomatik moslash: 5-sinflarga yangi o'quvchi yozilsa, ismi o'zgarsa yoki boshqa sinfga o'tkazilsa —
--     guruhda ham o'zi o'zgaradi.
--  O'qituvchini admin «O'qituvchilar» bo'limida shu guruhga biriktiradi.
--  Avval 25-hammasi-birda-22-24.sql (yoki 22) ishga tushgan bo'lishi kerak.
-- yurt-school → SQL Editor → hammasini nusxalab → Run. Qayta ishga tushirish xavfsiz.
-- =====================================================================================

do $$
begin
  if to_regprocedure('public.yurt_main(bigint)') is null then
    raise exception 'Avval 25-hammasi-birda-22-24.sql faylini ishga tushiring, keyin shu faylni.';
  end if;
end $$;

-- ---------- 1) Guruh ----------
do $$
declare g int; nm constant text := '5-sinf Ona tili va Adabiyot';
begin
  select id into g from public.classes
   where kind = 'sinf' and grade = 5 and coalesce(subject, '') ~* '^ona tili' order by (grp = 'Umumiy') desc, id limit 1;
  if g is null then
    g := case when exists (select 1 from public.classes where id = 125) then (select max(id) + 1 from public.classes) else 125 end;
    insert into public.classes (id, name, kind, grade, subject, grp) values (g, nm, 'sinf', 5, 'Ona tili', 'Umumiy');
    raise notice 'Yangi guruh ochildi: % (id %)', nm, g;
  else
    update public.classes set name = nm, subject = 'Ona tili', grp = 'Umumiy' where id = g;
    raise notice 'Mavjud guruh ishlatildi: id %', g;
  end if;
end $$;

-- ---------- 2) Platforma o'zi moslaydigan guruhlar ----------
--  boshlang'ich fan guruhlari (1–4-sinf), 6–9-sinf Rus tili, 5-sinf Ona tili va Adabiyot
create or replace function public.yurt_sync_subj(p_grade int, p_subject text) returns boolean
language sql immutable as $$
  select (p_grade between 1 and 4 and p_subject in ('Arab tili', 'Matematika', 'Ingliz tili'))
      or (p_grade between 6 and 9 and coalesce(p_subject, '') ~* '^rus')
      or (p_grade = 5 and coalesce(p_subject, '') ~* '^ona tili')
$$;

-- Asosiy sinf o'quvchisi a'zo bo'ladigan guruhlar: sinf nomi bilan atalgan guruhlar (masalan, «7-sinf Rus tili» — Marg'inoniy)
-- hamda butun sinf raqami uchun umumiy guruh (5-sinf Ona tili va Adabiyot — 5-Marg'inoniy va 5-Ibn Sino birga)
create or replace function public.yurt_bosh_groups(p_class bigint)
returns table (gid bigint, subject text)
language sql stable security definer set search_path = public as $$
  select g.id::bigint, g.subject::text from public.classes m
    join public.classes g on g.kind = 'sinf' and g.grade = m.grade and public.yurt_sync_subj(g.grade, g.subject)
     and (g.grp = btrim(regexp_replace(m.name, '^\s*\d+\s*-\s*', ''))
          or (g.grade = 5 and g.grp = 'Umumiy' and g.subject ~* '^ona tili'))
   where m.id = p_class
$$;

-- ---------- 3) 5-sinf o'quvchilarini ko'chirish (bor bo'lganlari qayta qo'shilmaydi) ----------
do $$
declare r record; n int := 0;
begin
  for r in select s.id from public.students s join public.classes c on c.id = s.class_id
            where public.yurt_main(c.id) and c.grade = 5 and btrim(s.full_name) <> '' order by c.id, s.slot loop
    perform public.yurt_bosh_sync_one(r.id::text); n := n + 1;
  end loop;
  raise notice 'Tekshirilgan o''quvchilar: %', n;
end $$;

notify pgrst, 'reload schema';

-- Natija: har bir 5-sinf va guruhdagi o'quvchilar soni (guruhda — ikkala sinf birga)
select m.name as "Asosiy sinf",
       (select count(*) from public.students s where s.class_id = m.id and btrim(s.full_name) <> '') as "Sinfda",
       g.name as "Guruh",
       (select count(*) from public.students s join public.student_links sl on sl.gid = s.id::text
          join public.students k on k.id::text = sl.kid
         where s.class_id = g.id and btrim(s.full_name) <> '' and k.class_id = m.id) as "Guruhga ko'chirilgan",
       (select count(*) from public.students s where s.class_id = g.id and btrim(s.full_name) <> '') as "Guruhda jami"
  from public.classes m
  join public.classes g on g.kind = 'sinf' and g.grade = 5 and g.subject ~* '^ona tili' and g.grp = 'Umumiy'
 where public.yurt_main(m.id) and m.grade = 5
 order by m.id;
