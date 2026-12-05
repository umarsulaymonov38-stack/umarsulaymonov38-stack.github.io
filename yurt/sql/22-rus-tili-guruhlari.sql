-- =====================================================================================
-- Yurt School: 22-yangilanish — 6-, 7-, 8-, 9-sinf Rus tili guruhlariga o'quvchilarni ko'chirish
--  1) «6-sinf Rus tili» ← 6-Avloniy, «7-sinf Rus tili» ← 7-Marg'inoniy, «8-sinf Rus tili» ← 8-Behbudiy,
--     «9-sinf Rus tili» ← 9-Qodiriy: o'quvchilarning ism-familiyasi ko'chiriladi va asosiy sinfdagi farzand bilan
--     bog'lanadi — Rus tili baholari ota-ona profilida, reytingda va sinf rahbarining «Fan baholari»da ko'rinadi.
--     Guruhda shu ismli o'quvchi bo'lsa — qayta qo'shilmaydi, o'sha yozuv bog'lanadi (baholari saqlanadi).
--  2) Avtomatik moslash: shu sinflarga yangi o'quvchi yozilsa, ismi o'zgarsa yoki o'chirilsa — Rus tili guruhida ham
--     o'zi o'zgaradi. 1–5-sinf Rus tili guruhlariga tegilmaydi.
--  (Ushbu faylning avvalgi varianti 5-sinf guruhini ikkiga ajratgan edi — u ishga tushirilgan bo'lsa, 5-sinf guruhi
--   avvalgi holatiga qaytariladi: yangi ochilgan bo'sh «5-sinf Rus tili Ibn Sino» guruhi o'chiriladi.)
--  Avval 20-boshlangich-fan-guruhlari.sql ishga tushgan bo'lishi kerak.
-- yurt-school → SQL Editor → hammasini nusxalab → Run. Qayta ishga tushirish xavfsiz.
-- =====================================================================================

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

notify pgrst, 'reload schema';

-- Natija: 6–9-sinflar va ularning Rus tili guruhlari
select m.name as "Asosiy sinf",
       (select count(*) from public.students s where s.class_id = m.id and btrim(s.full_name) <> '') as "Sinfda",
       g.name as "Rus tili guruhi",
       (select count(*) from public.students s where s.class_id = g.id and btrim(s.full_name) <> '') as "Guruhda"
  from public.classes m
  left join public.classes g on g.kind = 'sinf' and g.grade = m.grade and g.subject ~* '^rus'
   and g.grp = btrim(regexp_replace(m.name, '^\s*\d+\s*-\s*', ''))
 where public.yurt_main(m.id) and m.grade between 6 and 9
 order by m.grade, m.id;
