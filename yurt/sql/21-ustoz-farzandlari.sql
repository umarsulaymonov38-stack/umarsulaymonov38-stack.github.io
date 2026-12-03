-- =====================================================================================
-- Yurt School: 21-yangilanish — farzandi shu maktabda o'qiydigan ustozlar
--  Ustoz O'Z AKKAUNTI bilan (ota-ona paroli kerak emas) farzandining ota-ona kabinetiga o'tadi:
--  reyting, jonli dars, baholar, davomat, to'lovlar, juma so'rovnomasi, fikr-mulohaza.
--  Farzand qanday topiladi:
--    1) avtomatik — farzand ma'lumotida OTA-ONA TELEFONI sifatida ustozning telefon raqami yozilgan bo'lsa;
--    2) qo'lda — bosh admin «O'qituvchilar» bo'limida ustozga farzandini bog'laydi (telefon boshqa bo'lsa).
--  Ustozning o'qituvchi huquqlari o'zgarmaydi; farzandi bo'yicha faqat ota-ona ko'radigan narsalarni ko'radi.
-- yurt-school → SQL Editor → hammasini nusxalab → Run. Qayta ishga tushirish xavfsiz.
-- =====================================================================================

create table if not exists public.teacher_kid_links (
  teacher_id uuid not null,
  student_id uuid not null,
  created_at timestamptz not null default now(),
  primary key (teacher_id, student_id)
);
alter table public.teacher_kid_links enable row level security;
revoke all on public.teacher_kid_links from anon, authenticated;

-- Ustozning farzandlari (asosiy sinflardagi o'quvchilar)
create or replace function public.teacher_kids_for(p_teacher uuid)
returns table (id uuid, full_name text, class_id integer, via text)
language sql stable security definer set search_path = public, auth as $$
  with me as (
    select right(regexp_replace(coalesce(p.phone, ''), '\D', '', 'g'), 9) as ph1,
           substring(u.email from '^o(\d{9})@') as ph2
      from public.profiles p left join auth.users u on u.id = p.id
     where p.id = p_teacher and p.role = 'teacher')
  select s.id, s.full_name::text, s.class_id,
         case when exists (select 1 from public.teacher_kid_links l where l.teacher_id = p_teacher and l.student_id = s.id)
              then 'qo''lda' else 'telefon' end
    from public.students s join public.classes c on c.id = s.class_id
   where c.kind is distinct from 'rep' and coalesce(c.grp, '') = '' and coalesce(c.subject, '') = ''
     and btrim(coalesce(s.full_name, '')) <> ''
     and (exists (select 1 from public.teacher_kid_links l where l.teacher_id = p_teacher and l.student_id = s.id)
          or exists (select 1 from public.student_private sp, me
                      where sp.student_id = s.id
                        and length(right(regexp_replace(coalesce(sp.parent_phone, ''), '\D', '', 'g'), 9)) = 9
                        and right(regexp_replace(coalesce(sp.parent_phone, ''), '\D', '', 'g'), 9) in (me.ph1, me.ph2)))
   order by c.grade, s.full_name
$$;
revoke all on function public.teacher_kids_for(uuid) from public, anon, authenticated;

-- «Mening farzandlarim»: ota-ona — o'zi ulagan farzandlar; ustoz — yuqoridagi farzandlari
create or replace function public.my_kids()
 returns table (id uuid, full_name text, class_id integer)
 language sql stable security definer set search_path to 'public'
as $function$
  select s.id, s.full_name, s.class_id from public.student_private sp join public.students s on s.id = sp.student_id
   where sp.claimed_by = auth.uid()
  union
  select k.id, k.full_name, k.class_id from public.teacher_kids_for(auth.uid()) k
   where public.yk_role() = 'teacher'
  order by 3, 2
$function$;

-- Farzandni tanlash (ota-ona kabinetida qaysi farzand ko'rinadi)
create or replace function public.switch_kid(p_id uuid) returns void
 language plpgsql security definer set search_path to 'public'
as $function$
begin
  if not exists (select 1 from public.my_kids() k where k.id = p_id) then raise exception 'Ruxsat yo''q'; end if;
  update public.profiles set student_id = p_id where id = auth.uid();
end $function$;

-- Ustoz-ota-ona ham fikr-mulohaza yubora oladi
drop policy if exists feedback_add_tp on public.feedback;
create policy feedback_add_tp on public.feedback for insert to authenticated
  with check (user_id = auth.uid() and public.yk_role() = 'teacher' and exists (select 1 from public.my_kids()));

-- Admin: ustozning farzandlari ro'yxati va qo'lda bog'lash
create or replace function public.teacher_kids_of(p_teacher uuid)
returns table (student_id text, full_name text, class_name text, via text)
language plpgsql stable security definer set search_path = public as $$
begin
  if public.yk_role() is distinct from 'admin' then raise exception 'Faqat bosh admin' using errcode = '42501'; end if;
  return query select k.id::text, k.full_name, c.name::text, k.via
    from public.teacher_kids_for(p_teacher) k join public.classes c on c.id = k.class_id;
end $$;
revoke all on function public.teacher_kids_of(uuid) from public, anon;
grant execute on function public.teacher_kids_of(uuid) to authenticated;

create or replace function public.link_teacher_kid(p_teacher uuid, p_student uuid, p_on boolean default true) returns void
language plpgsql security definer set search_path = public as $$
begin
  if public.yk_role() is distinct from 'admin' then raise exception 'Faqat bosh admin' using errcode = '42501'; end if;
  if p_on then
    if not exists (select 1 from public.profiles where id = p_teacher and role = 'teacher') then raise exception 'O''qituvchi topilmadi'; end if;
    insert into public.teacher_kid_links (teacher_id, student_id) values (p_teacher, p_student) on conflict do nothing;
  else
    delete from public.teacher_kid_links where teacher_id = p_teacher and student_id = p_student;
    update public.profiles set student_id = null where id = p_teacher and student_id = p_student;
  end if;
end $$;
revoke all on function public.link_teacher_kid(uuid, uuid, boolean) from public, anon;
grant execute on function public.link_teacher_kid(uuid, uuid, boolean) to authenticated;

notify pgrst, 'reload schema';

-- Natija: farzandi topilgan ustozlar (telefon bo'yicha yoki qo'lda)
select p.full_name as "Ustoz", p.phone as "Telefoni",
       coalesce((select string_agg(k.full_name || ' (' || c.name || ')', ', ')
                   from public.teacher_kids_for(p.id) k join public.classes c on c.id = k.class_id), '—') as "Farzandlari"
  from public.profiles p
 where p.role = 'teacher' and exists (select 1 from public.teacher_kids_for(p.id))
 order by 1;
