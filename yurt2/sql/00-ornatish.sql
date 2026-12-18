-- =====================================================================================
-- Yurt School 2: YANGI BAZANI O'RNATISH — BITTA FAYL (yurt2/sql/yigish.py yig'adi, qo'lda o'zgartirmang)
--  Supabase → YurtSchool2 loyihasi → SQL Editor → hammasini nusxalab → Run.
--  Ichida: platformaning barcha jadvallari, funksiyalari va himoya qoidalari hamda Yurt School'dagi barcha
--  imkoniyatlar (baholash qoidalari, to'lovlar, xodimlar, parol tiklash, reytinglar, ustoz-ota-ona va h.k.).
--  Yurt School'ning sinflari va o'quvchilari KIRMAYDI — Yurt School 2 sinflari: 01-sinflar.sql.
--  Qayta ishga tushirish xavfsiz.
-- =====================================================================================


-- =====================================================================================
-- platforma/sql/01-baza-ornatish.sql — asosiy jadvallar, funksiyalar va himoya qoidalari
-- =====================================================================================
-- =====================================================================================
-- Maktab bazasini o'rnatish (umumiy platforma uchun)
-- Samarqand Yuksalish maktabi bazasining tuzilmasi asosida. Ma'lumot (o'quvchi, ball) yo'q — faqat tuzilma.
--
-- Qanday ishlatiladi:
--   Yangi maktabning Supabase loyihasi → SQL Editor → New query → shu faylni to'liq nusxalab qo'ying → Run.
--   "destructive operation" ogohlantirishi chiqsa — "Run this query" ni bosing.
--   Qayta ishga tushirish xavfsiz: bor narsalar qayta yaratilmaydi, ma'lumot o'chirilmaydi.
-- =====================================================================================

set check_function_bodies = off; set search_path = public, extensions;

create extension if not exists "uuid-ossp" with schema extensions;

create extension if not exists pg_stat_statements with schema extensions;

create extension if not exists pg_trgm with schema extensions;

create extension if not exists pgcrypto with schema extensions;

create extension if not exists supabase_vault with schema vault;

create sequence if not exists public.subjects_id_seq;

create sequence if not exists public.menu_id_seq;

create sequence if not exists public.class_images_id_seq;

create table if not exists public.classes (id integer not null, name text not null, logo text, teacher_name text, kind text default 'sinf'::text not null, grade integer, subject text, grp text);

create table if not exists public.students (id uuid default gen_random_uuid() not null, class_id integer not null, slot integer not null, full_name text default ''::text not null, ext_id text);

create table if not exists public.student_private (student_id uuid not null, parent_phone text, code text default upper(substr(md5(((random())::text || (clock_timestamp())::text)), 1, 8)) not null, claimed_by uuid);

create table if not exists public.class_codes (class_id integer not null, code text);

create table if not exists public.profiles (id uuid not null, role text default 'pending'::text not null, full_name text, class_id integer, student_id uuid, phone text);

create table if not exists public.daily_scores (student_id uuid not null, day date not null, att smallint, book smallint, sport smallint, behavior smallint, kindness smallint, activity smallint, hw smallint, test smallint, done_at timestamp with time zone, updated_at timestamp with time zone, arrived_at timestamp with time zone, excused boolean default false not null, left_at timestamp with time zone);

create table if not exists public.subjects (id integer default nextval('subjects_id_seq'::regclass) not null, name text not null, max_score integer default 5 not null);

create table if not exists public.grades (student_id uuid not null, subject_id integer not null, day date not null, score numeric not null);

create table if not exists public.payments (student_id uuid not null, month date not null, paid boolean default false not null, paid_on date);

create table if not exists public.menu (id bigint default nextval('menu_id_seq'::regclass) not null, day date not null, meal text not null, name text not null, photo text);

create table if not exists public.rep_results (student_id uuid not null, kind text not null, day date not null, score numeric not null);

create table if not exists public.rep_notes (class_id integer not null, kind text not null, day date not null, title text not null);

create table if not exists public.class_images (id bigint default nextval('class_images_id_seq'::regclass) not null, class_id integer not null, caption text, img text not null, created_at timestamp with time zone default now() not null);

create table if not exists public.rep_daily (student_id uuid not null, day date not null, att smallint, hw smallint, test numeric, grade numeric, done_at timestamp with time zone, updated_at timestamp with time zone, excused boolean default false not null);

create table if not exists public.teacher_classes (user_id uuid not null, class_id integer not null, role text default 'fan'::text not null, subject text);

create table if not exists public.books (id bigint generated by default as identity not null, grp smallint not null, class_id bigint, title text not null, path text not null, size bigint, mime text, uploaded_by uuid default auth.uid(), created_at timestamp with time zone default now() not null);

create table if not exists public.feedback (id bigint generated by default as identity not null, user_id uuid default auth.uid() not null, student_id text, student_name text, class_id bigint, parent_name text, phone text, category text default 'Umumiy'::text not null, body text not null, created_at timestamp with time zone default now() not null);

create table if not exists public.tk_config (id integer default 1 not null, token text not null, updated_at timestamp with time zone default now() not null);

create table if not exists public.turnstile_events (id bigint generated by default as identity not null, emp_no text not null, student_id text, ts timestamp with time zone not null, door text default ''::text not null, created_at timestamp with time zone default now() not null);

create table if not exists public.subject_scores (id bigint generated by default as identity not null, student_id uuid not null, day date not null, teacher_id uuid default auth.uid() not null, subject text default ''::text not null, att integer, excused boolean default false not null, hw integer, activity integer, grade integer, updated_at timestamp with time zone default now() not null);

do $x$ begin alter table public.classes add constraint classes_pkey PRIMARY KEY (id); exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.students add constraint students_pkey PRIMARY KEY (id); exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.students add constraint students_class_id_slot_key UNIQUE (class_id, slot); exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.student_private add constraint student_private_pkey PRIMARY KEY (student_id); exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.student_private add constraint student_private_code_key UNIQUE (code); exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.class_codes add constraint class_codes_pkey PRIMARY KEY (class_id); exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.class_codes add constraint class_codes_code_key UNIQUE (code); exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.profiles add constraint profiles_role_check CHECK ((role = ANY (ARRAY['admin'::text, 'teacher'::text, 'parent'::text, 'pending'::text]))); exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.profiles add constraint profiles_pkey PRIMARY KEY (id); exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.daily_scores add constraint daily_scores_att_check CHECK (((att >= 0) AND (att <= 1))); exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.daily_scores add constraint daily_scores_book_check CHECK (((book >= 0) AND (book <= 10))); exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.daily_scores add constraint daily_scores_sport_check CHECK (((sport >= 0) AND (sport <= 10))); exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.daily_scores add constraint daily_scores_behavior_check CHECK (((behavior >= 0) AND (behavior <= 10))); exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.daily_scores add constraint daily_scores_kindness_check CHECK (((kindness >= 0) AND (kindness <= 10))); exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.daily_scores add constraint daily_scores_activity_check CHECK (((activity >= 0) AND (activity <= 10))); exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.daily_scores add constraint daily_scores_pkey PRIMARY KEY (student_id, day); exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.subjects add constraint subjects_pkey PRIMARY KEY (id); exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.grades add constraint grades_pkey PRIMARY KEY (student_id, subject_id, day); exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.payments add constraint payments_pkey PRIMARY KEY (student_id, month); exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.menu add constraint menu_pkey PRIMARY KEY (id); exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.rep_results add constraint rep_results_kind_check CHECK ((kind = ANY (ARRAY['homework'::text, 'test'::text, 'exam'::text]))); exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.rep_results add constraint rep_results_pkey PRIMARY KEY (student_id, kind, day); exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.rep_notes add constraint rep_notes_kind_check CHECK ((kind = ANY (ARRAY['homework'::text, 'test'::text, 'exam'::text]))); exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.rep_notes add constraint rep_notes_pkey PRIMARY KEY (class_id, kind, day); exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.class_images add constraint class_images_pkey PRIMARY KEY (id); exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.rep_daily add constraint rep_daily_att_check CHECK (((att >= 0) AND (att <= 1))); exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.rep_daily add constraint rep_daily_hw_check CHECK (((hw >= 0) AND (hw <= 10))); exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.rep_daily add constraint rep_daily_test_check CHECK (((test >= (0)::numeric) AND (test <= (100)::numeric))); exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.rep_daily add constraint rep_daily_grade_check CHECK (((grade >= (0)::numeric) AND (grade <= (10)::numeric))); exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.rep_daily add constraint rep_daily_pkey PRIMARY KEY (student_id, day); exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.daily_scores add constraint daily_scores_hw_check CHECK (((hw >= 0) AND (hw <= 10))); exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.daily_scores add constraint daily_scores_test_check CHECK (((test >= 0) AND (test <= 10))); exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.teacher_classes add constraint teacher_classes_pkey PRIMARY KEY (user_id, class_id); exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.books add constraint books_grp_check CHECK (((grp >= 1) AND (grp <= 4))); exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.books add constraint books_pkey PRIMARY KEY (id); exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.feedback add constraint feedback_body_check CHECK (((char_length(body) >= 3) AND (char_length(body) <= 2000))); exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.feedback add constraint feedback_pkey PRIMARY KEY (id); exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.tk_config add constraint tk_config_id_check CHECK ((id = 1)); exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.tk_config add constraint tk_config_pkey PRIMARY KEY (id); exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.turnstile_events add constraint turnstile_events_pkey PRIMARY KEY (id); exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.turnstile_events add constraint turnstile_events_emp_no_ts_door_key UNIQUE (emp_no, ts, door); exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.subject_scores add constraint subject_scores_att_check CHECK ((att = ANY (ARRAY[0, 1]))); exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.subject_scores add constraint subject_scores_hw_check CHECK (((hw >= 0) AND (hw <= 5))); exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.subject_scores add constraint subject_scores_activity_check CHECK (((activity >= 0) AND (activity <= 5))); exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.subject_scores add constraint subject_scores_grade_check CHECK (((grade >= 1) AND (grade <= 5))); exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.subject_scores add constraint subject_scores_pkey PRIMARY KEY (id); exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.subject_scores add constraint subject_scores_student_id_day_teacher_id_key UNIQUE (student_id, day, teacher_id); exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.students add constraint students_class_id_fkey FOREIGN KEY (class_id) REFERENCES classes(id) ON DELETE CASCADE; exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.student_private add constraint student_private_student_id_fkey FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE; exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.class_codes add constraint class_codes_class_id_fkey FOREIGN KEY (class_id) REFERENCES classes(id) ON DELETE CASCADE; exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.profiles add constraint profiles_id_fkey FOREIGN KEY (id) REFERENCES auth.users(id) ON DELETE CASCADE; exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.profiles add constraint profiles_class_id_fkey FOREIGN KEY (class_id) REFERENCES classes(id); exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.profiles add constraint profiles_student_id_fkey FOREIGN KEY (student_id) REFERENCES students(id); exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.daily_scores add constraint daily_scores_student_id_fkey FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE; exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.grades add constraint grades_student_id_fkey FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE; exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.grades add constraint grades_subject_id_fkey FOREIGN KEY (subject_id) REFERENCES subjects(id) ON DELETE CASCADE; exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.payments add constraint payments_student_id_fkey FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE; exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.rep_results add constraint rep_results_student_id_fkey FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE; exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.rep_notes add constraint rep_notes_class_id_fkey FOREIGN KEY (class_id) REFERENCES classes(id) ON DELETE CASCADE; exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.class_images add constraint class_images_class_id_fkey FOREIGN KEY (class_id) REFERENCES classes(id) ON DELETE CASCADE; exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.rep_daily add constraint rep_daily_student_id_fkey FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE; exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.teacher_classes add constraint teacher_classes_user_id_fkey FOREIGN KEY (user_id) REFERENCES profiles(id) ON DELETE CASCADE; exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.teacher_classes add constraint teacher_classes_class_id_fkey FOREIGN KEY (class_id) REFERENCES classes(id) ON DELETE CASCADE; exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.books add constraint books_class_id_fkey FOREIGN KEY (class_id) REFERENCES classes(id) ON DELETE CASCADE; exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

do $x$ begin alter table public.subject_scores add constraint subject_scores_student_id_fkey FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE; exception when duplicate_object or duplicate_table or invalid_table_definition then null; end $x$;

CREATE INDEX IF NOT EXISTS daily_scores_day_idx ON public.daily_scores USING btree (day);

CREATE INDEX IF NOT EXISTS daily_scores_student_day_idx ON public.daily_scores USING btree (student_id, day);

CREATE INDEX IF NOT EXISTS rep_daily_day_idx ON public.rep_daily USING btree (day);

CREATE INDEX IF NOT EXISTS rep_daily_student_day_idx ON public.rep_daily USING btree (student_id, day);

CREATE INDEX IF NOT EXISTS students_class_slot_idx ON public.students USING btree (class_id, slot);

CREATE INDEX IF NOT EXISTS payments_student_month_idx ON public.payments USING btree (student_id, month);

CREATE INDEX IF NOT EXISTS payments_month_paid_idx ON public.payments USING btree (month, paid);

CREATE INDEX IF NOT EXISTS teacher_classes_user_idx ON public.teacher_classes USING btree (user_id);

CREATE INDEX IF NOT EXISTS teacher_classes_class_idx ON public.teacher_classes USING btree (class_id);

CREATE INDEX IF NOT EXISTS student_private_student_idx ON public.student_private USING btree (student_id);

CREATE INDEX IF NOT EXISTS student_private_phone_idx ON public.student_private USING btree (parent_phone);

CREATE INDEX IF NOT EXISTS profiles_student_idx ON public.profiles USING btree (student_id);

CREATE INDEX IF NOT EXISTS menu_day_idx ON public.menu USING btree (day);

CREATE INDEX IF NOT EXISTS class_images_class_time_idx ON public.class_images USING btree (class_id, created_at DESC);

CREATE INDEX IF NOT EXISTS daily_scores_day_done_idx ON public.daily_scores USING btree (day, student_id, done_at);

CREATE INDEX IF NOT EXISTS rep_daily_day_done_idx ON public.rep_daily USING btree (day, student_id, done_at);

CREATE INDEX IF NOT EXISTS books_grp_idx ON public.books USING btree (grp, class_id);

CREATE INDEX IF NOT EXISTS feedback_time_idx ON public.feedback USING btree (created_at DESC);

CREATE INDEX IF NOT EXISTS feedback_user_idx ON public.feedback USING btree (user_id, created_at DESC);

CREATE UNIQUE INDEX IF NOT EXISTS students_ext_id_uq ON public.students USING btree (ext_id) WHERE (COALESCE(ext_id, ''::text) <> ''::text);

CREATE INDEX IF NOT EXISTS turnstile_events_ts_idx ON public.turnstile_events USING btree (ts DESC);

CREATE INDEX IF NOT EXISTS subject_scores_day_idx ON public.subject_scores USING btree (day);

CREATE INDEX IF NOT EXISTS subject_scores_student_idx ON public.subject_scores USING btree (student_id, day);

alter sequence public.subjects_id_seq owned by public.subjects.id;

alter sequence public.menu_id_seq owned by public.menu.id;

alter sequence public.class_images_id_seq owned by public.class_images.id;

CREATE OR REPLACE FUNCTION public.rls_auto_enable()
 RETURNS event_trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog'
AS $function$
DECLARE
  cmd record;
  tbl name;
BEGIN
  FOR cmd IN
    SELECT *
    FROM pg_event_trigger_ddl_commands()
    WHERE command_tag IN ('CREATE TABLE', 'CREATE TABLE AS', 'SELECT INTO')
      AND object_type IN ('table','partitioned table')
  LOOP
     IF cmd.schema_name IS NOT NULL AND cmd.schema_name IN ('public') AND cmd.schema_name NOT IN ('pg_catalog','information_schema') AND cmd.schema_name NOT LIKE 'pg_toast%' AND cmd.schema_name NOT LIKE 'pg_temp%' THEN
      BEGIN
        SELECT c.relname INTO tbl FROM pg_catalog.pg_class c WHERE c.oid = cmd.objid;
        EXECUTE format('alter table if exists %I.%I enable row level security', cmd.schema_name, tbl);
        RAISE LOG 'rls_auto_enable: enabled RLS on %', cmd.object_identity;
      EXCEPTION
        WHEN OTHERS THEN
          RAISE LOG 'rls_auto_enable: failed to enable RLS on %', cmd.object_identity;
      END;
     ELSE
        RAISE LOG 'rls_auto_enable: skip % (either system schema or not in enforced list: %.)', cmd.object_identity, cmd.schema_name;
     END IF;
  END LOOP;
END;
$function$
;

CREATE OR REPLACE FUNCTION public.my_role()
 RETURNS text
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$select role from profiles where id=auth.uid()$function$
;

CREATE OR REPLACE FUNCTION public.my_class()
 RETURNS integer
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$select class_id from profiles where id=auth.uid()$function$
;

CREATE OR REPLACE FUNCTION public.my_student()
 RETURNS uuid
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$select student_id from profiles where id=auth.uid()$function$
;

CREATE OR REPLACE FUNCTION public.in_my_class(sid uuid)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select exists(select 1 from students where id=sid and class_id in (select public.my_classes()))$function$
;

CREATE OR REPLACE FUNCTION public.handle_new_user()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$begin insert into profiles(id) values(new.id) on conflict do nothing; return new; end$function$
;

CREATE OR REPLACE FUNCTION public.join_class(p_code text, p_name text)
 RETURNS integer
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare cid int;
begin
  select class_id into cid from class_codes where upper(code)=upper(btrim(p_code));
  if cid is null then raise exception 'Kod noto''g''ri'; end if;
  update profiles set role='teacher', class_id=cid, full_name=coalesce(nullif(btrim(p_name),''),full_name) where id=auth.uid() and role in ('pending','teacher');
  return cid;
end$function$
;

CREATE OR REPLACE FUNCTION public.student_code_status(p_code text)
 RETURNS text
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select coalesce((select case when claimed_by is null then 'free' else 'taken' end from student_private where upper(code)=upper(btrim(p_code))),'none')$function$
;

CREATE OR REPLACE FUNCTION public.claim_student(p_code text)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare sid uuid;
begin
  select student_id into sid from student_private where upper(code)=upper(btrim(p_code)) and (claimed_by is null or claimed_by=auth.uid());
  if sid is null then raise exception 'Kod noto''g''ri yoki band'; end if;
  update student_private set claimed_by=auth.uid() where student_id=sid;
  update profiles set role='parent', student_id=sid where id=auth.uid() and role in ('pending','parent');
  return sid;
end$function$
;

CREATE OR REPLACE FUNCTION public.class_ranking(p_day date)
 RETURNS TABLE(class_id integer, name text, logo text, teacher_name text, students integer, total integer, pct numeric, has boolean)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  with t as (select c.id cid,c.name cname,c.logo clogo,c.teacher_name tname,case when c.grp is not null then 41 else 51 end mx,
    (select count(*) from students s where s.class_id=c.id and btrim(s.full_name)<>'')::int n,
    coalesce((select sum(coalesce(d.att,0)+coalesce(d.book,0)+coalesce(d.behavior,0)+
      case when c.grp is not null then coalesce(d.hw,0)+coalesce(d.test,0) else coalesce(d.sport,0)+coalesce(d.kindness,0)+coalesce(d.activity,0) end)
      from daily_scores d join students s on s.id=d.student_id where s.class_id=c.id and d.day=p_day),0)::int tot,
    exists(select 1 from daily_scores d join students s on s.id=d.student_id where s.class_id=c.id and d.day=p_day) has
    from classes c where c.kind='sinf')
  select cid,cname,clogo,tname,n,tot,case when n>0 then round(tot::numeric/(n*mx)*100,1) else 0 end,has from t
  where public.my_role()='admin' or (public.my_role()='teacher' and cid in (select public.my_classes())) order by has desc,7 desc$function$
;

CREATE OR REPLACE FUNCTION public.my_task_rank(p_from date, p_to date)
 RETURNS TABLE(total integer, class_rank integer, class_size integer, school_rank integer, school_size integer)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  with t as (select s.id sid,s.class_id cid,case when c.grp is null and coalesce(c.grade,99)<=7 then 'p' else 'u' end cat,
      coalesce(sum(coalesce(d.att,0)+coalesce(d.book,0)+coalesce(d.behavior,0)+coalesce(d.sport,0)+coalesce(d.kindness,0)+coalesce(d.activity,0)+coalesce(d.hw,0)+coalesce(d.test,0)),0)::int pts
    from students s join classes c on c.id=s.class_id and c.kind='sinf'
    left join daily_scores d on d.student_id=s.id and d.day between p_from and p_to
    where btrim(s.full_name)<>'' group by s.id,s.class_id,c.grp,c.grade),
  r as (select sid,cat,pts,rank() over(partition by cid order by pts desc) cr,count(*) over(partition by cid) cs,rank() over(partition by cat order by pts desc) sr,count(*) over(partition by cat) ss from t)
  select pts,cr::int,cs::int,sr::int,ss::int from r where sid=public.my_student()$function$
;

CREATE OR REPLACE FUNCTION public.rep_group_ranking(p_from date, p_to date)
 RETURNS TABLE(class_id integer, name text, subject text, students integer, pct numeric, has boolean)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  with sp as (select s.class_id cid,s.id sid,avg(d.att*100.0) a,avg(d.hw*10.0) h,avg(d.test) t,avg(d.grade*10.0) g
    from students s join rep_daily d on d.student_id=s.id and d.day between p_from and p_to where btrim(s.full_name)<>'' group by s.class_id,s.id),
  sr as (select cid,sid,(select avg(v) from unnest(array[a,h,t,g]) v) p from sp)
  select c.id,c.name,c.subject,(select count(*) from students s where s.class_id=c.id and btrim(s.full_name)<>'')::int,
    coalesce(round((select avg(p) from sr where sr.cid=c.id),1),0),exists(select 1 from sr where sr.cid=c.id)
  from classes c where c.kind='rep' and (public.my_role()='admin' or (public.my_role()='teacher' and c.id in (select public.my_classes()))) order by 6 desc,5 desc$function$
;

CREATE OR REPLACE FUNCTION public.norm_phone(t text)
 RETURNS text
 LANGUAGE sql
 IMMUTABLE
AS $function$select right(regexp_replace(coalesce(t,''),'\D','','g'),9)$function$
;

CREATE OR REPLACE FUNCTION public.my_pkind()
 RETURNS text
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select case when c.kind='sinf' and c.grp is null and coalesce(c.grade,99)<=7 then 'p' else 'u' end
  from profiles p join students s on s.id=p.student_id join classes c on c.id=s.class_id where p.id=auth.uid()$function$
;

CREATE OR REPLACE FUNCTION public.phone_status(p_phone text)
 RETURNS text
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select case when not exists(select 1 from student_private where norm_phone(parent_phone)=norm_phone(p_phone) and length(norm_phone(p_phone))=9) then 'none'
              when exists(select 1 from student_private where norm_phone(parent_phone)=norm_phone(p_phone) and claimed_by is null) then 'free' else 'taken' end$function$
;

CREATE OR REPLACE FUNCTION public.register_parent(p_name text, p_phone text)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare ph text:=norm_phone(p_phone); fst uuid;
begin
  if length(ph)<9 then raise exception 'Telefon raqam noto''g''ri'; end if;
  select sp.student_id into fst from student_private sp join students s on s.id=sp.student_id
    where norm_phone(sp.parent_phone)=ph and (sp.claimed_by is null or sp.claimed_by=auth.uid()) order by s.class_id,s.slot limit 1;
  if fst is null then raise exception 'Bu telefon raqam maktab ro''yxatida yo''q. Sinf rahbariga murojaat qiling'; end if;
  update student_private set claimed_by=auth.uid() where norm_phone(parent_phone)=ph and claimed_by is null;
  update profiles set role='parent',student_id=fst,phone=ph,full_name=coalesce(nullif(btrim(p_name),''),full_name) where id=auth.uid() and role in ('pending','parent');
  return fst;
end$function$
;

CREATE OR REPLACE FUNCTION public.my_kids()
 RETURNS TABLE(id uuid, full_name text, class_id integer)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select s.id,s.full_name,s.class_id from student_private sp join students s on s.id=sp.student_id where sp.claimed_by=auth.uid() order by s.class_id,s.slot$function$
;

CREATE OR REPLACE FUNCTION public.switch_kid(p_id uuid)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if not exists(select 1 from student_private where student_id=p_id and claimed_by=auth.uid()) then raise exception 'Ruxsat yo''q'; end if;
  update profiles set student_id=p_id where id=auth.uid();
end$function$
;

CREATE OR REPLACE FUNCTION public.rep_my_rank(p_from date, p_to date)
 RETURNS TABLE(days integer, present integer, avg_hw numeric, avg_test numeric, avg_grade numeric, rank integer, size integer)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  with g as (select s.id sid,count(r.day)::int dd,count(*) filter(where r.att=1)::int pr,round(avg(r.hw),1) h,round(avg(r.test),1) t,round(avg(r.grade),1) gr
    from students s left join rep_daily r on r.student_id=s.id and r.day between p_from and p_to
    where btrim(s.full_name)<>'' and s.class_id=(select class_id from students where id=public.my_student()) group by s.id),
  k as (select *,rank() over(order by coalesce(gr,0) desc) rk,count(*) over() sz from g)
  select dd,pr,h,t,gr,rk::int,sz::int from k where sid=public.my_student()$function$
;

CREATE OR REPLACE FUNCTION public.my_classes()
 RETURNS SETOF integer
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select class_id from teacher_classes where user_id=auth.uid()$function$
;

CREATE OR REPLACE FUNCTION public.sp_phone_change()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if old.claimed_by is not null and public.norm_phone(new.parent_phone)<>public.norm_phone(old.parent_phone) then
    update profiles set student_id=null,role='pending' where id=old.claimed_by and role='parent' and student_id=old.student_id;
    new.claimed_by:=null;
  end if;
  return new;
end$function$
;

CREATE OR REPLACE FUNCTION public.yk_role()
 RETURNS text
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select role from public.profiles where id = auth.uid()
$function$
;

CREATE OR REPLACE FUNCTION public.yk_mark_done()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare g text; done boolean;
begin
  new.updated_at := now();
  if tg_table_name = 'rep_daily' then
    done := new.att is not null and (new.att = 0 or (new.hw is not null and new.test is not null and new.grade is not null));
  else
    select c.grp into g from public.students s join public.classes c on c.id = s.class_id where s.id = new.student_id;
    if coalesce(g, '') <> '' then
      -- 3-guruh: davomat, uyga vazifa, sinfdagi faollik, tartib-intizom
      done := new.att is not null and (new.att = 0 or (new.hw is not null and new.activity is not null and new.behavior is not null));
    else
      done := new.att is not null and (new.att = 0 or (new.book is not null and new.sport is not null and new.behavior is not null
              and new.kindness is not null and new.activity is not null));
    end if;
  end if;
  if not done then new.done_at := null;
  elsif new.done_at is null then new.done_at := now();
  end if;
  return new;
end $function$
;

CREATE OR REPLACE FUNCTION public.teacher_rating(p_from date, p_to date)
 RETURNS TABLE(user_id uuid, full_name text, phone text, classes text, class_days integer, on_time integer, late integer, missed integer, score integer)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
with nowt as (select (now() at time zone 'Asia/Tashkent') t),
cut as (  -- bugungi kun faqat 21:00 dan keyin hisoblanadi
  select case when (select t from nowt)::time >= time '21:00' then (select t from nowt)::date
              else (select t from nowt)::date - 1 end as last_day
),
cls as (
  select c.id, c.name, (c.kind is distinct from 'rep' and coalesce(c.grp, '') = '') as is_main from public.classes c
),
st as (select s.id, s.class_id from public.students s where coalesce(btrim(s.full_name), '') <> ''),
sd as (  -- maktab ish kunlari: asosiy sinflarning birortasida baho bor kunlar
  select distinct ds.day from public.daily_scores ds
    join public.students s on s.id = ds.student_id join cls c on c.id = s.class_id and c.is_main
   where ds.day between p_from and least(p_to, (select last_day from cut))
),
cday as (
  select c.id as class_id, sd.day from cls c join sd on c.is_main
  union
  select s.class_id, ds.day from public.daily_scores ds join public.students s on s.id = ds.student_id
    join cls c on c.id = s.class_id and not c.is_main
   where ds.day between p_from and least(p_to, (select last_day from cut))
  union
  select s.class_id, r.day from public.rep_daily r join public.students s on s.id = r.student_id
   where r.day between p_from and least(p_to, (select last_day from cut))
),
rws as (
  select student_id, day, done_at from public.daily_scores where day between p_from and p_to
  union all
  select student_id, day, done_at from public.rep_daily where day between p_from and p_to
),
cstat as (
  select cd.class_id, cd.day, count(st.id) as n,
         count(r.student_id) filter (where r.done_at is not null) as done,
         count(r.student_id) filter (where r.done_at <= ((cd.day + time '21:00') at time zone 'Asia/Tashkent')) as ok
    from cday cd join st on st.class_id = cd.class_id
    left join rws r on r.student_id = st.id and r.day = cd.day
   group by cd.class_id, cd.day
),
tc as (
  select t.user_id, t.class_id from public.teacher_classes t
   where public.yk_role() = 'admin' or t.user_id = auth.uid()
)
select p.id, p.full_name, p.phone,
       (select string_agg(c.name, ', ' order by c.name) from tc t2 join public.classes c on c.id = t2.class_id where t2.user_id = p.id),
       count(cs.class_id)::int,
       (count(cs.class_id) filter (where cs.ok = cs.n))::int,
       (count(cs.class_id) filter (where cs.done = cs.n and cs.ok < cs.n))::int,
       (count(cs.class_id) filter (where cs.done < cs.n))::int,
       greatest(0, 100 - 2 * (count(cs.class_id) filter (where cs.done = cs.n and cs.ok < cs.n))
                       - 5 * (count(cs.class_id) filter (where cs.done < cs.n)))::int
  from public.profiles p
  join (select distinct user_id from tc) u on u.user_id = p.id
  left join tc on tc.user_id = p.id
  left join cstat cs on cs.class_id = tc.class_id
 group by p.id, p.full_name, p.phone
 order by 9 desc, 6 desc, 2
$function$
;

CREATE OR REPLACE FUNCTION public.yk_norm(t text)
 RETURNS text
 LANGUAGE sql
 IMMUTABLE
AS $function$
  select array_to_string(array(
    select w from unnest(string_to_array(regexp_replace(lower(coalesce(t, '')), '[^[:alnum:] ]', '', 'g'), ' ')) w
     where w <> '' order by w), ' ')
$function$
;

CREATE OR REPLACE FUNCTION public.tk_push(p_token text, p_events jsonb)
 RETURNS integer
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare e record; sid public.students.id%type; cid bigint; eid bigint; lt timestamp; n int := 0;
begin
  if not exists (select 1 from public.tk_config where token = p_token) then
    raise exception 'Kalit noto''g''ri' using errcode = '28000';
  end if;
  for e in select * from jsonb_to_recordset(p_events) as x(emp text, ts timestamptz, door text) loop
    continue when coalesce(e.emp, '') = '' or e.ts is null;
    select s.id, s.class_id into sid, cid from public.students s join public.classes c on c.id = s.class_id
     where s.ext_id = e.emp and c.kind is distinct from 'rep' and coalesce(c.grp, '') = '' limit 1;
    insert into public.turnstile_events (emp_no, student_id, ts, door)
    values (e.emp, sid::text, e.ts, coalesce(e.door, '')) on conflict do nothing returning id into eid;
    if eid is not null and sid is not null and public.yk_tk_class(cid) then
      lt := e.ts at time zone 'Asia/Tashkent';
      if lt::time <= time '09:30' then
        insert into public.daily_scores (student_id, day, att, excused, arrived_at) values (sid, lt::date, 1, false, e.ts)
        on conflict (student_id, day) do update
          set att = 1, excused = false, arrived_at = least(coalesce(public.daily_scores.arrived_at, excluded.arrived_at), excluded.arrived_at);
        n := n + 1;
      elsif lt::time >= time '16:40' then
        insert into public.daily_scores (student_id, day, left_at) values (sid, lt::date, e.ts)
        on conflict (student_id, day) do update
          set left_at = greatest(coalesce(public.daily_scores.left_at, excluded.left_at), excluded.left_at);
        n := n + 1;
      end if;
    end if;
    sid := null; cid := null; eid := null;
  end loop;
  return n;
end $function$
;

CREATE OR REPLACE FUNCTION public.tk_map(p_token text, p_people jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare linked int; already int; miss jsonb;
begin
  if not exists (select 1 from public.tk_config where token = p_token) then
    raise exception 'Kalit noto''g''ri' using errcode = '28000';
  end if;
  create temp table if not exists tk_p (emp text primary key, name text, n text) on commit drop;
  truncate tk_p;
  insert into tk_p
  select distinct on (x.emp) x.emp, x.name, public.yk_norm3(x.name)
    from jsonb_to_recordset(p_people) as x(emp text, name text)
   where coalesce(x.emp, '') <> ''
  on conflict do nothing;

  -- allaqachon bog'langanlar
  delete from tk_p p using public.students s where s.ext_id = p.emp;
  get diagnostics already = row_count;

  -- bog'lanmagan asosiy sinf o'quvchilari: to'liq ismi va otasining ismisiz ko'rinishi
  create temp table if not exists tk_s (id text, n text) on commit drop;
  truncate tk_s;
  insert into tk_s
  select distinct x.id, x.n from (
    select s.id::text id, public.yk_norm3(s.full_name) n, s.full_name
      from public.students s join public.classes c on c.id = s.class_id
     where c.kind is distinct from 'rep' and coalesce(c.grp, '') = '' and coalesce(s.ext_id, '') = ''
       and coalesce(s.full_name, '') <> ''
    union all
    select s.id::text, public.yk_norm3(public.yk_first2(s.full_name)), s.full_name
      from public.students s join public.classes c on c.id = s.class_id
     where c.kind is distinct from 'rep' and coalesce(c.grp, '') = '' and coalesce(s.ext_id, '') = ''
       and coalesce(s.full_name, '') <> '') x
   where x.n <> '';

  -- moslar: shaxsga aynan bitta o'quvchi va o'quvchiga aynan bitta shaxs to'g'ri kelsa — bog'lanadi
  with m as (select distinct p.emp, s.id from tk_p p join tk_s s on s.n = p.n where p.n <> ''),
       pc as (select emp, count(*) c, min(id) id from m group by emp),
       sc as (select id, count(*) c from m group by id),
       ok as (select pc.emp, pc.id from pc join sc on sc.id = pc.id where pc.c = 1 and sc.c = 1),
       u as (update public.students st set ext_id = ok.emp from ok where st.id::text = ok.id returning ok.emp)
  select count(*) into linked from u;

  -- yangi bog'langanlarning shu kungacha hisobga olinmagan o'tishlari: 09:30 gacha — kelish, 16:40 dan keyin — ketish
  -- (1–2-sinflar turniket bo'yicha hisoblanmaydi — ular turniketsiz binoda o'qiydi)
  if linked > 0 then
    update public.turnstile_events e set student_id = s.id::text
      from public.students s join public.classes c on c.id = s.class_id
     where e.student_id is null and s.ext_id = e.emp_no
       and c.kind is distinct from 'rep' and coalesce(c.grp, '') = '';
    insert into public.daily_scores (student_id, day, att, excused, arrived_at)
    select s.id, (e.ts at time zone 'Asia/Tashkent')::date, 1, false, min(e.ts)
      from public.turnstile_events e
      join public.students s on s.id::text = e.student_id
      join tk_p p on p.emp = e.emp_no
     where public.yk_tk_class(s.class_id) and (e.ts at time zone 'Asia/Tashkent')::time <= time '09:30'
     group by s.id, (e.ts at time zone 'Asia/Tashkent')::date
    on conflict (student_id, day) do update
      set att = 1, excused = false,
          arrived_at = least(coalesce(public.daily_scores.arrived_at, excluded.arrived_at), excluded.arrived_at);
    insert into public.daily_scores (student_id, day, left_at)
    select s.id, (e.ts at time zone 'Asia/Tashkent')::date, max(e.ts)
      from public.turnstile_events e
      join public.students s on s.id::text = e.student_id
      join tk_p p on p.emp = e.emp_no
     where public.yk_tk_class(s.class_id) and (e.ts at time zone 'Asia/Tashkent')::time >= time '16:40'
     group by s.id, (e.ts at time zone 'Asia/Tashkent')::date
    on conflict (student_id, day) do update
      set left_at = greatest(coalesce(public.daily_scores.left_at, excluded.left_at), excluded.left_at);
  end if;

  select coalesce(jsonb_agg(jsonb_build_object('emp', p.emp, 'name', p.name,
           'sabab', case when coalesce(pc.c, 0) = 0 then 'topilmadi'
                         when pc.c > 1 then 'bir xil ism ' || pc.c || ' ta'
                         else 'turniketda bir xil ism bir necha marta' end)), '[]'::jsonb)
    into miss
    from tk_p p
    left join (select p2.emp, count(distinct s.id) c from tk_p p2 join tk_s s on s.n = p2.n and p2.n <> '' group by p2.emp) pc on pc.emp = p.emp
   where not exists (select 1 from public.students s where s.ext_id = p.emp);

  return jsonb_build_object('boglandi', linked, 'oldin_boglangan', already, 'boglanmadi', miss);
end $function$
;

CREATE OR REPLACE FUNCTION public.parent_overview(p_from date)
 RETURNS TABLE(id text, full_name text, class_id text, today jsonb, recent jsonb, pays jsonb, first_day date)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  with t as (select (now() at time zone 'Asia/Tashkent')::date as d)
  select k.id::text, k.full_name::text, k.class_id::text,
         coalesce((select to_jsonb(s) from public.daily_scores s where s.student_id = k.id and s.day = t.d),
                  (select to_jsonb(r) from public.rep_daily r where r.student_id = k.id and r.day = t.d)),
         coalesce((select jsonb_agg(to_jsonb(s) order by s.day desc) from public.daily_scores s where s.student_id = k.id and s.day between t.d - 2 and t.d), '[]'::jsonb)
         || coalesce((select jsonb_agg(to_jsonb(r) order by r.day desc) from public.rep_daily r where r.student_id = k.id and r.day between t.d - 2 and t.d), '[]'::jsonb),
         coalesce((select jsonb_agg(jsonb_build_object('month', p.month, 'paid', p.paid, 'paid_on', p.paid_on) order by p.month)
                     from public.payments p where p.student_id = k.id and p.month >= p_from), '[]'::jsonb),
         (select min(s.day) from public.daily_scores s where s.student_id = k.id and s.day >= p_from)
    from public.my_kids() k, t
   order by k.full_name
$function$
;

CREATE OR REPLACE FUNCTION public.yk_can_class(p_class bigint)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select public.yk_role() = 'admin'
      or exists (select 1 from public.teacher_classes t where t.user_id = auth.uid() and t.class_id = p_class and t.role = 'rahbar')
      or (exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'teacher' and p.class_id = p_class)
          and not exists (select 1 from public.teacher_classes t where t.user_id = auth.uid() and t.class_id = p_class))
$function$
;

CREATE OR REPLACE FUNCTION public.set_student_name(p_id text, p_name text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v public.students.id%type := p_id; cid bigint;
begin
  select class_id into cid from public.students where id = v;
  if cid is null then raise exception 'O''quvchi topilmadi'; end if;
  if not public.yk_can_class(cid) then raise exception 'Bu sinfga ruxsatingiz yo''q' using errcode = '42501'; end if;
  update public.students set full_name = left(btrim(coalesce(p_name, '')), 120) where id = v;
end $function$
;

CREATE OR REPLACE FUNCTION public.add_student(p_class bigint)
 RETURNS text
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare n int; sid public.students.id%type; sid_auto boolean;
begin
  if not public.yk_can_class(p_class) then raise exception 'Bu sinfga ruxsatingiz yo''q' using errcode = '42501'; end if;
  select coalesce(max(slot), 0) into n from public.students where class_id = p_class;
  if n >= 60 then raise exception 'Sinfda 60 tadan ortiq o''quvchi bo''lmaydi'; end if;
  select column_default is not null or is_identity = 'YES' into sid_auto from information_schema.columns
   where table_schema = 'public' and table_name = 'students' and column_name = 'id';
  if sid_auto then
    insert into public.students (class_id, slot, full_name) values (p_class, n + 1, '') returning id into sid;
  else
    execute 'insert into public.students (id, class_id, slot, full_name) select coalesce(max(id), 0) + 1, $1, $2, '''' from public.students returning id'
      into sid using p_class, n + 1;
  end if;
  insert into public.student_private (student_id, code) values (sid, upper(substr(md5(random()::text || sid::text), 1, 6)));
  return sid::text;
end $function$
;

CREATE OR REPLACE FUNCTION public.set_parent_phone(p_id text, p_phone text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v public.students.id%type := p_id; cid bigint; ph text := btrim(coalesce(p_phone, '')); n int;
begin
  select class_id into cid from public.students where id = v;
  if cid is null then raise exception 'O''quvchi topilmadi'; end if;
  if not public.yk_can_class(cid) then
    raise exception 'Telefon raqamni faqat sinf rahbari yoki admin kiritadi' using errcode = '42501';
  end if;
  n := length(regexp_replace(ph, '\D', '', 'g'));
  if ph <> '' and n not in (9, 12) then
    raise exception 'Telefon raqam noto''g''ri: +998 90 123 45 67 ko''rinishida yozing';
  end if;
  update public.student_private set parent_phone = ph where student_id = v;
  if not found then
    insert into public.student_private (student_id, code, parent_phone)
    values (v, upper(substr(md5(random()::text || p_id), 1, 6)), ph);
  end if;
end $function$
;

CREATE OR REPLACE FUNCTION public.my_month_stats(p_from date, p_to date)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare kid public.students.id%type; cid bigint; g1 boolean; res jsonb;
begin
  select p.student_id into kid from public.profiles p where p.id = auth.uid();
  if kid is null then return null; end if;
  select s.class_id into cid from public.students s where s.id = kid;
  g1 := public.yk_g1(cid);
  with st as (select s.id from public.students s where s.class_id = cid and coalesce(btrim(s.full_name), '') <> ''),
  t as (
    select st.id,
           count(*) filter (where d.att = 1) as att, coalesce(sum(d.book), 0) as book, coalesce(sum(d.sport), 0) as sport,
           coalesce(sum(d.behavior), 0) as behavior, coalesce(sum(d.kindness), 0) as kindness, coalesce(sum(d.activity), 0) as activity,
           coalesce(sum(public.yk_day_total(g1, d.att, d.book, d.sport, d.behavior, d.kindness, d.activity)), 0) as total
      from st left join public.daily_scores d on d.student_id = st.id and d.day between p_from and p_to
     group by st.id),
  r as (
    select t.*, rank() over (order by att desc) r_att, rank() over (order by book desc) r_book, rank() over (order by sport desc) r_sport,
           rank() over (order by behavior desc) r_behavior, rank() over (order by kindness desc) r_kindness,
           rank() over (order by activity desc) r_activity, count(*) over () size
      from t)
  select jsonb_build_object('size', size, 'total', total,
           'v', jsonb_build_object('att', att, 'book', book, 'sport', sport, 'behavior', behavior, 'kindness', kindness, 'activity', activity),
           'r', jsonb_build_object('att', r_att, 'book', r_book, 'sport', r_sport, 'behavior', r_behavior, 'kindness', r_kindness, 'activity', r_activity))
    into res from r where r.id = kid;
  return res;
end $function$
;

CREATE OR REPLACE FUNCTION public.yk_ss_touch()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
begin new.updated_at := now(); return new; end $function$
;

CREATE OR REPLACE FUNCTION public.parent_subjects(p_from date, p_to date)
 RETURNS TABLE(student_id text, day date, subject text, att integer, excused boolean, hw integer, activity integer, grade integer)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select ss.student_id::text, ss.day, coalesce(nullif(ss.subject, ''), p.full_name, 'Fan'),
         ss.att, ss.excused, ss.hw, ss.activity, ss.grade
    from public.subject_scores ss
    join public.my_kids() k on k.id = ss.student_id
    left join public.profiles p on p.id = ss.teacher_id
   where ss.day between p_from and p_to
   order by ss.day desc, 3
$function$
;

CREATE OR REPLACE FUNCTION public.set_teacher_name(p_id uuid, p_name text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare old text; n text := left(btrim(coalesce(p_name, '')), 80);
begin
  if public.yk_role() <> 'admin' then raise exception 'Faqat admin o''zgartiradi' using errcode = '42501'; end if;
  if n = '' then raise exception 'Ism-familiya bo''sh bo''lmasin'; end if;
  select full_name into old from public.profiles where id = p_id and role = 'teacher';
  if not found then raise exception 'O''qituvchi topilmadi'; end if;
  update public.profiles set full_name = n where id = p_id;
  -- Sinf kartochkasidagi o'qituvchi nomi ham yangilanadi (eski nom bilan yozilgan bo'lsa)
  if coalesce(old, '') <> '' then
    update public.classes set teacher_name = n where teacher_name = old;
  end if;
end $function$
;

CREATE OR REPLACE FUNCTION public.admin_set_password(p_id uuid, p_pw text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions', 'auth'
AS $function$
begin
  if public.yk_role() <> 'admin' then raise exception 'Faqat admin o''zgartiradi' using errcode = '42501'; end if;
  if length(coalesce(p_pw, '')) < 6 then raise exception 'Parol kamida 6 belgidan iborat bo''lsin'; end if;
  if not exists (select 1 from public.profiles where id = p_id and role = 'teacher') then
    raise exception 'O''qituvchi topilmadi';
  end if;
  update auth.users set encrypted_password = extensions.crypt(p_pw, extensions.gen_salt('bf')), updated_at = now()
   where id = p_id;
  if not found then raise exception 'Akkaunt topilmadi'; end if;
end $function$
;

CREATE OR REPLACE FUNCTION public.class_month_totals(p_class bigint, p_from date)
 RETURNS TABLE(student_id text, month date, total integer, att integer, book integer, sport integer, behavior integer, kindness integer, activity integer)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare g1 boolean := public.yk_g1(p_class);
begin
  if not (public.yk_role() = 'admin'
          or exists (select 1 from public.teacher_classes t where t.user_id = auth.uid() and t.class_id = p_class)
          or exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'teacher' and p.class_id = p_class)) then
    raise exception 'Bu sinfga ruxsatingiz yo''q' using errcode = '42501';
  end if;
  return query
  select d.student_id::text, date_trunc('month', d.day)::date,
         sum(public.yk_day_total(g1, d.att, d.book, d.sport, d.behavior, d.kindness, d.activity))::int,
         (count(*) filter (where d.att = 1))::int, coalesce(sum(d.book), 0)::int, coalesce(sum(d.sport), 0)::int,
         coalesce(sum(d.behavior), 0)::int, coalesce(sum(d.kindness), 0)::int, coalesce(sum(d.activity), 0)::int
    from public.daily_scores d join public.students s on s.id = d.student_id
   where s.class_id = p_class and d.day >= p_from
   group by 1, 2;
end $function$
;

CREATE OR REPLACE FUNCTION public.my_month_totals(p_from date)
 RETURNS TABLE(month date, total integer)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  with k as (select s.id, public.yk_g1(s.class_id) g1 from public.students s
              where s.id = (select p.student_id from public.profiles p where p.id = auth.uid()))
  select date_trunc('month', d.day)::date, sum(public.yk_day_total(k.g1, d.att, d.book, d.sport, d.behavior, d.kindness, d.activity))::int
    from public.daily_scores d join k on k.id = d.student_id
   where d.day >= p_from group by 1 order by 1
$function$
;

CREATE OR REPLACE FUNCTION public.yk_g1(p_class bigint)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select coalesce((select c.kind is distinct from 'rep' and coalesce(c.grp, '') = ''
                          and coalesce(c.subject, '') !~* '^(arab|koreys)'
                          and coalesce(c.grade, nullif(substring(c.name from '^\s*(\d+)'), '')::int) = 1
                     from public.classes c where c.id = p_class), false)
$function$
;

CREATE OR REPLACE FUNCTION public.yk_day_total(g1 boolean, att integer, book integer, sport integer, behavior integer, kindness integer, activity integer)
 RETURNS integer
 LANGUAGE sql
 IMMUTABLE
AS $function$
  select (case when att = 1 then 1 else 0 end)
       + case when g1 then round((coalesce(sport, 0) + coalesce(behavior, 0) + coalesce(kindness, 0) + coalesce(activity, 0)) * 1.25)::int
              else coalesce(book, 0) + coalesce(sport, 0) + coalesce(behavior, 0) + coalesce(kindness, 0) + coalesce(activity, 0) end
$function$
;

CREATE OR REPLACE FUNCTION public.class_ranking2(p_day date)
 RETURNS TABLE(class_id bigint, students integer, marked integer, total integer, pct numeric)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if coalesce(public.yk_role(), '') not in ('admin', 'teacher') then
    raise exception 'Ruxsat yo''q' using errcode = '42501';
  end if;
  return query
  with c as (
    select cl.id, cl.kind = 'rep' as rep, coalesce(cl.grp, '') <> '' or coalesce(cl.subject, '') ~* '^(arab|koreys)' as grp,
           public.yk_g1(cl.id) as g1,
           (select count(*) from public.students s where s.class_id = cl.id and coalesce(btrim(s.full_name), '') <> '')::int as n
      from public.classes cl),
  d as (
    select s.class_id, count(*)::int as m,
           sum(case when c.grp then (case when x.att = 1 then 1 else 0 end) + coalesce(x.hw, 0) + coalesce(x.activity, 0) + coalesce(x.behavior, 0)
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
              else round(d.t * 100.0 / (c.n * case when c.grp then 16 else 51 end), 1) end
    from c left join d on d.class_id = c.id left join r on r.class_id = c.id;
end $function$
;

CREATE OR REPLACE FUNCTION public.yk_norm2(t text)
 RETURNS text
 LANGUAGE sql
 IMMUTABLE
AS $function$
  select public.yk_norm(
    replace(replace(replace(replace(replace(replace(replace(
      translate(lower(coalesce(t,'')), 'ıöüёʻʼ’`''‘', 'ioue'),
      'dj','j'), 'kh','h'), 'x','h'), 'yi','i'), 'iy','i'), 'ya','a'), 'yu','u'))
$function$
;

CREATE OR REPLACE FUNCTION public.yk_norm3(t text)
 RETURNS text
 LANGUAGE sql
 IMMUTABLE
AS $function$
  select public.yk_norm(
    replace(replace(replace(replace(replace(replace(replace(replace(replace(
    replace(replace(replace(
      regexp_replace(regexp_replace(
        translate(lower(coalesce(t,'')), 'şçòõöóıüğģёʻʼ’`‘''', 'SCUUUUiuggeAAAAAA'),
        'oA', 'U', 'g'), 'gA', 'g', 'g'),
      'A',''), 'S','sh'), 'C','ch'), 'U','u'), 'dj','j'), 'kh','h'), 'x','h'),
      'yi','i'), 'iy','i'), 'ya','a'), 'yu','u'), '''', ''))
$function$
;

CREATE OR REPLACE FUNCTION public.yk_first2(t text)
 RETURNS text
 LANGUAGE sql
 IMMUTABLE
AS $function$
  select array_to_string((regexp_split_to_array(trim(coalesce(t,'')), '\s+'))[1:2], ' ')
$function$
;

CREATE OR REPLACE FUNCTION public.yk_tk_class(p_class bigint)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select coalesce((select c.kind is distinct from 'rep' and coalesce(c.grp, '') = ''
                          and coalesce(c.subject, '') !~* '^(arab|koreys)'
                          and coalesce(c.grade, nullif(substring(c.name from '^\s*(\d+)'), '')::int, 0) not in (1, 2)
                     from public.classes c where c.id = p_class), false)
$function$
;

CREATE OR REPLACE FUNCTION public.yk_sync_tname()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if new.full_name is distinct from old.full_name and coalesce(btrim(new.full_name), '') <> '' then
    update public.classes c set teacher_name = new.full_name
     where c.id in (select t.class_id from public.teacher_classes t where t.user_id = new.id and t.role = 'rahbar')
        or (coalesce(old.full_name, '') <> '' and c.teacher_name = old.full_name);
  end if;
  return new;
end $function$
;

CREATE OR REPLACE FUNCTION public.yk_sync_tname_tc()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if new.role = 'rahbar' then
    update public.classes set teacher_name = p.full_name
      from public.profiles p where p.id = new.user_id and coalesce(btrim(p.full_name), '') <> '' and classes.id = new.class_id;
  end if;
  return new;
end $function$
;

alter table public.classes enable row level security;

alter table public.students enable row level security;

alter table public.student_private enable row level security;

alter table public.class_codes enable row level security;

alter table public.profiles enable row level security;

alter table public.daily_scores enable row level security;

alter table public.subjects enable row level security;

alter table public.grades enable row level security;

alter table public.payments enable row level security;

alter table public.menu enable row level security;

alter table public.rep_results enable row level security;

alter table public.rep_notes enable row level security;

alter table public.class_images enable row level security;

alter table public.rep_daily enable row level security;

alter table public.teacher_classes enable row level security;

alter table public.books enable row level security;

alter table public.feedback enable row level security;

alter table public.tk_config enable row level security;

alter table public.turnstile_events enable row level security;

alter table public.subject_scores enable row level security;

drop policy if exists books_add on public.books; create policy books_add on public.books as PERMISSIVE for INSERT to authenticated with check ((yk_role() = ANY (ARRAY['admin'::text, 'teacher'::text])));

drop policy if exists books_del on public.books; create policy books_del on public.books as PERMISSIVE for DELETE to authenticated using (((yk_role() = 'admin'::text) OR (uploaded_by = auth.uid())));

drop policy if exists books_read on public.books; create policy books_read on public.books as PERMISSIVE for SELECT to authenticated using (true);

drop policy if exists c_admin on public.classes; create policy c_admin on public.classes as PERMISSIVE for ALL to authenticated using ((my_role() = 'admin'::text)) with check ((my_role() = 'admin'::text));

drop policy if exists c_read on public.classes; create policy c_read on public.classes as PERMISSIVE for SELECT to authenticated using (true);

drop policy if exists cc_admin on public.class_codes; create policy cc_admin on public.class_codes as PERMISSIVE for ALL to authenticated using ((my_role() = 'admin'::text)) with check ((my_role() = 'admin'::text));

drop policy if exists ci_admin on public.class_images; create policy ci_admin on public.class_images as PERMISSIVE for ALL to authenticated using ((my_role() = 'admin'::text)) with check ((my_role() = 'admin'::text));

drop policy if exists ci_teacher on public.class_images; create policy ci_teacher on public.class_images as PERMISSIVE for ALL to authenticated using (((my_role() = 'teacher'::text) AND (class_id IN ( SELECT my_classes() AS my_classes)))) with check (((my_role() = 'teacher'::text) AND (class_id IN ( SELECT my_classes() AS my_classes))));

drop policy if exists d_admin on public.daily_scores; create policy d_admin on public.daily_scores as PERMISSIVE for ALL to authenticated using ((my_role() = 'admin'::text)) with check ((my_role() = 'admin'::text));

drop policy if exists d_parent on public.daily_scores; create policy d_parent on public.daily_scores as PERMISSIVE for SELECT to authenticated using ((student_id = my_student()));

drop policy if exists d_teacher on public.daily_scores; create policy d_teacher on public.daily_scores as PERMISSIVE for ALL to authenticated using (((my_role() = 'teacher'::text) AND in_my_class(student_id))) with check (((my_role() = 'teacher'::text) AND in_my_class(student_id)));

drop policy if exists darsliklar_add on storage.objects; create policy darsliklar_add on storage.objects as PERMISSIVE for INSERT to authenticated with check (((bucket_id = 'darsliklar'::text) AND (yk_role() = ANY (ARRAY['admin'::text, 'teacher'::text]))));

drop policy if exists darsliklar_del on storage.objects; create policy darsliklar_del on storage.objects as PERMISSIVE for DELETE to authenticated using (((bucket_id = 'darsliklar'::text) AND ((yk_role() = 'admin'::text) OR (owner = auth.uid()))));

drop policy if exists darsliklar_read on storage.objects; create policy darsliklar_read on storage.objects as PERMISSIVE for SELECT to authenticated using ((bucket_id = 'darsliklar'::text));

drop policy if exists feedback_add on public.feedback; create policy feedback_add on public.feedback as PERMISSIVE for INSERT to authenticated with check (((user_id = auth.uid()) AND (yk_role() = 'parent'::text) AND (( SELECT count(*) AS count
   FROM feedback f
  WHERE ((f.user_id = auth.uid()) AND (f.created_at > (now() - '1 day'::interval)))) < 5)));

drop policy if exists feedback_del on public.feedback; create policy feedback_del on public.feedback as PERMISSIVE for DELETE to authenticated using ((yk_role() = 'admin'::text));

drop policy if exists feedback_read on public.feedback; create policy feedback_read on public.feedback as PERMISSIVE for SELECT to authenticated using (((user_id = auth.uid()) OR (yk_role() = 'admin'::text)));

drop policy if exists g_admin on public.grades; create policy g_admin on public.grades as PERMISSIVE for ALL to authenticated using ((my_role() = 'admin'::text)) with check ((my_role() = 'admin'::text));

drop policy if exists g_parent on public.grades; create policy g_parent on public.grades as PERMISSIVE for SELECT to authenticated using ((student_id = my_student()));

drop policy if exists g_teacher on public.grades; create policy g_teacher on public.grades as PERMISSIVE for ALL to authenticated using (((my_role() = 'teacher'::text) AND in_my_class(student_id))) with check (((my_role() = 'teacher'::text) AND in_my_class(student_id)));

drop policy if exists m_admin on public.menu; create policy m_admin on public.menu as PERMISSIVE for ALL to authenticated using ((my_role() = 'admin'::text)) with check ((my_role() = 'admin'::text));

drop policy if exists m_read on public.menu; create policy m_read on public.menu as PERMISSIVE for SELECT to authenticated using (((my_role() = ANY (ARRAY['admin'::text, 'teacher'::text])) OR ((my_role() = 'parent'::text) AND (my_pkind() = 'p'::text))));

drop policy if exists p_admin on public.profiles; create policy p_admin on public.profiles as PERMISSIVE for ALL to authenticated using ((my_role() = 'admin'::text)) with check ((my_role() = 'admin'::text));

drop policy if exists p_self on public.profiles; create policy p_self on public.profiles as PERMISSIVE for SELECT to authenticated using ((id = auth.uid()));

drop policy if exists pay_admin on public.payments; create policy pay_admin on public.payments as PERMISSIVE for ALL to authenticated using ((my_role() = 'admin'::text)) with check ((my_role() = 'admin'::text));

drop policy if exists pay_parent on public.payments; create policy pay_parent on public.payments as PERMISSIVE for SELECT to authenticated using ((student_id = my_student()));

drop policy if exists rd_admin on public.rep_daily; create policy rd_admin on public.rep_daily as PERMISSIVE for ALL to authenticated using ((my_role() = 'admin'::text)) with check ((my_role() = 'admin'::text));

drop policy if exists rd_parent on public.rep_daily; create policy rd_parent on public.rep_daily as PERMISSIVE for SELECT to authenticated using ((student_id = my_student()));

drop policy if exists rd_teacher on public.rep_daily; create policy rd_teacher on public.rep_daily as PERMISSIVE for ALL to authenticated using (((my_role() = 'teacher'::text) AND in_my_class(student_id))) with check (((my_role() = 'teacher'::text) AND in_my_class(student_id)));

drop policy if exists rn_admin on public.rep_notes; create policy rn_admin on public.rep_notes as PERMISSIVE for ALL to authenticated using ((my_role() = 'admin'::text)) with check ((my_role() = 'admin'::text));

drop policy if exists rn_teacher on public.rep_notes; create policy rn_teacher on public.rep_notes as PERMISSIVE for ALL to authenticated using (((my_role() = 'teacher'::text) AND (class_id IN ( SELECT my_classes() AS my_classes)))) with check (((my_role() = 'teacher'::text) AND (class_id IN ( SELECT my_classes() AS my_classes))));

drop policy if exists rr_admin on public.rep_results; create policy rr_admin on public.rep_results as PERMISSIVE for ALL to authenticated using ((my_role() = 'admin'::text)) with check ((my_role() = 'admin'::text));

drop policy if exists rr_teacher on public.rep_results; create policy rr_teacher on public.rep_results as PERMISSIVE for ALL to authenticated using (((my_role() = 'teacher'::text) AND in_my_class(student_id))) with check (((my_role() = 'teacher'::text) AND in_my_class(student_id)));

drop policy if exists s_admin on public.students; create policy s_admin on public.students as PERMISSIVE for ALL to authenticated using ((my_role() = 'admin'::text)) with check ((my_role() = 'admin'::text));

drop policy if exists s_parent on public.students; create policy s_parent on public.students as PERMISSIVE for SELECT to authenticated using ((id = my_student()));

drop policy if exists s_tread on public.students; create policy s_tread on public.students as PERMISSIVE for SELECT to authenticated using (((my_role() = 'teacher'::text) AND (class_id IN ( SELECT my_classes() AS my_classes))));

drop policy if exists s_tupd on public.students; create policy s_tupd on public.students as PERMISSIVE for UPDATE to authenticated using (((my_role() = 'teacher'::text) AND (class_id IN ( SELECT my_classes() AS my_classes)))) with check ((class_id IN ( SELECT my_classes() AS my_classes)));

drop policy if exists sp_admin on public.student_private; create policy sp_admin on public.student_private as PERMISSIVE for ALL to authenticated using ((my_role() = 'admin'::text)) with check ((my_role() = 'admin'::text));

drop policy if exists sp_teacher on public.student_private; create policy sp_teacher on public.student_private as PERMISSIVE for SELECT to authenticated using (((my_role() = 'teacher'::text) AND in_my_class(student_id)));

drop policy if exists sp_teacher_u on public.student_private; create policy sp_teacher_u on public.student_private as PERMISSIVE for UPDATE to authenticated using (((my_role() = 'teacher'::text) AND in_my_class(student_id))) with check (((my_role() = 'teacher'::text) AND in_my_class(student_id)));

drop policy if exists ss_del on public.subject_scores; create policy ss_del on public.subject_scores as PERMISSIVE for DELETE to authenticated using (((teacher_id = auth.uid()) OR (yk_role() = 'admin'::text)));

drop policy if exists ss_ins on public.subject_scores; create policy ss_ins on public.subject_scores as PERMISSIVE for INSERT to authenticated with check (((teacher_id = auth.uid()) AND (EXISTS ( SELECT 1
   FROM (students s
     JOIN teacher_classes t ON ((t.class_id = s.class_id)))
  WHERE ((s.id = subject_scores.student_id) AND (t.user_id = auth.uid()))))));

drop policy if exists ss_read on public.subject_scores; create policy ss_read on public.subject_scores as PERMISSIVE for SELECT to authenticated using (((yk_role() = 'admin'::text) OR (EXISTS ( SELECT 1
   FROM (students s
     JOIN teacher_classes t ON ((t.class_id = s.class_id)))
  WHERE ((s.id = subject_scores.student_id) AND (t.user_id = auth.uid()))))));

drop policy if exists ss_upd on public.subject_scores; create policy ss_upd on public.subject_scores as PERMISSIVE for UPDATE to authenticated using ((teacher_id = auth.uid())) with check (((teacher_id = auth.uid()) AND (EXISTS ( SELECT 1
   FROM (students s
     JOIN teacher_classes t ON ((t.class_id = s.class_id)))
  WHERE ((s.id = subject_scores.student_id) AND (t.user_id = auth.uid()))))));

drop policy if exists sub_admin on public.subjects; create policy sub_admin on public.subjects as PERMISSIVE for ALL to authenticated using ((my_role() = 'admin'::text)) with check ((my_role() = 'admin'::text));

drop policy if exists sub_read on public.subjects; create policy sub_read on public.subjects as PERMISSIVE for SELECT to authenticated using (true);

drop policy if exists tc_admin on public.teacher_classes; create policy tc_admin on public.teacher_classes as PERMISSIVE for ALL to authenticated using ((my_role() = 'admin'::text)) with check ((my_role() = 'admin'::text));

drop policy if exists tc_self on public.teacher_classes; create policy tc_self on public.teacher_classes as PERMISSIVE for SELECT to authenticated using ((user_id = auth.uid()));

drop policy if exists tk_read on public.turnstile_events; create policy tk_read on public.turnstile_events as PERMISSIVE for SELECT to authenticated using ((yk_role() = 'admin'::text));

drop trigger if exists on_auth_user_created on auth.users; CREATE TRIGGER on_auth_user_created AFTER INSERT ON auth.users FOR EACH ROW EXECUTE FUNCTION handle_new_user();

drop trigger if exists sp_phone_chg on student_private; CREATE TRIGGER sp_phone_chg BEFORE UPDATE ON public.student_private FOR EACH ROW EXECUTE FUNCTION sp_phone_change();

drop trigger if exists yk_done on daily_scores; CREATE TRIGGER yk_done BEFORE INSERT OR UPDATE ON public.daily_scores FOR EACH ROW EXECUTE FUNCTION yk_mark_done();

drop trigger if exists yk_done on rep_daily; CREATE TRIGGER yk_done BEFORE INSERT OR UPDATE ON public.rep_daily FOR EACH ROW EXECUTE FUNCTION yk_mark_done();

drop trigger if exists subject_scores_touch on subject_scores; CREATE TRIGGER subject_scores_touch BEFORE UPDATE ON public.subject_scores FOR EACH ROW EXECUTE FUNCTION yk_ss_touch();

drop trigger if exists profiles_sync_tname on profiles; CREATE TRIGGER profiles_sync_tname AFTER UPDATE OF full_name ON public.profiles FOR EACH ROW EXECUTE FUNCTION yk_sync_tname();

drop trigger if exists teacher_classes_sync_tname on teacher_classes; CREATE TRIGGER teacher_classes_sync_tname AFTER INSERT OR UPDATE OF role ON public.teacher_classes FOR EACH ROW EXECUTE FUNCTION yk_sync_tname_tc();

revoke all on public.classes from public, anon, authenticated;

revoke all on public.students from public, anon, authenticated;

revoke all on public.student_private from public, anon, authenticated;

revoke all on public.class_codes from public, anon, authenticated;

revoke all on public.profiles from public, anon, authenticated;

revoke all on public.daily_scores from public, anon, authenticated;

revoke all on public.subjects_id_seq from public, anon, authenticated;

revoke all on public.subjects from public, anon, authenticated;

revoke all on public.grades from public, anon, authenticated;

revoke all on public.payments from public, anon, authenticated;

revoke all on public.menu_id_seq from public, anon, authenticated;

revoke all on public.menu from public, anon, authenticated;

revoke all on public.rep_results from public, anon, authenticated;

revoke all on public.rep_notes from public, anon, authenticated;

revoke all on public.class_images_id_seq from public, anon, authenticated;

revoke all on public.class_images from public, anon, authenticated;

revoke all on public.rep_daily from public, anon, authenticated;

revoke all on public.teacher_classes from public, anon, authenticated;

revoke all on public.books_id_seq from public, anon, authenticated;

revoke all on public.books from public, anon, authenticated;

revoke all on public.feedback_id_seq from public, anon, authenticated;

revoke all on public.feedback from public, anon, authenticated;

revoke all on public.tk_config from public, anon, authenticated;

revoke all on public.turnstile_events from public, anon, authenticated;

revoke all on public.subject_scores_id_seq from public, anon, authenticated;

revoke all on public.subject_scores from public, anon, authenticated;

grant DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on public.classes to authenticated;

grant MAINTAIN, REFERENCES, TRIGGER, TRUNCATE on public.classes to anon;

grant MAINTAIN, REFERENCES, TRIGGER, TRUNCATE on public.classes to service_role;

grant DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on public.students to authenticated;

grant MAINTAIN, REFERENCES, TRIGGER, TRUNCATE on public.students to anon;

grant MAINTAIN, REFERENCES, TRIGGER, TRUNCATE on public.students to service_role;

grant DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on public.student_private to authenticated;

grant MAINTAIN, REFERENCES, TRIGGER, TRUNCATE on public.student_private to anon;

grant MAINTAIN, REFERENCES, TRIGGER, TRUNCATE on public.student_private to service_role;

grant DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on public.class_codes to authenticated;

grant MAINTAIN, REFERENCES, TRIGGER, TRUNCATE on public.class_codes to anon;

grant MAINTAIN, REFERENCES, TRIGGER, TRUNCATE on public.class_codes to service_role;

grant DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on public.profiles to authenticated;

grant MAINTAIN, REFERENCES, TRIGGER, TRUNCATE on public.profiles to anon;

grant MAINTAIN, REFERENCES, TRIGGER, TRUNCATE on public.profiles to service_role;

grant DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on public.daily_scores to authenticated;

grant MAINTAIN, REFERENCES, TRIGGER, TRUNCATE on public.daily_scores to anon;

grant MAINTAIN, REFERENCES, TRIGGER, TRUNCATE on public.daily_scores to service_role;

grant SELECT, USAGE on sequence public.subjects_id_seq to authenticated;

grant DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on public.subjects to authenticated;

grant MAINTAIN, REFERENCES, TRIGGER, TRUNCATE on public.subjects to anon;

grant MAINTAIN, REFERENCES, TRIGGER, TRUNCATE on public.subjects to service_role;

grant DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on public.grades to authenticated;

grant MAINTAIN, REFERENCES, TRIGGER, TRUNCATE on public.grades to anon;

grant MAINTAIN, REFERENCES, TRIGGER, TRUNCATE on public.grades to service_role;

grant DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on public.payments to authenticated;

grant MAINTAIN, REFERENCES, TRIGGER, TRUNCATE on public.payments to anon;

grant MAINTAIN, REFERENCES, TRIGGER, TRUNCATE on public.payments to service_role;

grant SELECT, USAGE on sequence public.menu_id_seq to authenticated;

grant DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on public.menu to authenticated;

grant MAINTAIN, REFERENCES, TRIGGER, TRUNCATE on public.menu to anon;

grant MAINTAIN, REFERENCES, TRIGGER, TRUNCATE on public.menu to service_role;

grant DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on public.rep_results to authenticated;

grant MAINTAIN, REFERENCES, TRIGGER, TRUNCATE on public.rep_results to anon;

grant MAINTAIN, REFERENCES, TRIGGER, TRUNCATE on public.rep_results to service_role;

grant DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on public.rep_notes to authenticated;

grant MAINTAIN, REFERENCES, TRIGGER, TRUNCATE on public.rep_notes to anon;

grant MAINTAIN, REFERENCES, TRIGGER, TRUNCATE on public.rep_notes to service_role;

grant SELECT, USAGE on sequence public.class_images_id_seq to authenticated;

grant DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on public.class_images to authenticated;

grant MAINTAIN, REFERENCES, TRIGGER, TRUNCATE on public.class_images to anon;

grant MAINTAIN, REFERENCES, TRIGGER, TRUNCATE on public.class_images to service_role;

grant DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on public.rep_daily to authenticated;

grant MAINTAIN, REFERENCES, TRIGGER, TRUNCATE on public.rep_daily to anon;

grant MAINTAIN, REFERENCES, TRIGGER, TRUNCATE on public.rep_daily to service_role;

grant DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on public.teacher_classes to authenticated;

grant MAINTAIN, REFERENCES, TRIGGER, TRUNCATE on public.teacher_classes to anon;

grant MAINTAIN, REFERENCES, TRIGGER, TRUNCATE on public.teacher_classes to service_role;

grant SELECT, USAGE on sequence public.books_id_seq to authenticated;

grant DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE on public.books to authenticated;

grant MAINTAIN, REFERENCES, TRIGGER, TRUNCATE on public.books to anon;

grant MAINTAIN, REFERENCES, TRIGGER, TRUNCATE on public.books to service_role;

grant SELECT, USAGE on sequence public.feedback_id_seq to authenticated;

grant DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE on public.feedback to authenticated;

grant MAINTAIN, REFERENCES, TRIGGER, TRUNCATE on public.feedback to anon;

grant MAINTAIN, REFERENCES, TRIGGER, TRUNCATE on public.feedback to service_role;

grant MAINTAIN, REFERENCES, TRIGGER, TRUNCATE on public.tk_config to service_role;

grant MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE on public.turnstile_events to authenticated;

grant MAINTAIN, REFERENCES, TRIGGER, TRUNCATE on public.turnstile_events to anon;

grant MAINTAIN, REFERENCES, TRIGGER, TRUNCATE on public.turnstile_events to service_role;

grant SELECT, USAGE on sequence public.subject_scores_id_seq to authenticated;

grant DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE on public.subject_scores to authenticated;

grant MAINTAIN, REFERENCES, TRIGGER, TRUNCATE on public.subject_scores to anon;

grant MAINTAIN, REFERENCES, TRIGGER, TRUNCATE on public.subject_scores to service_role;

revoke all on function public.my_role() from public, anon, authenticated;

revoke all on function public.my_class() from public, anon, authenticated;

revoke all on function public.my_student() from public, anon, authenticated;

revoke all on function public.in_my_class(sid uuid) from public, anon, authenticated;

revoke all on function public.join_class(p_code text, p_name text) from public, anon, authenticated;

revoke all on function public.student_code_status(p_code text) from public, anon, authenticated;

revoke all on function public.claim_student(p_code text) from public, anon, authenticated;

revoke all on function public.class_ranking(p_day date) from public, anon, authenticated;

revoke all on function public.my_task_rank(p_from date, p_to date) from public, anon, authenticated;

revoke all on function public.rep_group_ranking(p_from date, p_to date) from public, anon, authenticated;

revoke all on function public.norm_phone(t text) from public, anon, authenticated;

revoke all on function public.my_pkind() from public, anon, authenticated;

revoke all on function public.phone_status(p_phone text) from public, anon, authenticated;

revoke all on function public.register_parent(p_name text, p_phone text) from public, anon, authenticated;

revoke all on function public.my_kids() from public, anon, authenticated;

revoke all on function public.switch_kid(p_id uuid) from public, anon, authenticated;

revoke all on function public.rep_my_rank(p_from date, p_to date) from public, anon, authenticated;

revoke all on function public.my_classes() from public, anon, authenticated;

revoke all on function public.yk_role() from public, anon, authenticated;

revoke all on function public.teacher_rating(p_from date, p_to date) from public, anon, authenticated;

revoke all on function public.tk_push(p_token text, p_events jsonb) from public, anon, authenticated;

revoke all on function public.tk_map(p_token text, p_people jsonb) from public, anon, authenticated;

revoke all on function public.parent_overview(p_from date) from public, anon, authenticated;

revoke all on function public.yk_can_class(p_class bigint) from public, anon, authenticated;

revoke all on function public.set_student_name(p_id text, p_name text) from public, anon, authenticated;

revoke all on function public.add_student(p_class bigint) from public, anon, authenticated;

revoke all on function public.set_parent_phone(p_id text, p_phone text) from public, anon, authenticated;

revoke all on function public.my_month_stats(p_from date, p_to date) from public, anon, authenticated;

revoke all on function public.parent_subjects(p_from date, p_to date) from public, anon, authenticated;

revoke all on function public.set_teacher_name(p_id uuid, p_name text) from public, anon, authenticated;

revoke all on function public.admin_set_password(p_id uuid, p_pw text) from public, anon, authenticated;

revoke all on function public.class_month_totals(p_class bigint, p_from date) from public, anon, authenticated;

revoke all on function public.my_month_totals(p_from date) from public, anon, authenticated;

revoke all on function public.yk_g1(p_class bigint) from public, anon, authenticated;

revoke all on function public.class_ranking2(p_day date) from public, anon, authenticated;

grant execute on function public.my_role() to authenticated;

grant execute on function public.my_role() to public;

grant execute on function public.my_class() to authenticated;

grant execute on function public.my_class() to public;

grant execute on function public.my_student() to authenticated;

grant execute on function public.my_student() to public;

grant execute on function public.in_my_class(sid uuid) to authenticated;

grant execute on function public.in_my_class(sid uuid) to public;

grant execute on function public.join_class(p_code text, p_name text) to authenticated;

grant execute on function public.join_class(p_code text, p_name text) to public;

grant execute on function public.student_code_status(p_code text) to anon;

grant execute on function public.student_code_status(p_code text) to authenticated;

grant execute on function public.student_code_status(p_code text) to public;

grant execute on function public.claim_student(p_code text) to authenticated;

grant execute on function public.claim_student(p_code text) to public;

grant execute on function public.class_ranking(p_day date) to authenticated;

grant execute on function public.class_ranking(p_day date) to public;

grant execute on function public.my_task_rank(p_from date, p_to date) to authenticated;

grant execute on function public.my_task_rank(p_from date, p_to date) to public;

grant execute on function public.rep_group_ranking(p_from date, p_to date) to authenticated;

grant execute on function public.rep_group_ranking(p_from date, p_to date) to public;

grant execute on function public.norm_phone(t text) to authenticated;

grant execute on function public.norm_phone(t text) to public;

grant execute on function public.my_pkind() to authenticated;

grant execute on function public.my_pkind() to public;

grant execute on function public.phone_status(p_phone text) to anon;

grant execute on function public.phone_status(p_phone text) to authenticated;

grant execute on function public.phone_status(p_phone text) to public;

grant execute on function public.register_parent(p_name text, p_phone text) to authenticated;

grant execute on function public.register_parent(p_name text, p_phone text) to public;

grant execute on function public.my_kids() to authenticated;

grant execute on function public.my_kids() to public;

grant execute on function public.switch_kid(p_id uuid) to authenticated;

grant execute on function public.switch_kid(p_id uuid) to public;

grant execute on function public.rep_my_rank(p_from date, p_to date) to authenticated;

grant execute on function public.rep_my_rank(p_from date, p_to date) to public;

grant execute on function public.my_classes() to authenticated;

grant execute on function public.my_classes() to public;

grant execute on function public.yk_role() to authenticated;

grant execute on function public.yk_role() to public;

grant execute on function public.teacher_rating(p_from date, p_to date) to authenticated;

grant execute on function public.teacher_rating(p_from date, p_to date) to public;

grant execute on function public.tk_push(p_token text, p_events jsonb) to anon;

grant execute on function public.tk_push(p_token text, p_events jsonb) to authenticated;

grant execute on function public.tk_map(p_token text, p_people jsonb) to anon;

grant execute on function public.tk_map(p_token text, p_people jsonb) to authenticated;

grant execute on function public.parent_overview(p_from date) to authenticated;

grant execute on function public.yk_can_class(p_class bigint) to authenticated;

grant execute on function public.set_student_name(p_id text, p_name text) to authenticated;

grant execute on function public.add_student(p_class bigint) to authenticated;

grant execute on function public.set_parent_phone(p_id text, p_phone text) to authenticated;

grant execute on function public.my_month_stats(p_from date, p_to date) to authenticated;

grant execute on function public.parent_subjects(p_from date, p_to date) to authenticated;

grant execute on function public.set_teacher_name(p_id uuid, p_name text) to authenticated;

grant execute on function public.admin_set_password(p_id uuid, p_pw text) to authenticated;

grant execute on function public.class_month_totals(p_class bigint, p_from date) to authenticated;

grant execute on function public.my_month_totals(p_from date) to authenticated;

grant execute on function public.yk_g1(p_class bigint) to authenticated;

grant execute on function public.yk_g1(p_class bigint) to public;

grant execute on function public.class_ranking2(p_day date) to authenticated;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types) values ('darsliklar', 'darsliklar', 't', 52428800, '{application/pdf,application/msword,application/vnd.openxmlformats-officedocument.wordprocessingml.document}') on conflict (id) do nothing;

-- PostgREST yangi funksiya va jadvallarni darhol ko'rishi uchun
notify pgrst, 'reload schema';


-- =====================================================================================
-- platforma/sql/02-ota-ona-suhbat.sql
-- =====================================================================================
-- =====================================================================================
-- Ota-ona kabineti: "Farzandingiz bilan suhbat" kunlik so'rovnomasi
-- Har kuni ota-onaga bitta savol chiqadi (suhbat, qiziqishlar, orzular...). Javob shu jadvalda saqlanadi:
-- ota-ona faqat o'z javoblarini ko'radi, admin — hammasini (umumiy statistika uchun).
-- Qanday ishlatiladi: maktab Supabase loyihasi → SQL Editor → shu faylni Run. Qayta ishga tushirish xavfsiz.
-- =====================================================================================

create table if not exists public.parent_checkins (
  id bigint generated by default as identity primary key,
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  student_id uuid references public.students(id) on delete set null,
  day date not null default (now() at time zone 'Asia/Tashkent')::date,
  q smallint,                                   -- savol raqami
  answer text not null check (answer in ('ha', 'yoq')),
  note text check (length(note) <= 500),
  created_at timestamptz not null default now(),
  unique (user_id, day)
);
create index if not exists parent_checkins_day on public.parent_checkins (day);

alter table public.parent_checkins enable row level security;

drop policy if exists "pc o'zini o'qish" on public.parent_checkins;
create policy "pc o'zini o'qish" on public.parent_checkins for select to authenticated
  using (user_id = auth.uid() or public.yk_role() = 'admin');

drop policy if exists "pc o'zi yozish" on public.parent_checkins;
create policy "pc o'zi yozish" on public.parent_checkins for insert to authenticated
  with check (user_id = auth.uid());

drop policy if exists "pc o'zi o'zgartirish" on public.parent_checkins;
create policy "pc o'zi o'zgartirish" on public.parent_checkins for update to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());

revoke all on public.parent_checkins from anon;
grant select, insert, update on public.parent_checkins to authenticated;

notify pgrst, 'reload schema';


-- =====================================================================================
-- platforma/sql/03-ota-ona-savolnoma.sql
-- =====================================================================================
-- 03: ota-onalar uchun kunlik savolnoma (Samarqand Yuksalish platformasi bilan bir xil, yangilanish-33) — "Bugun farzandingiz bilan suhbatlashdingizmi?"
-- Maktab Supabase loyihasi → SQL Editor ga to'liq nusxalab, "Run" bosing. Qayta ishga tushirish xavfsiz.
-- Ota-ona kuniga bir marta 4 ta savolga Ha/Yo'q javob beradi; admin umumiy natijani ko'radi (kim nima deb javob bergani emas).

create table if not exists public.parent_checkin (
  user_id uuid not null default auth.uid(),
  day date not null default (now() at time zone 'Asia/Tashkent')::date,
  q_talk boolean,      -- farzandingiz bilan suhbatlashdingizmi
  q_day boolean,       -- kuni va darslari qanday o'tganini so'radingizmi
  q_interest boolean,  -- qiziqishlari haqida gaplashdingizmi
  q_dream boolean,     -- kelajakdagi orzulari haqida gaplashdingizmi
  created_at timestamptz not null default now(),
  primary key (user_id, day)
);
alter table public.parent_checkin enable row level security;
grant select, insert, update on public.parent_checkin to authenticated;
drop policy if exists parent_checkin_own on public.parent_checkin;
create policy parent_checkin_own on public.parent_checkin for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid() and day = (now() at time zone 'Asia/Tashkent')::date);

-- Admin uchun: kunlar kesimida nechta ota-ona javob berdi va har bir savolga "Ha" foizi
create or replace function public.checkin_stats(p_days int default 14)
returns table (day date, javob int, talk int, kun int, qiziqish int, orzu int)
language plpgsql stable security definer set search_path = public as $$
begin
  if public.yk_role() <> 'admin' then raise exception 'Faqat admin' using errcode = '42501'; end if;
  return query
  select c.day, count(*)::int,
         round(100.0 * count(*) filter (where c.q_talk) / count(*))::int,
         round(100.0 * count(*) filter (where c.q_day) / count(*))::int,
         round(100.0 * count(*) filter (where c.q_interest) / count(*))::int,
         round(100.0 * count(*) filter (where c.q_dream) / count(*))::int
    from public.parent_checkin c
   where c.day > (now() at time zone 'Asia/Tashkent')::date - greatest(p_days, 1)
   group by c.day order by c.day desc;
end $$;
revoke all on function public.checkin_stats(int) from public, anon;
grant execute on function public.checkin_stats(int) to authenticated;

notify pgrst, 'reload schema';


-- =====================================================================================
-- yurt/sql/07-bildirishnoma.sql (YurtSchool2 uchun moslangan)
-- =====================================================================================
-- 07: ota-ona telefoniga BEPUL push-bildirishnoma — o'qituvchi davomatni belgilaganda:
--     ✅ "Maktabga keldi" yoki ❌ "Bugun maktabga kelmadi" (sababli bo'lsa xabar ketmaydi).
-- Yurt School Supabase loyihasi → SQL Editor ga to'liq nusxalab, "Run" bosing. Qayta ishga tushirish xavfsiz.
--
-- O'qituvchi xato bosib, 2 daqiqa ichida tuzatsa — noto'g'ri xabar ketmaydi (xabar 2 daqiqa kutib yuboriladi).
-- Kimga: farzandiga ulangan va ilovada "Bildirishnomalarni yoqish" tugmasini bosgan ota-onaga.
-- Kalitlar (VAPID) "push-yubor" server funksiyasi tomonidan o'zi yaratiladi va bazada maxfiy saqlanadi.
-- Server funksiyasining nomi Supabase'da boshqacha bo'lsa, pastdagi 'push-yubor' ni o'sha nomga almashtirib, qayta Run qiling.

create extension if not exists pg_net;
create extension if not exists pg_cron;

-- 1. Sozlama
create table if not exists public.push_config (
  id int primary key default 1 check (id = 1),
  on_keldi boolean not null default true,
  on_ketdi boolean not null default true,
  ketdi_from time not null default '16:45'
);
alter table public.push_config add column if not exists on_kelmadi boolean not null default true;
alter table public.push_config add column if not exists fn_name text not null default 'push-yubor';
insert into public.push_config (id) values (1) on conflict (id) do nothing;
update public.push_config set fn_name = 'push-yubor' where id = 1;
alter table public.push_config enable row level security;
grant select, update on public.push_config to authenticated;
drop policy if exists push_config_read on public.push_config;
create policy push_config_read on public.push_config for select to authenticated using (true);
drop policy if exists push_config_admin on public.push_config;
create policy push_config_admin on public.push_config for update to authenticated
  using (public.yk_role() = 'admin') with check (public.yk_role() = 'admin');

create or replace function public.push_fn_url() returns text language sql stable security definer set search_path = public as $$
  select 'https://jeslhjthxuobwswcqmth.supabase.co/functions/v1/' || fn_name from public.push_config where id = 1
$$;
grant execute on function public.push_fn_url() to anon, authenticated;

-- 2. VAPID kalitlari (faqat server funksiyasi; ochiq kalitni hamma o'qiy oladi)
create table if not exists public.push_secret (id int primary key default 1 check (id = 1), public_key text, private_key text);
alter table public.push_secret enable row level security;
revoke all on public.push_secret from anon, authenticated;
create or replace function public.push_public_key() returns text language sql stable security definer set search_path = public as $$
  select public_key from public.push_secret where id = 1
$$;
grant execute on function public.push_public_key() to anon, authenticated;

-- 3. Ota-onaning qurilmalari (har bir telefon/brauzer — alohida obuna)
create table if not exists public.push_subs (
  id bigint generated by default as identity primary key,
  user_id uuid not null default auth.uid(),
  endpoint text not null unique,
  p256dh text not null,
  auth text not null,
  ua text,
  created_at timestamptz not null default now()
);
create index if not exists push_subs_user_idx on public.push_subs (user_id);
alter table public.push_subs enable row level security;
grant select, insert, update, delete on public.push_subs to authenticated;
grant usage, select on sequence public.push_subs_id_seq to authenticated;
drop policy if exists push_subs_own on public.push_subs;
create policy push_subs_own on public.push_subs for all to authenticated
  using (user_id = auth.uid() or public.yk_role() = 'admin') with check (user_id = auth.uid());

-- 4. Xabarlar navbati (bir kunda har turdan bittadan)
create table if not exists public.push_queue (
  id bigint generated by default as identity primary key,
  user_id uuid not null,
  kind text not null,
  student_id text,
  title text not null,
  body text not null,
  day date not null default (now() at time zone 'Asia/Tashkent')::date,
  status text not null default 'navbat' check (status in ('navbat', 'yuborilmoqda', 'yuborildi', 'xato', 'bekor')),
  tries int not null default 0,
  error text,
  created_at timestamptz not null default now(),
  claimed_at timestamptz,
  sent_at timestamptz,
  unique (user_id, kind, student_id, day)
);
alter table public.push_queue drop constraint if exists push_queue_kind_check;
alter table public.push_queue add constraint push_queue_kind_check check (kind in ('keldi', 'kelmadi', 'ketdi', 'test'));
alter table public.push_queue drop constraint if exists push_queue_status_check;
alter table public.push_queue add constraint push_queue_status_check check (status in ('navbat', 'yuborilmoqda', 'yuborildi', 'xato', 'bekor'));
create index if not exists push_queue_status_idx on public.push_queue (status, id);
alter table public.push_queue enable row level security;
grant select on public.push_queue to authenticated;
drop policy if exists push_queue_read on public.push_queue;
create policy push_queue_read on public.push_queue for select to authenticated
  using (user_id = auth.uid() or public.yk_role() = 'admin');

-- Farzandga ulangan ota-onalarga xabarni navbatga qo'yish
create or replace function public.yk_push_add(p_kind text, p_sid text, p_ts timestamptz) returns void
language plpgsql security definer set search_path = public as $$
declare c public.push_config; nm text; tm text := to_char(p_ts at time zone 'Asia/Tashkent', 'HH24:MI');
begin
  select * into c from public.push_config where id = 1;
  if c.id is null or not (case p_kind when 'keldi' then c.on_keldi when 'kelmadi' then c.on_kelmadi when 'ketdi' then c.on_ketdi else false end) then return; end if;
  select array_to_string((regexp_split_to_array(btrim(s.full_name), '\s+'))[1:2], ' ') into nm from public.students s where s.id::text = p_sid;
  insert into public.push_queue (user_id, kind, student_id, title, body, day)
  select u.uid, p_kind, p_sid,
         case p_kind when 'keldi' then '✅ Maktabga keldi' when 'kelmadi' then '❌ Bugun maktabga kelmadi' else '🏠 Maktabdan chiqdi' end,
         nm || case p_kind when 'keldi' then ' bugun maktabga keldi (davomat ' || tm || ' da belgilandi).'
                           when 'kelmadi' then ' bugun maktabga kelmadi. Sababini sinf rahbariga xabar bering.'
                           else ' soat ' || tm || ' da maktabdan chiqdi.' end,
         (p_ts at time zone 'Asia/Tashkent')::date
    from (select sp.claimed_by uid from public.student_private sp where sp.student_id::text = p_sid and sp.claimed_by is not null
          union select p.id from public.profiles p where p.role = 'parent' and p.student_id::text = p_sid) u
   where exists (select 1 from public.push_subs x where x.user_id = u.uid)
  on conflict (user_id, kind, student_id, day) do update
    set status = 'navbat', created_at = now(), tries = 0, error = null
    where public.push_queue.status = 'bekor';
end $$;
revoke all on function public.yk_push_add(text, text, timestamptz) from public, anon, authenticated;

-- 5. Davomat belgilanganda (faqat bugungi kun uchun): keldi / kelmadi. Teskarisi hali yuborilmagan bo'lsa — bekor qilinadi.
create or replace function public.yk_push_att() returns trigger
language plpgsql security definer set search_path = public as $$
declare t date := (now() at time zone 'Asia/Tashkent')::date; k text;
begin
  if new.day <> t or new.att is null then return new; end if;
  if tg_op = 'UPDATE' and new.att is not distinct from old.att and coalesce(new.excused, false) = coalesce(old.excused, false) then return new; end if;
  k := case when new.att = 1 then 'keldi' when coalesce(new.excused, false) then null else 'kelmadi' end;
  update public.push_queue set status = 'bekor'
   where student_id = new.student_id::text and day = t and status = 'navbat'
     and kind in ('keldi', 'kelmadi') and kind is distinct from k;
  if k is not null then perform public.yk_push_add(k, new.student_id::text, now()); end if;
  return new;
exception when others then
  raise warning 'push: %', sqlerrm;  -- bildirishnomadagi xato davomat saqlanishiga to'sqinlik qilmasin
  return new;
end $$;
drop trigger if exists yk_push_att on public.daily_scores;
create trigger yk_push_att after insert or update of att, excused on public.daily_scores
  for each row execute function public.yk_push_att();

-- Ota-ona o'zi tekshirishi uchun: "Sinov bildirishnoma"
create or replace function public.push_test() returns void
language sql security definer set search_path = public as $$
  insert into public.push_queue (user_id, kind, student_id, title, body)
  values (auth.uid(), 'test', gen_random_uuid()::text, '🔔 Yurt School', 'Bildirishnomalar ishlayapti! Farzandingiz davomati belgilanganda xabar olasiz.')
$$;
revoke all on function public.push_test() from public, anon;
grant execute on function public.push_test() to authenticated;

-- 6. Server funksiyasi uchun (faqat service_role)
create or replace function public.push_keys_get() returns public.push_secret language sql security definer set search_path = public as $$
  select * from public.push_secret where id = 1
$$;
create or replace function public.push_keys_set(p_pub text, p_priv text) returns void language sql security definer set search_path = public as $$
  insert into public.push_secret (id, public_key, private_key) values (1, p_pub, p_priv)
  on conflict (id) do nothing
$$;
-- keldi/kelmadi xabarlari 2 daqiqa kutib yuboriladi (o'qituvchi xatoni tuzatishga ulgursin)
create or replace function public.push_claim(p_limit int default 200) returns jsonb
language plpgsql security definer set search_path = public as $$
declare t date := (now() at time zone 'Asia/Tashkent')::date; r jsonb;
begin
  update public.push_queue set status = 'xato', error = 'eskirgan'
   where status in ('navbat', 'yuborilmoqda') and kind <> 'test' and day < t;
  with q as (
    update public.push_queue q set status = 'yuborilmoqda', tries = q.tries + 1, claimed_at = now()
     where q.id in (select x.id from public.push_queue x
                     where (x.status = 'navbat' or (x.status = 'yuborilmoqda' and x.claimed_at < now() - interval '10 minutes'))
                       and x.tries < 3
                       and (x.kind not in ('keldi', 'kelmadi') or x.created_at < now() - interval '2 minutes')
                     order by x.id limit p_limit for update skip locked)
    returning q.*)
  select coalesce(jsonb_agg(jsonb_build_object('id', q.id, 'title', q.title, 'body', q.body, 'tag', q.kind || '-' || coalesce(q.student_id, ''),
           'subs', (select coalesce(jsonb_agg(jsonb_build_object('endpoint', s.endpoint, 'p256dh', s.p256dh, 'auth', s.auth)), '[]'::jsonb)
                      from public.push_subs s where s.user_id = q.user_id))), '[]'::jsonb)
    into r from q;
  return r;
end $$;
create or replace function public.push_done(p_id bigint, p_ok boolean, p_error text) returns void
language sql security definer set search_path = public as $$
  update public.push_queue set status = case when p_ok then 'yuborildi' when tries >= 3 then 'xato' else 'navbat' end,
         sent_at = case when p_ok then now() end, error = p_error where id = p_id
$$;
create or replace function public.push_sub_del(p_endpoint text) returns void language sql security definer set search_path = public as $$
  delete from public.push_subs where endpoint = p_endpoint
$$;
revoke all on function public.push_keys_get() from public, anon, authenticated;
revoke all on function public.push_keys_set(text, text) from public, anon, authenticated;
revoke all on function public.push_claim(int) from public, anon, authenticated;
revoke all on function public.push_done(bigint, boolean, text) from public, anon, authenticated;
revoke all on function public.push_sub_del(text) from public, anon, authenticated;
grant execute on function public.push_keys_get() to service_role;
grant execute on function public.push_keys_set(text, text) to service_role;
grant execute on function public.push_claim(int) to service_role;
grant execute on function public.push_done(bigint, boolean, text) to service_role;
grant execute on function public.push_sub_del(text) to service_role;

-- 7. Har daqiqada navbatni yuborish
create or replace function public.yk_push_kick() returns void
language plpgsql security definer set search_path = public as $$
begin
  if exists (select 1 from public.push_queue where status = 'navbat') then
    perform net.http_post(url := public.push_fn_url(),
      body := '{}'::jsonb, headers := '{"Content-Type": "application/json"}'::jsonb, timeout_milliseconds := 60000);
  end if;
end $$;
revoke all on function public.yk_push_kick() from public, anon, authenticated;
-- «push-yubor» server funksiyasi o'rnatilgach yoqiladi:
-- select cron.schedule('yk-push-yubor', '* * * * *', 'select public.yk_push_kick()');

notify pgrst, 'reload schema';

select fn_name as "funksiya nomi", public.push_fn_url() as manzil, public.push_public_key() is not null as kalit_bor from public.push_config;


-- =====================================================================================
-- yurt/sql/14-hammasi-birda.sql — 10, 11, 12 (Yurt School sinflari bo'lgan 13-qism kirmaydi)
-- =====================================================================================
-- ################################ 10-baholash-qoidalari ################################
-- =====================================================================================
-- Yurt School: baholash qoidalari
--  1) Fan bahosi o'zgartirilganda sabab (izoh) saqlanadi va ota-onaga ko'rinadi  — score_changes jadvali
--  2) "Ota-onaga yaxshilik" ni ota-ona har juma kuni haftalik so'rovnomada belgilaydi — weekly_kindness, parent_kindness()
--     Javob shu haftaning maktabga kelgan kunlariga (kindness ustuni) avtomatik yoziladi.
--  3) Yuqori sinflarda (5–9, asosiy sinflar) Sport yo'q: kunlik maksimal 51 ball saqlanishi uchun qolgan 4 mezon
--     yig'indisining 25% i sport ustuniga avtomatik yoziladi (1-sinfdagi ×1.25 qoidasi kabi). Barcha reytinglar o'zgarishsiz ishlaydi.
--  Koordinator kunlik vazifani yakunlashi uchun endi "Ota-onaga yaxshilik" va yuqori sinflarda "Sport" talab qilinmaydi.
-- Qayta ishga tushirish xavfsiz. Mavjud ballar o'chirilmaydi.
-- =====================================================================================

-- ---------- 1) Baho o'zgarishlari tarixi ----------
create table if not exists public.score_changes (
  id bigint generated by default as identity primary key,
  student_id uuid not null references public.students(id) on delete cascade,
  day date not null,
  subject text,
  field text not null,
  old_val text,
  new_val text,
  reason text not null check (length(btrim(reason)) between 3 and 500),
  teacher_id uuid not null default auth.uid(),
  teacher_name text,
  created_at timestamptz not null default now()
);
create index if not exists score_changes_student on public.score_changes (student_id, day);
alter table public.score_changes enable row level security;
drop policy if exists "sc yozish" on public.score_changes;
create policy "sc yozish" on public.score_changes for insert to authenticated
  with check (teacher_id = auth.uid() and public.yk_role() in ('teacher', 'admin'));
drop policy if exists "sc o'qish" on public.score_changes;
create policy "sc o'qish" on public.score_changes for select to authenticated
  using (public.yk_role() = 'admin' or teacher_id = auth.uid() or student_id in (select k.id from public.my_kids() k));
revoke all on public.score_changes from anon;
grant select, insert on public.score_changes to authenticated;

-- ---------- 2) Haftalik "Ota-onaga yaxshilik" so'rovnomasi ----------
create table if not exists public.weekly_kindness (
  student_id uuid not null references public.students(id) on delete cascade,
  week_start date not null,                      -- haftaning dushanbasi
  score smallint not null check (score between 0 and 10),
  answer text,                                   -- xursand qildimi yoki ranjitdimi
  note text check (length(note) <= 500),         -- qanday yaxshilik qildi
  honest boolean not null default false,         -- "vijdonan belgiladim" tasdig'i
  user_id uuid not null default auth.uid(),
  updated_at timestamptz not null default now(),
  primary key (student_id, week_start)
);
alter table public.weekly_kindness enable row level security;
drop policy if exists "wk o'qish" on public.weekly_kindness;
create policy "wk o'qish" on public.weekly_kindness for select to authenticated
  using (public.yk_role() in ('admin', 'teacher') or student_id in (select k.id from public.my_kids() k));
revoke all on public.weekly_kindness from anon;
grant select on public.weekly_kindness to authenticated;

create or replace function public.parent_kindness(p_student uuid, p_score int, p_answer text, p_note text, p_honest boolean)
 returns int
 language plpgsql
 security definer
 set search_path to 'public'
as $function$
declare t date := (now() at time zone 'Asia/Tashkent')::date; ws date; n int;
begin
  if not exists (select 1 from public.my_kids() k where k.id = p_student) then
    raise exception 'Bu o''quvchi sizning farzandingiz emas' using errcode = '42501'; end if;
  if extract(isodow from t) < 5 then raise exception 'So''rovnoma har hafta juma kuni ochiladi'; end if;
  if not coalesce(p_honest, false) then raise exception 'Iltimos, vijdonan belgilaganingizni tasdiqlang'; end if;
  if p_score not between 0 and 10 then raise exception 'Ball 0–10 oralig''ida bo''lishi kerak'; end if;
  ws := date_trunc('week', t)::date;
  insert into public.weekly_kindness (student_id, week_start, score, answer, note, honest, user_id, updated_at)
  values (p_student, ws, p_score, nullif(btrim(p_answer), ''), nullif(btrim(p_note), ''), true, auth.uid(), now())
  on conflict (student_id, week_start) do update set score = excluded.score, answer = excluded.answer, note = excluded.note,
    honest = true, user_id = excluded.user_id, updated_at = now();
  update public.daily_scores set kindness = p_score
   where student_id = p_student and day between ws and ws + 6 and att = 1;
  get diagnostics n = row_count;
  return n;
end $function$;
revoke all on function public.parent_kindness(uuid, int, text, text, boolean) from public, anon;
grant execute on function public.parent_kindness(uuid, int, text, text, boolean) to authenticated;

-- ---------- 3) Yuqori sinflar: sportsiz hisob (×1.25) va haftalik yaxshilikni kunga yozish ----------
create or replace function public.yurt_upper(p_student uuid)
 returns boolean
 language sql
 stable security definer
 set search_path to 'public'
as $function$
  select coalesce((select c.kind = 'sinf' and coalesce(c.grp, '') = '' and coalesce(c.subject, '') = ''
                          and coalesce(c.grade, nullif(substring(c.name from '^\s*(\d+)'), '')::int, 0) >= 5
                     from public.students s join public.classes c on c.id = s.class_id where s.id = p_student), false)
$function$;

create or replace function public.yurt_daily_fill()
 returns trigger
 language plpgsql
 security definer
 set search_path to 'public'
as $function$
begin
  -- Ota-ona shu hafta so'rovnomaga javob bergan bo'lsa — kelgan kunga "Ota-onaga yaxshilik" bali yoziladi
  if new.kindness is null and new.att = 1 then
    select w.score into new.kindness from public.weekly_kindness w
     where w.student_id = new.student_id and w.week_start = date_trunc('week', new.day)::date;
  end if;
  -- Yuqori sinflar: sport o'rniga qolgan 4 mezon yig'indisining 25% i (kunlik maksimal 51 saqlanadi)
  if public.yurt_upper(new.student_id) then
    new.sport := case when coalesce(new.book, new.behavior, new.kindness, new.activity) is null then null
                      else round((coalesce(new.book, 0) + coalesce(new.behavior, 0) + coalesce(new.kindness, 0) + coalesce(new.activity, 0)) * 0.25)::int end;
  end if;
  return new;
end $function$;
-- Nomi "a_" bilan boshlanadi: yk_done (yakunlanganini belgilash) dan oldin ishlaydi
drop trigger if exists a_yurt_fill on public.daily_scores;
create trigger a_yurt_fill before insert or update on public.daily_scores for each row execute function public.yurt_daily_fill();

-- Koordinator kunni yakunladi deb hisoblanishi: Ota-onaga yaxshilik (ota-ona belgilaydi), yuqori sinflarda Sport va
-- 1-sinfda Kitob o'qish talab qilinmaydi
create or replace function public.yk_mark_done()
 returns trigger
 language plpgsql
 security definer
 set search_path to 'public'
as $function$
declare g text; g1 boolean; up boolean; done boolean;
begin
  new.updated_at := now();
  if tg_table_name = 'rep_daily' then
    done := new.att is not null and (new.att = 0 or (new.hw is not null and new.test is not null and new.grade is not null));
  else
    select c.grp into g from public.students s join public.classes c on c.id = s.class_id where s.id = new.student_id;
    if coalesce(g, '') <> '' then
      done := new.att is not null and (new.att = 0 or (new.hw is not null and new.activity is not null and new.behavior is not null));
    else
      g1 := public.yk_g1((select s.class_id from public.students s where s.id = new.student_id));
      up := public.yurt_upper(new.student_id);
      done := new.att is not null and (new.att = 0 or ((g1 or new.book is not null) and (up or new.sport is not null)
              and new.behavior is not null and new.activity is not null));
    end if;
  end if;
  if not done then new.done_at := null;
  elsif new.done_at is null then new.done_at := now();
  end if;
  return new;
end $function$;

notify pgrst, 'reload schema';

-- ################################ 11-faolliksiz ################################
-- =====================================================================================
-- Yurt School: 1- va 2-guruh (asosiy) sinflarida "Fanlardagi faollik" yo'q
-- Avval 10-baholash-qoidalari.sql ishga tushirilgan bo'lishi kerak.
-- Koordinator endi to'ldiradigan kunlik vazifalar:
--   1-sinf:     Davomat, Sport, Odoblar, Ota-onaga yaxshilik (ota-ona juma kuni)
--   2–4-sinf:   Davomat, Kitob o'qish, Sport, Odoblar, Ota-onaga yaxshilik
--   5–9-sinf:   Davomat, Kitob o'qish, Odoblar, Ota-onaga yaxshilik
-- Kunlik maksimal 51 ball saqlanadi: olib tashlangan mezonlar bali qolganlariga mutanosib ravishda bazada
-- avtomatik yoziladi (1-sinf va 5–9-sinf: ×5/3, 2–4-sinf: ×1.25). Barcha reytinglar va tangalar o'zgarishsiz ishlaydi.
-- Qayta ishga tushirish xavfsiz.
-- =====================================================================================

-- Sinf turi: 'g1' — 1-sinf, 'quyi' — 2–4-sinf, 'yuqori' — 5–9-sinf; fan guruhlari va repetitorlar uchun null
create or replace function public.yurt_ctype(p_student uuid)
 returns text
 language sql
 stable security definer
 set search_path to 'public'
as $function$
  select case when c.kind = 'sinf' and coalesce(c.grp, '') = '' and coalesce(c.subject, '') = '' then
           case when g = 1 then 'g1' when g between 2 and 4 then 'quyi' when g >= 5 then 'yuqori' end end
    from public.students s join public.classes c on c.id = s.class_id,
         lateral (select coalesce(c.grade, nullif(substring(c.name from '^\s*(\d+)'), '')::int, 0) as g) x
   where s.id = p_student
$function$;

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
  if t = 'g1' then            -- Sport, Odoblar, Yaxshilik (30) → faollik ustuniga 1/3; bazada ×1.25 → 50
    s := case when coalesce(new.sport, new.behavior, new.kindness) is null then null
              else coalesce(new.sport, 0) + coalesce(new.behavior, 0) + coalesce(new.kindness, 0) end;
    new.activity := round(s::numeric / 3)::int;
  elsif t = 'quyi' then       -- Kitob, Sport, Odoblar, Yaxshilik (40) → faollik ustuniga 1/4 → 50
    s := case when coalesce(new.book, new.sport, new.behavior, new.kindness) is null then null
              else coalesce(new.book, 0) + coalesce(new.sport, 0) + coalesce(new.behavior, 0) + coalesce(new.kindness, 0) end;
    new.activity := round(s::numeric / 4)::int;
  elsif t = 'yuqori' then     -- Kitob, Odoblar, Yaxshilik (30) → sport va faollik ustunlariga jami 2/3 → 50
    s := case when coalesce(new.book, new.behavior, new.kindness) is null then null
              else coalesce(new.book, 0) + coalesce(new.behavior, 0) + coalesce(new.kindness, 0) end;
    new.sport := round(s::numeric / 3)::int;
    new.activity := round(s::numeric * 2 / 3)::int - round(s::numeric / 3)::int;
  end if;
  return new;
end $function$;
drop trigger if exists a_yurt_fill on public.daily_scores;
create trigger a_yurt_fill before insert or update on public.daily_scores for each row execute function public.yurt_daily_fill();

-- Koordinator kunni yakunladi deb hisoblanishi: avtomatik ustunlar (faollik, yuqori sinflarda sport) va
-- ota-ona belgilaydigan "Ota-onaga yaxshilik" talab qilinmaydi
create or replace function public.yk_mark_done()
 returns trigger
 language plpgsql
 security definer
 set search_path to 'public'
as $function$
declare g text; t text; done boolean;
begin
  new.updated_at := now();
  if tg_table_name = 'rep_daily' then
    done := new.att is not null and (new.att = 0 or (new.hw is not null and new.test is not null and new.grade is not null));
  else
    select c.grp into g from public.students s join public.classes c on c.id = s.class_id where s.id = new.student_id;
    if coalesce(g, '') <> '' then
      done := new.att is not null and (new.att = 0 or (new.hw is not null and new.activity is not null and new.behavior is not null));
    else
      t := public.yurt_ctype(new.student_id);
      done := new.att is not null and (new.att = 0 or (new.behavior is not null
              and (t = 'g1' or new.book is not null) and (t = 'yuqori' or new.sport is not null)));
    end if;
  end if;
  if not done then new.done_at := null;
  elsif new.done_at is null then new.done_at := now();
  end if;
  return new;
end $function$;

-- Mavjud yozuvlarni yangi qoida bo'yicha qayta hisoblash (asosiy sinflar)
update public.daily_scores d set att = d.att where public.yurt_ctype(d.student_id) is not null;

notify pgrst, 'reload schema';

-- ################################ 12-sportsiz-2-4 ################################
-- =====================================================================================
-- Yurt School: 2–4-sinflarda ham Sport yo'q (1-sinfda Sport qoladi)
-- Avval 10-baholash-qoidalari.sql va 11-faolliksiz.sql ishga tushirilgan bo'lishi kerak.
-- Koordinator: 1-sinf — Davomat, Sport, Odoblar; 2–9-sinf — Davomat, Kitob o'qish, Odoblar.
-- (Ota-onaga yaxshilik — ota-ona juma kuni.) Kunlik maksimal 51 saqlanadi: 2–9-sinflarda sport va faollik
-- ustunlariga bazada avtomatik ball yoziladi (×5/3). Qayta ishga tushirish xavfsiz.
-- =====================================================================================

-- Sinf turi: 'g1' — 1-sinf; 'yuqori' — Sportsiz sinflar (2–9); fan guruhlari va repetitorlar uchun null
create or replace function public.yurt_ctype(p_student uuid)
 returns text
 language sql
 stable security definer
 set search_path to 'public'
as $function$
  select case when c.kind = 'sinf' and coalesce(c.grp, '') = '' and coalesce(c.subject, '') = '' then
           case when g = 1 then 'g1' when g >= 2 then 'yuqori' end end
    from public.students s join public.classes c on c.id = s.class_id,
         lateral (select coalesce(c.grade, nullif(substring(c.name from '^\s*(\d+)'), '')::int, 0) as g) x
   where s.id = p_student
$function$;

-- Mavjud yozuvlarni yangi qoida bo'yicha qayta hisoblash (2–4-sinflar)
update public.daily_scores d set att = d.att where public.yurt_ctype(d.student_id) is not null;

notify pgrst, 'reload schema';


-- =====================================================================================
-- yurt/sql/16-yuksalish-imkoniyatlari.sql
-- =====================================================================================
-- =====================================================================================
-- Yurt School: Samarqand Yuksalish maktabidagi imkoniyatlar — BITTA YANGILANISHDA
--  1) Ota-onaga BARCHA baholar (fan, guruh, repetitor) — kim, qachon qo'ygan; bosh sahifada «Bugungi baholar»
--  2) Ota-ona profili: «Reyting va o'rinlar» — sinf, maktab va har bir guruh/fan bo'yicha o'rin
--  4) Guruh/fan baholarini asosiy sinfdagi farzandga AVTOMATIK bog'lash (ism o'xshashligi), har kuni 06:30
--  5) Haftalik «Ota-onaga yaxshilik» so'rovnomasi eslatmasi: juma va yakshanba 18:00 (bildirishnoma)
--  6) «Baho qo'yilmaganlar»: admin, sinf rahbari va o'qituvchi uchun; har kuni 15:00 eslatma
--  8) Guruh o'qituvchisi: ota-ona telefoni va bitta tugma bilan qo'ng'iroq; o'qituvchi o'z dars kunlarini belgilaydi
--  9) To'lov: naqd/karta, summa, yillik to'lov, kvitansiya, kunlik/oylik hisobot va uni yopish
-- 10) Buxgalter profili va kunlik xarajatlar
-- 11) Kuzatuvchi admin (hamma narsani ko'radi, o'zgartira olmaydi) va 2-darajali admin
-- 12) «Davomat to'liq emas» (admin panelida) — bazada qo'shimcha narsa talab qilmaydi
--
-- Yurt School Supabase loyihasi (yurt-school) → SQL Editor → shu faylni to'liq nusxalab → Run.
-- Yurt qoidalari (kunlik 51 ball, sportsiz/faolliksiz, juma kungi so'rovnoma, baho o'zgartirish sababi) o'zgarmaydi.
-- Qayta ishga tushirish xavfsiz.
-- =====================================================================================


-- ################################ 00-beh ################################
-- O'quvchi shu ota-onaning farzandimi (Yuksalish yangilanish-71)
create or replace function public.yk_is_my_kid(p_sid text) returns boolean
language sql stable security definer set search_path = public, auth as $$
  select exists (
    select 1 from public.student_private sp
     where sp.student_id::text = p_sid
       and (sp.claimed_by = auth.uid()
            or right(regexp_replace(coalesce(sp.parent_phone, ''), '\D', '', 'g'), 9)
               = (select substring(u.email from '^p(\d{9})@') from auth.users u where u.id = auth.uid())))
  or exists (select 1 from public.profiles p where p.id = auth.uid() and p.student_id::text = p_sid)
  or exists (select 1 from public.my_kids() k where k.id::text = p_sid)
$$;
revoke all on function public.yk_is_my_kid(text) from public, anon;
grant execute on function public.yk_is_my_kid(text) to authenticated;

-- Repetitor topshiriq ustuni va kunlik foiz funksiyasi (reyting uchun; Yurt repetitor jadvali o'zgarmaydi)
alter table public.rep_daily add column if not exists task smallint;
create or replace function public.yk_rep_pct(p_att numeric, p_task numeric) returns numeric
language sql immutable as $$ select avg(v) from unnest(array[p_att * 100.0, p_task * 20.0]) v $$;
alter table public.daily_scores add column if not exists beh_band smallint;

-- ################################ 39 ################################
-- Yangilanish 39: 2-darajali admin (kuzatuvchi).
-- U o'qituvchi akkaunti (telefon + parol bilan kiradi), o'ziga biriktirilgan sinflarda oddiy o'qituvchi kabi ishlaydi,
-- qo'shimcha ravishda butun platformani KO'RADI (kuzatadi), lekin o'zgartira olmaydi:
-- o'zgartirish huquqlari (baho, to'lov, sozlama, parollar) faqat bosh adminda qoladi.
-- Bosh admin «O'qituvchilar» bo'limida o'qituvchiga «2-darajali admin» belgisini qo'yadi.
-- Supabase → SQL Editor ga to'liq nusxalab, "Run" bosing. Qayta ishga tushirish xavfsiz.

alter table public.profiles add column if not exists admin2 boolean not null default false;

create or replace function public.yk_admin2() returns boolean
language sql stable security definer set search_path = public as $$
  select coalesce((select p.admin2 from public.profiles p where p.id = auth.uid() and p.role = 'teacher'), false)
$$;
grant execute on function public.yk_admin2() to authenticated;

-- Bosh admin belgilaydi
create or replace function public.set_admin2(p_id uuid, p_on boolean) returns void
language plpgsql security definer set search_path = public as $$
begin
  if public.yk_role() is distinct from 'admin' then raise exception 'Faqat bosh admin' using errcode = '42501'; end if;
  update public.profiles set admin2 = coalesce(p_on, false) where id = p_id and role = 'teacher';
  if not found then raise exception 'O''qituvchi topilmadi'; end if;
end $$;
revoke all on function public.set_admin2(uuid, boolean) from public, anon;
grant execute on function public.set_admin2(uuid, boolean) to authenticated;

-- O'qituvchi o'z profilidagi admin2 belgisini o'zi o'zgartira olmasin
create or replace function public.yk_admin2_guard() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if new.admin2 is distinct from old.admin2 and public.yk_role() is distinct from 'admin' and current_user not in ('postgres', 'supabase_admin', 'service_role') then
    new.admin2 := old.admin2;
  end if;
  return new;
end $$;
drop trigger if exists yk_admin2_guard on public.profiles;
create trigger yk_admin2_guard before update on public.profiles for each row execute function public.yk_admin2_guard();

-- Faqat O'QISH huquqi: barcha jadvallarga (maxfiylari bundan mustasno) 2-darajali admin uchun "select" qoidasi
do $$
declare t text;
begin
  for t in select c.relname from pg_class c join pg_namespace n on n.oid = c.relnamespace
            where n.nspname = 'public' and c.relkind = 'r' and c.relrowsecurity
              and c.relname not in ('student_private', 'class_codes', 'tk_config', 'push_secret', 'push_subs', 'staff_devices',
                                    'parent_code_fail', 'parent_pw_set', 'sms_config', 'sms_settings', 'sms_secret', 'parent_checkin') loop
    execute format('drop policy if exists admin2_read on public.%I', t);
    execute format('create policy admin2_read on public.%I for select to authenticated using (public.yk_admin2())', t);
  end loop;
end $$;

-- O'qituvchilar reytingi: 2-darajali admin ham barcha o'qituvchilarni ko'radi
create or replace function public.teacher_rating(p_from date, p_to date)
returns table (user_id uuid, full_name text, phone text, classes text, class_days int, on_time int, late int, missed int, score int)
language sql stable security definer set search_path = public as $$
with nowt as (select (now() at time zone 'Asia/Tashkent') t),
cut as (  -- bugungi kun faqat 21:00 dan keyin hisoblanadi
  select case when (select t from nowt)::time >= time '21:00' then (select t from nowt)::date
              else (select t from nowt)::date - 1 end as last_day
),
cls as (
  select c.id, c.name, (c.kind is distinct from 'rep' and coalesce(c.grp, '') = '') as is_main from public.classes c
),
st as (select s.id, s.class_id from public.students s where coalesce(btrim(s.full_name), '') <> ''),
sd as (  -- maktab ish kunlari: asosiy sinflarning birortasida baho bor kunlar
  select distinct ds.day from public.daily_scores ds
    join public.students s on s.id = ds.student_id join cls c on c.id = s.class_id and c.is_main
   where ds.day between p_from and least(p_to, (select last_day from cut))
),
cday as (
  select c.id as class_id, sd.day from cls c join sd on c.is_main
  union
  select s.class_id, ds.day from public.daily_scores ds join public.students s on s.id = ds.student_id
    join cls c on c.id = s.class_id and not c.is_main
   where ds.day between p_from and least(p_to, (select last_day from cut))
  union
  select s.class_id, r.day from public.rep_daily r join public.students s on s.id = r.student_id
   where r.day between p_from and least(p_to, (select last_day from cut))
),
rws as (
  select student_id, day, done_at from public.daily_scores where day between p_from and p_to
  union all
  select student_id, day, done_at from public.rep_daily where day between p_from and p_to
),
cstat as (
  select cd.class_id, cd.day, count(st.id) as n,
         count(r.student_id) filter (where r.done_at is not null) as done,
         count(r.student_id) filter (where r.done_at <= ((cd.day + time '21:00') at time zone 'Asia/Tashkent')) as ok
    from cday cd join st on st.class_id = cd.class_id
    left join rws r on r.student_id = st.id and r.day = cd.day
   group by cd.class_id, cd.day
),
tc as (
  select t.user_id, t.class_id from public.teacher_classes t
   where public.yk_role() = 'admin' or public.yk_admin2() or t.user_id = auth.uid()
)
select p.id, p.full_name, p.phone,
       (select string_agg(c.name, ', ' order by c.name) from tc t2 join public.classes c on c.id = t2.class_id where t2.user_id = p.id),
       count(cs.class_id)::int,
       (count(cs.class_id) filter (where cs.ok = cs.n))::int,
       (count(cs.class_id) filter (where cs.done = cs.n and cs.ok < cs.n))::int,
       (count(cs.class_id) filter (where cs.done < cs.n))::int,
       greatest(0, 100 - 2 * (count(cs.class_id) filter (where cs.done = cs.n and cs.ok < cs.n))
                       - 5 * (count(cs.class_id) filter (where cs.done < cs.n)))::int
  from public.profiles p
  join (select distinct user_id from tc) u on u.user_id = p.id
  left join tc on tc.user_id = p.id
  left join cstat cs on cs.class_id = tc.class_id
 group by p.id, p.full_name, p.phone
 order by 9 desc, 6 desc, 2
$$;

-- Ota-onalar ulanishi: 2-darajali admin ham ko'radi, lekin parollarni (kodlarni) — yo'q
drop function if exists public.parent_links();
create function public.parent_links()
returns table (student_id text, class_id bigint, slot int, full_name text, phone text,
               akk boolean, kirgan boolean, last_seen timestamptz, push boolean, pw_class text, opens int, gen boolean, code text)
language plpgsql stable security definer set search_path = public, auth as $$
begin
  if public.yk_role() is distinct from 'admin' and not public.yk_admin2() then raise exception 'Faqat admin ko''radi' using errcode = '42501'; end if;
  return query
  with s as (
    select st.id, st.class_id, st.slot, st.full_name, sp.claimed_by, sp.code,
           case when length(d.v) = 9 then d.v end as ph
      from public.students st
      left join public.student_private sp on sp.student_id = st.id
      cross join lateral (select right(regexp_replace(coalesce(sp.parent_phone, ''), '\D', '', 'g'), 9) as v) d
     where btrim(coalesce(st.full_name, '')) <> ''
  ), u as (
    select s.*, coalesce(a1.id, a2.id) as uid, coalesce(a1.created_at, a2.created_at) as ac,
           coalesce(a1.last_sign_in_at, a2.last_sign_in_at) as ls
      from s
      left join auth.users a1 on a1.id = s.claimed_by
      left join auth.users a2 on a1.id is null and s.ph is not null and a2.email = 'p' || s.ph || '@ota.yuksalish.app'
  ), g as (
    select u.*,
           u.uid is not null and (
             exists (select 1 from public.parent_pw_log pl2 where pl2.phone = u.ph)
             or exists (select 1 from public.profiles pr where pr.id = u.uid and coalesce(to_jsonb(pr) ->> 'full_name', '') like 'Ota-ona:%')
             or (select count(*) from auth.users b where b.email like 'p%@ota.yuksalish.app'
                   and b.created_at between u.ac - interval '2 minutes' and u.ac + interval '2 minutes') >= 3) as gn,
           (select max(se.updated_at) from auth.sessions se where se.user_id = u.uid and se.updated_at > u.ac + interval '5 minutes') as su
      from u
  )
  select u.id::text, u.class_id::bigint, u.slot::int, u.full_name::text, u.ph,
         u.uid is not null,
         -- Kirgan: ilovani ochgan, yoki akkaunt ochilgandan keyin parol bilan kirgan, yoki o'zi ro'yxatdan o'tgan
         u.uid is not null and (ps.user_id is not null or u.ls > u.ac + interval '5 minutes' or u.su is not null or not u.gn),
         case when u.uid is not null then greatest(
           ps.seen_at,
           case when u.ls > u.ac + interval '5 minutes' or not u.gn then u.ls end,
           u.su) end,
         u.uid is not null and exists (select 1 from public.push_subs p where p.user_id = u.uid),
         pl.class_name::text,
         coalesce(ps.opens, 0)::int,
         u.gn,
         case when public.yk_role() = 'admin' then upper(btrim(u.code)) end::text  -- parol (kod) faqat bosh adminga
    from g u
    left join public.parent_seen ps on ps.user_id = u.uid
    left join public.parent_pw_log pl on pl.phone = u.ph
   order by u.class_id, u.slot;
end $$;
revoke all on function public.parent_links() from public, anon;
grant execute on function public.parent_links() to authenticated;

-- Ota-onalar savolnomasi natijasi
create or replace function public.checkin_stats(p_days int default 14)
returns table (day date, javob int, talk int, kun int, qiziqish int, orzu int)
language plpgsql stable security definer set search_path = public as $$
begin
  if public.yk_role() is distinct from 'admin' and not public.yk_admin2() then raise exception 'Faqat admin' using errcode = '42501'; end if;
  return query
  select c.day, count(*)::int,
         round(100.0 * count(*) filter (where c.q_talk) / count(*))::int,
         round(100.0 * count(*) filter (where c.q_day) / count(*))::int,
         round(100.0 * count(*) filter (where c.q_interest) / count(*))::int,
         round(100.0 * count(*) filter (where c.q_dream) / count(*))::int
    from public.parent_checkin c
   where c.day > (now() at time zone 'Asia/Tashkent')::date - greatest(p_days, 1)
   group by c.day order by c.day desc;
end $$;

notify pgrst, 'reload schema';

-- ################################ 57 ################################
-- ============ 2. Buxgalter ============
alter table public.profiles add column if not exists bux boolean not null default false;

create or replace function public.yk_bux() returns boolean
language sql stable security definer set search_path = public as $$
  select coalesce((select p.bux from public.profiles p where p.id = auth.uid() and p.role = 'teacher'), false)
$$;
grant execute on function public.yk_bux() to authenticated;

create or replace function public.set_bux(p_id uuid, p_on boolean) returns void
language plpgsql security definer set search_path = public as $$
begin
  if public.yk_role() is distinct from 'admin' then raise exception 'Faqat bosh admin' using errcode = '42501'; end if;
  update public.profiles set bux = coalesce(p_on, false) where id = p_id and role = 'teacher';
  if not found then raise exception 'O''qituvchi topilmadi'; end if;
end $$;
revoke all on function public.set_bux(uuid, boolean) from public, anon;
grant execute on function public.set_bux(uuid, boolean) to authenticated;

-- O'qituvchi o'z belgisini o'zi o'zgartira olmasin
create or replace function public.yk_bux_guard() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if new.bux is distinct from old.bux and public.yk_role() is distinct from 'admin' and current_user not in ('postgres', 'supabase_admin', 'service_role') then
    new.bux := old.bux;
  end if;
  return new;
end $$;
drop trigger if exists yk_bux_guard on public.profiles;
create trigger yk_bux_guard before update on public.profiles for each row execute function public.yk_bux_guard();

-- Huquqlar: to'lovlar — o'qish va yozish; o'quvchilar va sinflar — faqat o'qish (parollar/kodlar ko'rinmaydi)
grant select, insert, update on public.payments to authenticated;
drop policy if exists bux_all on public.payments;
create policy bux_all on public.payments for all to authenticated using (public.yk_bux()) with check (public.yk_bux());
drop policy if exists bux_read on public.students;
create policy bux_read on public.students for select to authenticated using (public.yk_bux());
drop policy if exists bux_read on public.classes;
create policy bux_read on public.classes for select to authenticated using (public.yk_bux());

-- Ota-ona telefoni (kod/parolsiz) — buxgalter va admin uchun
create or replace function public.bux_phones() returns table (student_id text, parent_phone text)
language sql stable security definer set search_path = public as $$
  select sp.student_id::text, sp.parent_phone from public.student_private sp
   where public.yk_bux() or public.yk_role() = 'admin'
$$;
revoke all on function public.bux_phones() from public, anon;
grant execute on function public.bux_phones() to authenticated;

notify pgrst, 'reload schema';

select full_name as "O'qituvchilar", case when bux then '💰 buxgalter' else '' end as belgi
  from public.profiles where role = 'teacher' and bux;

-- ################################ 58 ################################
-- Yangilanish 58: Yillik (10 oylik) to'lov.
--  Admin yoki buxgalter o'quvchiga «Yillik to'lov» belgisini qo'yadi — o'quv yilining 10 oyi (sentyabr–iyun)
--  birdaniga «to'langan» bo'ladi (to'langan sana — bugun). Ota-ona profilida «to'lov qiling» eslatmasi va
--  to'lov SMS'i chiqmaydi. Belgi olib tashlansa — shu yillik to'lov bilan belgilangan oylar bekor qilinadi.
-- Supabase → SQL Editor ga to'liq nusxalab, "Run" bosing (loyiha: yurt-school). Qayta ishga tushirish xavfsiz.

alter table public.payments add column if not exists yearly boolean not null default false;

create or replace function public.set_yearly(p_sid text, p_on boolean) returns int
language plpgsql security definer set search_path = public as $$
declare t date := (now() at time zone 'Asia/Tashkent')::date;
        sy int := case when extract(month from t) >= 9 then extract(year from t)::int else extract(year from t)::int - 1 end;
        sid public.students.id%type; n int;
begin
  if not (public.yk_role() = 'admin' or coalesce(public.yk_bux(), false)) then
    raise exception 'Faqat admin yoki buxgalter' using errcode = '42501';
  end if;
  select id into sid from public.students where id::text = p_sid;
  if sid is null then raise exception 'O''quvchi topilmadi'; end if;
  if p_on then
    insert into public.payments (student_id, month, paid, paid_on, yearly)
    select sid, make_date(case when m >= 9 then sy else sy + 1 end, m, 1), true, t, true
      from unnest(array[9, 10, 11, 12, 1, 2, 3, 4, 5, 6]) m
    on conflict (student_id, month) do update
      -- oldin alohida to'langan oy o'zgarmaydi (belgi olib tashlansa ham to'langanligicha qoladi)
      set yearly = public.payments.yearly or not public.payments.paid, paid = true,
          paid_on = case when public.payments.paid then public.payments.paid_on else excluded.paid_on end;
  else
    update public.payments set paid = false, paid_on = null, yearly = false
     where student_id = sid and yearly and month between make_date(sy, 9, 1) and make_date(sy + 1, 6, 1);
  end if;
  get diagnostics n = row_count;
  return n;
end $$;
revoke all on function public.set_yearly(text, boolean) from public, anon;
grant execute on function public.set_yearly(text, boolean) to authenticated;

notify pgrst, 'reload schema';

-- ################################ 59 ################################
-- Yangilanish 59: To'lov kvitansiyasi.
--  - To'lov belgilanganda: to'lov usuli (naqd / karta), summa (ixtiyoriy) va QABUL QILGAN xodim
--    (buxgalter yoki admin — kim belgilagan bo'lsa, uning ism-familiyasi) avtomatik yoziladi.
--  - Har bir to'lovga kvitansiya raqami beriladi; kvitansiya PDF'da «To'lov amalga oshirildi» ko'k shtampi bilan chiqadi.
--  - Yillik (10 oylik) to'lovda ham usul va summa saqlanadi.
-- Supabase → SQL Editor ga to'liq nusxalab, "Run" bosing (loyiha: yurt-school). Avval 57 va 58 ishga tushgan bo'lsin.
-- Qayta ishga tushirish xavfsiz.

alter table public.payments add column if not exists method text;
alter table public.payments drop constraint if exists payments_method_chk;
alter table public.payments add constraint payments_method_chk check (method in ('naqd', 'karta'));
alter table public.payments add column if not exists amount numeric(14, 0);
alter table public.payments add column if not exists received_by uuid;
alter table public.payments add column if not exists received_name text;
alter table public.payments add column if not exists received_at timestamptz;
alter table public.payments add column if not exists rec_no bigint generated by default as identity;

-- Kim qabul qilgani — bazaning o'zi yozadi (soxtalashtirib bo'lmaydi)
create or replace function public.yk_pay_recv() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if new.paid and (tg_op = 'INSERT' or not coalesce(old.paid, false)) then
    new.received_by := auth.uid();
    new.received_name := (select p.full_name from public.profiles p where p.id = auth.uid());
    new.received_at := now();
  elsif not new.paid then
    new.method := null; new.amount := null; new.received_by := null; new.received_name := null; new.received_at := null;
  end if;
  return new;
end $$;
drop trigger if exists yk_pay_recv on public.payments;
create trigger yk_pay_recv before insert or update on public.payments for each row execute function public.yk_pay_recv();

-- Yillik to'lov: usul va summa bilan
drop function if exists public.set_yearly(text, boolean);
create or replace function public.set_yearly(p_sid text, p_on boolean, p_method text default null, p_amount numeric default null) returns int
language plpgsql security definer set search_path = public as $$
declare t date := (now() at time zone 'Asia/Tashkent')::date;
        sy int := case when extract(month from t) >= 9 then extract(year from t)::int else extract(year from t)::int - 1 end;
        sid public.students.id%type; n int;
begin
  if not (public.yk_role() = 'admin' or coalesce(public.yk_bux(), false)) then
    raise exception 'Faqat admin yoki buxgalter' using errcode = '42501';
  end if;
  if p_on and p_method is not null and p_method not in ('naqd', 'karta') then raise exception 'To''lov usuli: naqd yoki karta'; end if;
  select id into sid from public.students where id::text = p_sid;
  if sid is null then raise exception 'O''quvchi topilmadi'; end if;
  if p_on then
    insert into public.payments (student_id, month, paid, paid_on, yearly, method, amount)
    select sid, make_date(case when m >= 9 then sy else sy + 1 end, m, 1), true, t, true, p_method, p_amount
      from unnest(array[9, 10, 11, 12, 1, 2, 3, 4, 5, 6]) m
    on conflict (student_id, month) do update
      -- oldin alohida to'langan oy o'zgarmaydi (belgi olib tashlansa ham to'langanligicha qoladi)
      set yearly = public.payments.yearly or not public.payments.paid,
          method = case when public.payments.paid then public.payments.method else excluded.method end,
          amount = case when public.payments.paid then public.payments.amount else excluded.amount end,
          paid_on = case when public.payments.paid then public.payments.paid_on else excluded.paid_on end,
          paid = true;
  else
    update public.payments set paid = false, paid_on = null, yearly = false
     where student_id = sid and yearly and month between make_date(sy, 9, 1) and make_date(sy + 1, 6, 1);
  end if;
  get diagnostics n = row_count;
  return n;
end $$;
revoke all on function public.set_yearly(text, boolean, text, numeric) from public, anon;
grant execute on function public.set_yearly(text, boolean, text, numeric) to authenticated;

notify pgrst, 'reload schema';

-- ################################ 60 ################################
-- Yangilanish 60: To'lovlar bo'yicha KUNLIK va OYLIK hisobot (buxgalter va admin).
--  - Hisobot bazada aniq hisoblanadi: har bir to'lov (o'quvchi, sinf, oy, summa, naqd/karta, qabul qilgan xodim, vaqt);
--    yillik (10 oylik) to'lov BIR MARTA hisoblanadi.
--  - «Hisobotni yopish»: jami summalar (naqd, karta, umumiy) muhrlanadi; yopilgan kun/oy to'lovlarini buxgalter
--    o'zgartira olmaydi (faqat bosh admin hisobotni qayta ochishi mumkin).
-- Supabase → SQL Editor ga to'liq nusxalab, "Run" bosing (loyiha: yurt-school). Avval 57–59 ishga tushgan bo'lsin.
-- Qayta ishga tushirish xavfsiz.

create or replace function public.yk_pay_staff() returns boolean
language sql stable security definer set search_path = public as $$
  select public.yk_role() = 'admin' or coalesce(public.yk_bux(), false) or coalesce(public.yk_admin2(), false)
$$;
grant execute on function public.yk_pay_staff() to authenticated;

-- Hisobot qatorlari (davr bo'yicha, to'langan sana asosida)
create or replace function public.pay_report(p_from date, p_to date)
returns table (student_id text, full_name text, class_id bigint, class_name text, month date, yearly boolean,
               amount numeric, method text, received_name text, paid_on date, received_at timestamptz, rec_no bigint)
language sql stable security definer set search_path = public as $$
  with p as (
    select * from public.payments where paid and paid_on between p_from and p_to and public.yk_pay_staff()),
  r as (
    select * from p where not yearly
    union all
    select distinct on (student_id, paid_on) * from p where yearly order by student_id, paid_on, month)
  select r.student_id::text, s.full_name, c.id, c.name, r.month, r.yearly, r.amount, r.method, r.received_name,
         r.paid_on, r.received_at, r.rec_no
    from r join public.students s on s.id = r.student_id left join public.classes c on c.id = s.class_id
   order by r.paid_on, c.grade nulls last, c.name, s.full_name, r.month
$$;
revoke all on function public.pay_report(date, date) from public, anon;
grant execute on function public.pay_report(date, date) to authenticated;

-- Yopilgan hisobotlar
create table if not exists public.pay_reports (
  id bigint generated by default as identity primary key,
  kind text not null check (kind in ('kun', 'oy')),
  period date not null,
  d_from date not null,
  d_to date not null,
  cnt int not null,
  cash numeric(16, 0) not null,
  card numeric(16, 0) not null,
  total numeric(16, 0) not null,
  no_amount int not null,
  rows jsonb not null,
  closed_by uuid default auth.uid(),
  closed_name text,
  closed_at timestamptz not null default now(),
  unique (kind, period)
);
alter table public.pay_reports enable row level security;
revoke all on public.pay_reports from anon, authenticated;
grant select on public.pay_reports to authenticated;
drop policy if exists pay_reports_read on public.pay_reports;
create policy pay_reports_read on public.pay_reports for select to authenticated using (public.yk_pay_staff());

create or replace function public.close_pay_report(p_kind text, p_period date) returns public.pay_reports
language plpgsql security definer set search_path = public as $$
declare a date; b date; res public.pay_reports;
begin
  if not (public.yk_role() = 'admin' or coalesce(public.yk_bux(), false)) then
    raise exception 'Faqat buxgalter yoki admin' using errcode = '42501';
  end if;
  if p_kind = 'kun' then a := p_period; b := p_period;
  elsif p_kind = 'oy' then a := date_trunc('month', p_period)::date; b := (date_trunc('month', p_period) + interval '1 month - 1 day')::date;
  else raise exception 'Hisobot turi: kun yoki oy'; end if;
  if b > (now() at time zone 'Asia/Tashkent')::date then raise exception 'Davr hali tugamagan'; end if;
  insert into public.pay_reports (kind, period, d_from, d_to, cnt, cash, card, total, no_amount, rows, closed_name)
  select p_kind, a, a, b, count(*)::int,
         coalesce(sum(amount) filter (where method = 'naqd'), 0),
         coalesce(sum(amount) filter (where method = 'karta'), 0),
         coalesce(sum(amount), 0),
         (count(*) filter (where amount is null))::int,
         coalesce(jsonb_agg(to_jsonb(x) order by x.paid_on, x.class_name, x.full_name), '[]'::jsonb),
         (select full_name from public.profiles where id = auth.uid())
    from public.pay_report(a, b) x
  on conflict (kind, period) do nothing
  returning * into res;
  if res.id is null then raise exception 'Bu hisobot allaqachon yopilgan'; end if;
  return res;
end $$;
revoke all on function public.close_pay_report(text, date) from public, anon;
grant execute on function public.close_pay_report(text, date) to authenticated;

create or replace function public.reopen_pay_report(p_id bigint) returns void
language plpgsql security definer set search_path = public as $$
begin
  if public.yk_role() is distinct from 'admin' then raise exception 'Faqat bosh admin qayta ocha oladi' using errcode = '42501'; end if;
  delete from public.pay_reports where id = p_id;
end $$;
revoke all on function public.reopen_pay_report(bigint) from public, anon;
grant execute on function public.reopen_pay_report(bigint) to authenticated;

-- Yopilgan kun/oy to'lovlarini o'zgartirib bo'lmaydi (bosh admin bundan mustasno — u avval hisobotni qayta ochadi)
create or replace function public.yk_pay_lock() returns trigger
language plpgsql security definer set search_path = public as $$
declare d1 date; d2 date;
begin
  if current_user in ('postgres', 'supabase_admin', 'service_role') then return coalesce(new, old); end if;
  if tg_op in ('UPDATE', 'DELETE') and old.paid then d1 := old.paid_on; end if;
  if tg_op in ('INSERT', 'UPDATE') and new.paid then d2 := new.paid_on; end if;
  if tg_op = 'UPDATE' and old.paid = new.paid and old.paid_on is not distinct from new.paid_on
     and old.amount is not distinct from new.amount and old.method is not distinct from new.method then
    return new;  -- to'lovga taalluqli maydonlar o'zgarmagan
  end if;
  if exists (select 1 from public.pay_reports r where (d1 between r.d_from and r.d_to) or (d2 between r.d_from and r.d_to)) then
    raise exception 'Bu kunning hisoboti yopilgan — to''lovni o''zgartirib bo''lmaydi' using errcode = 'P0001';
  end if;
  return coalesce(new, old);
end $$;
drop trigger if exists yk_pay_lock on public.payments;
create trigger yk_pay_lock before insert or update or delete on public.payments for each row execute function public.yk_pay_lock();

notify pgrst, 'reload schema';

-- ################################ 67 ################################
-- Yangilanish 67: Buxgalter — Kunlik xarajatlar (maktab xodimlari va boshqa xarajatlar).
--   Har bir xarajat: sana, turi (xodimlarga, oziq-ovqat, kommunal, xo'jalik, transport, boshqa), kimga/izoh,
--   summa, naqd yoki karta, kim kiritgani. Buxgalter va bosh admin kiritadi; 2-darajali admin faqat ko'radi.
-- Supabase → SQL Editor ga to'liq nusxalab, "Run" bosing (loyiha: yurt-school). Avval 57 va 60 ishga tushgan bo'lsin.
-- Qayta ishga tushirish xavfsiz.

create table if not exists public.expenses (
  id bigint generated by default as identity primary key,
  day date not null default (now() at time zone 'Asia/Tashkent')::date,
  category text not null,
  recipient text,
  amount numeric(14, 0) not null check (amount > 0),
  method text not null default 'naqd' check (method in ('naqd', 'karta')),
  note text,
  created_by uuid default auth.uid(),
  created_name text,
  created_at timestamptz not null default now()
);
create index if not exists expenses_day_idx on public.expenses (day);
alter table public.expenses enable row level security;
grant select, insert, update, delete on public.expenses to authenticated;
grant usage, select on sequence public.expenses_id_seq to authenticated;

drop policy if exists exp_read on public.expenses;
create policy exp_read on public.expenses for select to authenticated using (public.yk_pay_staff());
drop policy if exists exp_write on public.expenses;
create policy exp_write on public.expenses for insert to authenticated
  with check (public.yk_role() = 'admin' or coalesce(public.yk_bux(), false));
drop policy if exists exp_edit on public.expenses;
create policy exp_edit on public.expenses for update to authenticated
  using (public.yk_role() = 'admin' or (coalesce(public.yk_bux(), false) and created_by = auth.uid()))
  with check (public.yk_role() = 'admin' or (coalesce(public.yk_bux(), false) and created_by = auth.uid()));
drop policy if exists exp_del on public.expenses;
create policy exp_del on public.expenses for delete to authenticated
  using (public.yk_role() = 'admin' or (coalesce(public.yk_bux(), false) and created_by = auth.uid()));

-- Kim kiritgani — bazaning o'zi yozadi
create or replace function public.yk_exp_who() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if tg_op = 'INSERT' then
    new.created_by := auth.uid();
    new.created_name := (select p.full_name from public.profiles p where p.id = auth.uid());
    new.created_at := now();
  else
    new.created_by := old.created_by; new.created_name := old.created_name; new.created_at := old.created_at;
  end if;
  new.category := btrim(new.category);
  return new;
end $$;
drop trigger if exists yk_exp_who on public.expenses;
create trigger yk_exp_who before insert or update on public.expenses for each row execute function public.yk_exp_who();

notify pgrst, 'reload schema';

-- ################################ 63 ################################
-- Yangilanish 63: Admin uchun «Baho qo'yilmaganlar» — tanlangan davrda (kun/hafta) har bir sinf/guruh bo'yicha
-- qaysi kuni qaysi o'quvchilarga baho to'liq qo'yilmagan va mas'ul o'qituvchi kim.
--   Asosiy sinflar (1–10): maktab ish kunlari (dushanba–juma, birorta sinfda baho bor kunlar) — har bir kun tekshiriladi;
--   guruhlar (3-, 4-, 6-guruh) va repetitor guruhlari: dars bo'lgan kunlar (o'qituvchi kamida bitta baho qo'ygan kunlar).
--   «To'liq» — o'qituvchilar reytingidagi kabi: davomat va barcha mezonlar qo'yilgan (kelmagan bo'lsa — faqat davomat).
-- Supabase → SQL Editor ga to'liq nusxalab, "Run" bosing (loyiha: yurt-school). Qayta ishga tushirish xavfsiz.

create or replace function public.grade_gaps(p_from date, p_to date)
returns table (class_id bigint, class_name text, day date, n int, done int, missing text[], teachers text)
language plpgsql stable security definer set search_path = public as $$
#variable_conflict use_column
begin
  if not (public.yk_role() = 'admin' or coalesce(public.yk_admin2(), false)) then
    raise exception 'Faqat admin' using errcode = '42501';
  end if;
  p_to := least(p_to, (now() at time zone 'Asia/Tashkent')::date);
  return query
  with cls as (
    select c.id, c.name, c.kind = 'rep' as rep, (c.kind is distinct from 'rep' and coalesce(c.grp, '') = '') as is_main
      from public.classes c),
  st as (select s.id, s.class_id, s.full_name, s.slot from public.students s where coalesce(btrim(s.full_name), '') <> ''),
  sd as (  -- maktab ish kunlari
    select distinct ds.day from public.daily_scores ds
      join public.students s on s.id = ds.student_id join cls c on c.id = s.class_id and c.is_main
     where ds.day between p_from and p_to and extract(isodow from ds.day) <= 5),
  cday as (
    select c.id as cid, sd.day from cls c join sd on c.is_main
    union
    select s.class_id, ds.day from public.daily_scores ds join public.students s on s.id = ds.student_id
      join cls c on c.id = s.class_id and not c.is_main and not c.rep
     where ds.day between p_from and p_to
    union
    select s.class_id, r.day from public.rep_daily r join public.students s on s.id = r.student_id
     where r.day between p_from and p_to),
  rws as (
    select student_id, day, done_at from public.daily_scores where day between p_from and p_to
    union all
    select student_id, day, done_at from public.rep_daily where day between p_from and p_to),
  g as (
    select cd.cid, cd.day, count(st.id)::int as n,
           (count(st.id) filter (where r.done_at is not null))::int as done,
           array_agg(st.full_name order by st.slot) filter (where r.done_at is null) as missing
      from cday cd join st on st.class_id = cd.cid
      left join rws r on r.student_id = st.id and r.day = cd.day
     group by cd.cid, cd.day)
  select g.cid, c.name, g.day, g.n, g.done, coalesce(g.missing, '{}'),
         (select string_agg(p.full_name || case when t.role = 'rahbar' then ' (sinf rahbari)' else '' end, ', '
                            order by t.role = 'rahbar' desc, p.full_name)
            from public.teacher_classes t join public.profiles p on p.id = t.user_id
           where t.class_id = g.cid and (not c.is_main or t.role = 'rahbar'))
    from g join cls c on c.id = g.cid
   order by g.day desc, (g.n - g.done) desc, c.name;
end $$;
revoke all on function public.grade_gaps(date, date) from public, anon;
grant execute on function public.grade_gaps(date, date) to authenticated;

notify pgrst, 'reload schema';

-- ################################ 64 ################################
-- Yangilanish 64: «Baho qo'yilmaganlar» — o'qituvchilar bo'yicha, har kunlik, jonli.
--  1) Dars jadvali: har bir o'qituvchi biriktirishiga (o'qituvchi + sinf/guruh) dars kunlari (Du–Sh) belgilanadi.
--  2) teacher_gaps(kun): o'qituvchi → sinf/guruh → baho qo'yilmagan o'quvchilar:
--       sinf rahbari (asosiy sinf) — har ish kuni (Du–Ju): kunlik vazifalar to'liqmi;
--       guruh / repetitor o'qituvchisi — jadvaldagi dars kunlari (jadval kiritilmagan bo'lsa — baho qo'ygan kunlari):
--         davomat va baholar to'liqmi;
--       fan o'qituvchisi (asosiy sinfda) — jadvaldagi dars kunlari: davomat va baho qo'yilganmi (fan baholari).
--  3) yangilanish-63 dagi xato tuzatildi («structure of query does not match function result type»).
-- Supabase → SQL Editor ga to'liq nusxalab, "Run" bosing (loyiha: yurt-school). Qayta ishga tushirish xavfsiz.

alter table public.teacher_classes add column if not exists days smallint[];

-- 63 dagi funksiya: turlar aniq ko'rsatildi
create or replace function public.grade_gaps(p_from date, p_to date)
returns table (class_id bigint, class_name text, day date, n int, done int, missing text[], teachers text)
language plpgsql stable security definer set search_path = public as $$
#variable_conflict use_column
begin
  if not (public.yk_role() = 'admin' or coalesce(public.yk_admin2(), false)) then
    raise exception 'Faqat admin' using errcode = '42501';
  end if;
  p_to := least(p_to, (now() at time zone 'Asia/Tashkent')::date);
  return query
  with cls as (
    select c.id::bigint as id, c.name::text as name, c.kind = 'rep' as rep,
           (c.kind is distinct from 'rep' and coalesce(c.grp, '') = '') as is_main
      from public.classes c),
  st as (select s.id, s.class_id::bigint as class_id, s.full_name::text as full_name, s.slot
           from public.students s where coalesce(btrim(s.full_name), '') <> ''),
  sd as (
    select distinct ds.day from public.daily_scores ds
      join public.students s on s.id = ds.student_id join cls c on c.id = s.class_id and c.is_main
     where ds.day between p_from and p_to and extract(isodow from ds.day) <= 5),
  cday as (
    select c.id as cid, sd.day from cls c join sd on c.is_main
    union
    select s.class_id::bigint, ds.day from public.daily_scores ds join public.students s on s.id = ds.student_id
      join cls c on c.id = s.class_id and not c.is_main and not c.rep
     where ds.day between p_from and p_to
    union
    select s.class_id::bigint, r.day from public.rep_daily r join public.students s on s.id = r.student_id
     where r.day between p_from and p_to),
  rws as (
    select student_id, day, done_at from public.daily_scores where day between p_from and p_to
    union all
    select student_id, day, done_at from public.rep_daily where day between p_from and p_to),
  g as (
    select cd.cid, cd.day, count(st.id)::int as n,
           (count(st.id) filter (where r.done_at is not null))::int as done,
           array_agg(st.full_name order by st.slot) filter (where r.done_at is null) as missing
      from cday cd join st on st.class_id = cd.cid
      left join rws r on r.student_id = st.id and r.day = cd.day
     group by cd.cid, cd.day)
  select g.cid, c.name, g.day, g.n, g.done, coalesce(g.missing, '{}'::text[]),
         (select string_agg(p.full_name::text || case when t.role = 'rahbar' then ' (sinf rahbari)' else '' end, ', '
                            order by t.role = 'rahbar' desc, p.full_name)
            from public.teacher_classes t join public.profiles p on p.id = t.user_id
           where t.class_id = g.cid and (not c.is_main or t.role = 'rahbar'))::text
    from g join cls c on c.id = g.cid
   order by g.day desc, (g.n - g.done) desc, c.name;
end $$;

-- O'qituvchilar bo'yicha: bir kun uchun
create or replace function public.teacher_gaps(p_day date)
returns table (user_id uuid, teacher text, phone text, class_id bigint, class_name text, role text, subject text,
               sched boolean, n int, done int, missing text[])
language plpgsql stable security definer set search_path = public as $$
#variable_conflict use_column
declare dw int := extract(isodow from p_day)::int;
begin
  if not (public.yk_role() = 'admin' or coalesce(public.yk_admin2(), false)) then
    raise exception 'Faqat admin' using errcode = '42501';
  end if;
  if p_day > (now() at time zone 'Asia/Tashkent')::date then return; end if;
  return query
  with tc as (
    select t.user_id, t.class_id::bigint as cid, coalesce(t.role, 'fan')::text as role, t.subject::text as subject, t.days,
           c.name::text as cname, c.kind = 'rep' as rep, (c.kind is distinct from 'rep' and coalesce(c.grp, '') = '') as is_main
      from public.teacher_classes t join public.classes c on c.id = t.class_id),
  st as (select s.id, s.class_id::bigint as class_id, s.full_name::text as full_name, s.slot
           from public.students s where coalesce(btrim(s.full_name), '') <> ''),
  has_rows as (  -- guruhda shu kuni biror baho bormi (jadval kiritilmagan guruhlar uchun)
    select distinct s.class_id::bigint as cid from public.daily_scores d join public.students s on s.id = d.student_id where d.day = p_day
    union
    select distinct s.class_id::bigint from public.rep_daily r join public.students s on s.id = r.student_id where r.day = p_day),
  act as (  -- shu kuni dars/vazifa bo'lgan biriktirishlar
    select tc.* from tc
     where (tc.is_main and tc.role = 'rahbar' and dw <= 5)
        or (tc.is_main and tc.role <> 'rahbar' and tc.days is not null and dw = any(tc.days))
        or (not tc.is_main and tc.days is not null and dw = any(tc.days))
        or (not tc.is_main and tc.days is null and tc.cid in (select cid from has_rows))),
  chk as (
    select a.user_id, a.cid, st.full_name, st.slot,
           case when a.is_main and a.role <> 'rahbar' then
                  exists (select 1 from public.subject_scores ss where ss.student_id = st.id and ss.day = p_day and ss.teacher_id = a.user_id
                                and ss.att is not null and (ss.att = 0 or ss.grade is not null))
                when a.rep then exists (select 1 from public.rep_daily r where r.student_id = st.id and r.day = p_day and r.done_at is not null)
                else exists (select 1 from public.daily_scores d where d.student_id = st.id and d.day = p_day and d.done_at is not null) end as ok
      from act a join st on st.class_id = a.cid)
  select a.user_id, p.full_name::text, p.phone::text, a.cid, a.cname, a.role, a.subject, a.days is not null,
         (select count(*) from chk where chk.user_id = a.user_id and chk.cid = a.cid)::int,
         (select count(*) from chk where chk.user_id = a.user_id and chk.cid = a.cid and chk.ok)::int,
         coalesce((select array_agg(chk.full_name order by chk.slot) from chk where chk.user_id = a.user_id and chk.cid = a.cid and not chk.ok), '{}'::text[])
    from act a join public.profiles p on p.id = a.user_id
   order by p.full_name, a.cname;
end $$;
revoke all on function public.teacher_gaps(date) from public, anon;
grant execute on function public.teacher_gaps(date) to authenticated;

notify pgrst, 'reload schema';

-- ################################ 77 ################################
-- Yangilanish 77: «Baholanmaganlar» takomillashtirildi + har kuni soat 15:00 da eslatma.
--   1) class_gaps(sinf, kun): SINF RAHBARIGA — qaysi fan/guruh ustozi qaysi o'quvchisini baholamagan
--      (asosiy sinfdagi fan o'qituvchilari, guruhlar — Matematika, Ingliz tili, Arab/Koreys tili, repetitor — va kunlik vazifalar).
--   2) my_gaps(kun): har bir o'qituvchiga — o'zi bugun baholamagan o'quvchilar.
--   3) Har kuni (dushanba–shanba) soat 15:00 da baholamagan o'qituvchi va sinf rahbarlariga telefon eslatmasi
--      (o'qituvchi platformada «Eslatmalarni yoqish» tugmasini bosgan bo'lishi kerak).
--   Dars bo'lgan kun — O'qituvchilar bo'limidagi «Dars kunlari» bo'yicha (sinf rahbari — har ish kuni).
-- Supabase → SQL Editor ga to'liq nusxalab, "Run" bosing (loyiha: yurt-school). Avval 64, 69 va 75 ishga tushgan bo'lsin.
-- Qayta ishga tushirish xavfsiz.

-- Ichki: barcha o'qituvchilar bo'yicha bir kun
create or replace function public.yk_gaps_all(p_day date)
returns table (user_id uuid, teacher text, phone text, class_id bigint, class_name text, role text, subject text,
               sched boolean, n int, done int, missing text[], missing_ids text[])
language plpgsql stable security definer set search_path = public as $$
#variable_conflict use_column
declare dw int := extract(isodow from p_day)::int;
begin
  return query
  with tc as (
    select t.user_id, t.class_id::bigint as cid, coalesce(t.role, 'fan')::text as role, t.subject::text as subject, t.days,
           c.name::text as cname, c.kind = 'rep' as rep, (c.kind is distinct from 'rep' and coalesce(c.grp, '') = '') as is_main
      from public.teacher_classes t join public.classes c on c.id = t.class_id),
  st as (select s.id, s.class_id::bigint as class_id, s.full_name::text as full_name, s.slot
           from public.students s where coalesce(btrim(s.full_name), '') <> ''),
  has_rows as (  -- guruhda shu kuni biror baho bormi (jadval kiritilmagan guruhlar uchun)
    select distinct s.class_id::bigint as cid from public.daily_scores d join public.students s on s.id = d.student_id where d.day = p_day
    union
    select distinct s.class_id::bigint from public.rep_daily r join public.students s on s.id = r.student_id where r.day = p_day),
  act as (  -- shu kuni dars/vazifa bo'lgan biriktirishlar
    select tc.* from tc
     where (tc.is_main and tc.role = 'rahbar' and dw <= 5)
        or (tc.is_main and tc.role <> 'rahbar' and tc.days is not null and dw = any(tc.days))
        or (not tc.is_main and tc.days is not null and dw = any(tc.days))
        or (not tc.is_main and tc.days is null and tc.cid in (select cid from has_rows))),
  chk as (
    select a.user_id, a.cid, st.id::text as sid, st.full_name, st.slot,
           case when a.is_main and a.role <> 'rahbar' then
                  exists (select 1 from public.subject_scores ss where ss.student_id = st.id and ss.day = p_day and ss.teacher_id = a.user_id
                                and ss.att is not null and (ss.att = 0 or ss.grade is not null))
                when a.rep then exists (select 1 from public.rep_daily r where r.student_id = st.id and r.day = p_day and r.done_at is not null)
                else exists (select 1 from public.daily_scores d where d.student_id = st.id and d.day = p_day and d.done_at is not null) end as ok
      from act a join st on st.class_id = a.cid)
  select a.user_id, p.full_name::text, p.phone::text, a.cid, a.cname, a.role, a.subject, a.days is not null,
         (select count(*) from chk where chk.user_id = a.user_id and chk.cid = a.cid)::int,
         (select count(*) from chk where chk.user_id = a.user_id and chk.cid = a.cid and chk.ok)::int,
         coalesce((select array_agg(chk.full_name order by chk.slot) from chk where chk.user_id = a.user_id and chk.cid = a.cid and not chk.ok), '{}'::text[]),
         coalesce((select array_agg(chk.sid order by chk.slot) from chk where chk.user_id = a.user_id and chk.cid = a.cid and not chk.ok), '{}'::text[])
    from act a join public.profiles p on p.id = a.user_id
   order by p.full_name, a.cname;
end $$;
revoke all on function public.yk_gaps_all(date) from public, anon, authenticated;

-- O'qituvchi: o'zi bugun baholamaganlar
create or replace function public.my_gaps(p_day date)
returns table (class_id bigint, class_name text, role text, subject text, n int, done int, missing text[])
language sql stable security definer set search_path = public as $$
  select g.class_id, g.class_name, g.role, g.subject, g.n, g.done, g.missing
    from public.yk_gaps_all(p_day) g
   where g.user_id = auth.uid() and g.n > g.done and p_day <= (now() at time zone 'Asia/Tashkent')::date
$$;
revoke all on function public.my_gaps(date) from public, anon;
grant execute on function public.my_gaps(date) to authenticated;

-- Sinf rahbari / admin: sinfdagi o'quvchilar — qaysi ustoz baholamagan
create or replace function public.class_gaps(p_class bigint, p_day date)
returns table (teacher text, subject text, kind text, group_name text, student text, slot int)
language plpgsql stable security definer set search_path = public as $$
#variable_conflict use_column
begin
  if not (public.yk_role() = 'admin' or coalesce(public.yk_admin2(), false)
          or exists (select 1 from public.teacher_classes t where t.user_id = auth.uid() and t.class_id = p_class)) then
    raise exception 'Bu sinfga ruxsatingiz yo''q' using errcode = '42501';
  end if;
  return query
  with g as (select * from public.yk_gaps_all(p_day)),
  ms as (
    select s.id::text as id, s.full_name::text as nm, s.slot, public.yk_norm3(s.full_name) as nk,
           public.yk_norm3(public.yk_first2(s.full_name)) as nk2,
           coalesce(c.grade, nullif(substring(c.name from '^\s*(\d+)'), '')::int) as cg
      from public.students s join public.classes c on c.id = s.class_id
     where s.class_id = p_class and coalesce(btrim(s.full_name), '') <> ''),
  lk as (  -- asosiy sinf o'quvchisi ↔ guruhdagi yozuvi
    select ms.id as kid, gs.id::text as gid
      from ms join public.students gs on (public.yk_norm3(gs.full_name) = ms.nk or public.yk_norm3(public.yk_first2(gs.full_name)) = ms.nk2)
      join public.classes gc on gc.id = gs.class_id
     where gs.id::text <> ms.id and (gc.kind = 'rep' or coalesce(gc.grp, '') <> '' or coalesce(gc.subject, '') ~* '^(arab|koreys)')
       and (gc.grade is null or ms.cg is null or gc.grade = ms.cg or gc.name ~ ('(^|[^0-9])' || ms.cg || '([^0-9]|$)'))
    union
    select sl.kid, sl.gid from public.student_links sl join ms on ms.id = sl.kid)
  -- 1. shu sinfning o'zi (sinf rahbari — kunlik vazifalar, fan o'qituvchilari — fan baholari)
  select g.teacher, case when g.role = 'rahbar' then 'Kunlik vazifalar' else coalesce(nullif(g.subject, ''), 'Fan') end,
         case when g.role = 'rahbar' then 'rahbar' else 'fan' end, null::text, x.nm, x.slot
    from g cross join lateral unnest(g.missing_ids) as m(id) join ms x on x.id = m.id
   where g.class_id = p_class
  union all
  -- 2. guruh va repetitor darslari (o'quvchi shu sinfdan)
  select g.teacher, coalesce(nullif(g.subject, ''), g.class_name), 'guruh', g.class_name, x.nm, x.slot
    from g cross join lateral unnest(g.missing_ids) as m(id) join lk on lk.gid = m.id join ms x on x.id = lk.kid
   where g.class_id <> p_class
  order by 3, 2, 1, 6;
end $$;
revoke all on function public.class_gaps(bigint, date) from public, anon;
grant execute on function public.class_gaps(bigint, date) to authenticated;

-- Eslatma (bildirishnoma) turi
alter table public.push_queue drop constraint if exists push_queue_kind_check;
alter table public.push_queue add constraint push_queue_kind_check
  check (kind in ('keldi', 'ketdi', 'kelmadi', 'test', 'yomon', 'yaxshi', 'savol', 'javob', 'eslatma'));

-- Har kuni 15:00: baholamagan o'qituvchilarga eslatma
create or replace function public.yk_teacher_reminders() returns int
language plpgsql security definer set search_path = public as $$
declare t date := (now() at time zone 'Asia/Tashkent')::date; n int;
begin
  if extract(isodow from t) = 7 then return 0; end if;
  insert into public.push_queue (user_id, kind, student_id, title, body, day)
  select x.user_id, 'eslatma', x.user_id::text, '📝 Baho qo''yilmagan o''quvchilar',
         'Bugun baholanmagan: ' || string_agg(x.class_name || ' — ' || (x.n - x.done) || ' ta', ', ' order by x.class_name)
           || '. Iltimos, bugunoq baholang.', t
    from public.yk_gaps_all(t) x
   where x.n > x.done and exists (select 1 from public.push_subs s where s.user_id = x.user_id)
   group by x.user_id
  on conflict do nothing;
  get diagnostics n = row_count;
  return n;
end $$;
revoke all on function public.yk_teacher_reminders() from public, anon, authenticated;

-- Jadval: har kuni 15:00 (Toshkent) = 10:00 UTC, dushanba–shanba
do $$ begin
  perform cron.unschedule('yk-baho-eslatma');
exception when others then null;
end $$;
do $$ begin
  perform cron.schedule('yk-baho-eslatma', '0 10 * * 1-6', 'select public.yk_teacher_reminders()');
exception when others then raise notice 'pg_cron topilmadi — eslatma jadvali qo''yilmadi: %', sqlerrm;
end $$;

notify pgrst, 'reload schema';

select jobname as "Jadval", schedule as "vaqt (UTC)" from cron.job where jobname = 'yk-baho-eslatma';

-- ################################ 69 ################################
-- Yangilanish 69: Ota-ona va sinf rahbariga BARCHA baholar — qaysi fandan, kim, qachon qo'ygan:
--   1) fan o'qituvchilari (asosiy sinfdagi fan baholari);
--   2) guruhlar — 3-guruh (Matematika), 4-guruh (Ingliz tili), 6-guruh (Arab/Koreys tili): davomat, uyga vazifa, faollik, tartib;
--   3) repetitor guruhlari: davomat va topshiriq bahosi.
--   Guruhlarda o'quvchi alohida yozilgan — u asosiy sinfdagi farzand bilan ISM-FAMILIYASI bo'yicha (va sinf darajasi mos kelsa) bog'lanadi.
-- Supabase → SQL Editor ga to'liq nusxalab, "Run" bosing (loyiha: yurt-school). Qayta ishga tushirish xavfsiz.

create index if not exists students_norm_idx on public.students (public.yk_norm3(full_name));

-- Asosiy sinfdagi o'quvchilar (kids) uchun barcha baholar — ichki yordamchi
create or replace function public.yk_grades_of(p_kids text[], p_from date, p_to date)
returns table (student_id text, day date, subject text, teacher text, src text, class_name text,
               att int, excused boolean, hw int, activity int, grade int, behavior int, beh_band int, ss_id bigint, at timestamptz)
language sql stable security definer set search_path = public as $$
  with k as (
    select s.id, s.full_name, public.yk_norm3(s.full_name) as nk, c.grade as cg, c.name as cn
      from public.students s join public.classes c on c.id = s.class_id
     where s.id::text = any(p_kids)),
  links as (  -- guruh va repetitor yozuvlari: ism-familiya bir xil, sinf darajasi mos (yoki ko'rsatilmagan)
    select k.id as kid, g.id as gid, gc.id as gcid, gc.name::text as gname, gc.kind is not distinct from 'rep' as rep,
           coalesce(nullif(gc.subject, ''), gc.name)::text as subj
      from k join public.students g on public.yk_norm3(g.full_name) = k.nk and g.id <> k.id
      join public.classes gc on gc.id = g.class_id
     where (gc.kind = 'rep' or coalesce(gc.grp, '') <> '' or coalesce(gc.subject, '') ~* '^(arab|koreys)')
       and (gc.grade is null or k.cg is null or gc.grade = k.cg)),
  tch as (
    select t.class_id, string_agg(p.full_name::text, ', ' order by p.full_name) as names
      from public.teacher_classes t join public.profiles p on p.id = t.user_id group by t.class_id)
  -- 1. fan baholari
  select ss.student_id::text, ss.day, coalesce(nullif(ss.subject, ''), p.full_name, 'Fan')::text, p.full_name::text, 'fan', null::text,
         ss.att, ss.excused, ss.hw, ss.activity, ss.grade, null::int, null::int, ss.id, ss.updated_at
    from public.subject_scores ss join k on k.id = ss.student_id
    left join public.profiles p on p.id = ss.teacher_id
   where ss.day between p_from and p_to
  union all
  -- 2. guruh baholari (3-, 4-, 6-guruh)
  select l.kid::text, d.day, l.subj, tch.names, 'guruh', l.gname,
         d.att, d.excused, d.hw, d.activity, null::int, d.behavior, d.beh_band::int, null::bigint, d.updated_at
    from links l join public.daily_scores d on d.student_id = l.gid
    left join tch on tch.class_id = l.gcid
   where not l.rep and d.day between p_from and p_to
  union all
  -- 3. repetitor
  select l.kid::text, r.day, l.subj, tch.names, 'rep', l.gname,
         r.att::int, null::boolean, null::int, null::int, (to_jsonb(r) ->> 'task')::int, null::int, null::int, null::bigint, (to_jsonb(r) ->> 'updated_at')::timestamptz
    from links l join public.rep_daily r on r.student_id = l.gid
    left join tch on tch.class_id = l.gcid
   where l.rep and r.day between p_from and p_to
$$;
revoke all on function public.yk_grades_of(text[], date, date) from public, anon, authenticated;

-- Ota-ona: o'z farzandlari
create or replace function public.parent_grades(p_from date, p_to date)
returns table (student_id text, day date, subject text, teacher text, src text, class_name text,
               att int, excused boolean, hw int, activity int, grade int, behavior int, beh_band int, ss_id bigint, at timestamptz)
language sql stable security definer set search_path = public as $$
  select * from public.yk_grades_of(array(select k.id::text from public.my_kids() k), p_from, p_to)
   order by 2 desc, 15 desc nulls last
$$;
revoke all on function public.parent_grades(date, date) from public, anon;
grant execute on function public.parent_grades(date, date) to authenticated;

-- Sinf rahbari / admin: sinfdagi barcha o'quvchilar
create or replace function public.class_grades(p_class bigint, p_from date, p_to date)
returns table (student_id text, day date, subject text, teacher text, src text, class_name text,
               att int, excused boolean, hw int, activity int, grade int, behavior int, beh_band int, ss_id bigint, at timestamptz)
language plpgsql stable security definer set search_path = public as $$
begin
  if not (public.yk_role() = 'admin' or coalesce(public.yk_admin2(), false)
          or exists (select 1 from public.teacher_classes t where t.user_id = auth.uid() and t.class_id = p_class)) then
    raise exception 'Bu sinfga ruxsatingiz yo''q' using errcode = '42501';
  end if;
  return query select * from public.yk_grades_of(array(select s.id::text from public.students s where s.class_id = p_class), p_from, p_to);
end $$;
revoke all on function public.class_grades(bigint, date, date) from public, anon;
grant execute on function public.class_grades(bigint, date, date) to authenticated;

notify pgrst, 'reload schema';

-- ################################ 74 ################################
-- Yangilanish 74: Ota-onaga fan/guruh baholari — bog'lash kuchaytirildi.
--   1) Guruh nomidagi sinflar oralig'i hisobga olinadi: «5-6-sinf Arab tili» 6-sinf o'quvchisiga ham, «(8-9-10)» — 9/10-sinfga ham.
--   2) Ism solishtirish: to'liq ism YOKI faqat familiya + ism (otasining ismi yozilgan/yozilmaganidan qat'i nazar).
--   3) Oxirida tekshiruv: guruhlardagi qaysi o'quvchilar asosiy sinf bilan bog'lanmayapti (ota-onasi baholarni ko'rmaydi) —
--      ularning ismini guruhda asosiy sinfdagidek yozing.
-- Supabase → SQL Editor ga to'liq nusxalab, "Run" bosing (loyiha: yurt-school). Avval 69 ishga tushgan bo'lsin.
-- Qayta ishga tushirish xavfsiz.

create or replace function public.yk_grades_of(p_kids text[], p_from date, p_to date)
returns table (student_id text, day date, subject text, teacher text, src text, class_name text,
               att int, excused boolean, hw int, activity int, grade int, behavior int, beh_band int, ss_id bigint, at timestamptz)
language sql stable security definer set search_path = public as $$
  with k as (
    select s.id, s.full_name, public.yk_norm3(s.full_name) as nk, public.yk_norm3(public.yk_first2(s.full_name)) as nk2,
           coalesce(c.grade, nullif(substring(c.name from '^\s*(\d+)'), '')::int) as cg, c.name as cn
      from public.students s join public.classes c on c.id = s.class_id
     where s.id::text = any(p_kids)),
  links as (  -- guruh va repetitor yozuvlari: ism-familiya bir xil, sinf darajasi mos (yoki ko'rsatilmagan)
    select k.id as kid, g.id as gid, gc.id as gcid, gc.name::text as gname, gc.kind is not distinct from 'rep' as rep,
           coalesce(nullif(gc.subject, ''), gc.name)::text as subj
      from k join public.students g
        on g.id <> k.id and coalesce(btrim(g.full_name), '') <> ''
       and (public.yk_norm3(g.full_name) = k.nk or public.yk_norm3(public.yk_first2(g.full_name)) = k.nk2)
      join public.classes gc on gc.id = g.class_id
     where (gc.kind = 'rep' or coalesce(gc.grp, '') <> '' or coalesce(gc.subject, '') ~* '^(arab|koreys)')
       -- sinf darajasi: ko'rsatilmagan, teng yoki guruh nomida bor (masalan «5-6-sinf», «(8-9-10)»)
       and (gc.grade is null or k.cg is null or gc.grade = k.cg or gc.name ~ ('(^|[^0-9])' || k.cg || '([^0-9]|$)'))),
  tch as (
    select t.class_id, string_agg(p.full_name::text, ', ' order by p.full_name) as names
      from public.teacher_classes t join public.profiles p on p.id = t.user_id group by t.class_id)
  -- 1. fan baholari
  select ss.student_id::text, ss.day, coalesce(nullif(ss.subject, ''), p.full_name, 'Fan')::text, p.full_name::text, 'fan', null::text,
         ss.att, ss.excused, ss.hw, ss.activity, ss.grade, null::int, null::int, ss.id, ss.updated_at
    from public.subject_scores ss join k on k.id = ss.student_id
    left join public.profiles p on p.id = ss.teacher_id
   where ss.day between p_from and p_to
  union all
  -- 2. guruh baholari (3-, 4-, 6-guruh)
  select l.kid::text, d.day, l.subj, tch.names, 'guruh', l.gname,
         d.att, d.excused, d.hw, d.activity, null::int, d.behavior, d.beh_band::int, null::bigint, d.updated_at
    from links l join public.daily_scores d on d.student_id = l.gid
    left join tch on tch.class_id = l.gcid
   where not l.rep and d.day between p_from and p_to
  union all
  -- 3. repetitor
  select l.kid::text, r.day, l.subj, tch.names, 'rep', l.gname,
         r.att::int, null::boolean, null::int, null::int, (to_jsonb(r) ->> 'task')::int, null::int, null::int, null::bigint, (to_jsonb(r) ->> 'updated_at')::timestamptz
    from links l join public.rep_daily r on r.student_id = l.gid
    left join tch on tch.class_id = l.gcid
   where l.rep and r.day between p_from and p_to
$$;

notify pgrst, 'reload schema';

-- Tekshiruv: guruh/repetitordagi o'quvchilar — asosiy sinfda mos o'quvchi topilmadi (ota-onasi shu guruh baholarini ko'rmaydi)
select gc.name as "guruh", g.full_name as "guruhdagi ism", 'asosiy sinfda topilmadi — ismni asosiy sinfdagidek yozing' as "holat"
  from public.students g join public.classes gc on gc.id = g.class_id
 where coalesce(btrim(g.full_name), '') <> ''
   and (gc.kind = 'rep' or coalesce(gc.grp, '') <> '' or coalesce(gc.subject, '') ~* '^(arab|koreys)')
   and not exists (
     select 1 from public.students s join public.classes c on c.id = s.class_id
      where c.kind is distinct from 'rep' and coalesce(c.grp, '') = '' and coalesce(c.subject, '') !~* '^(arab|koreys)'
        and (public.yk_norm3(s.full_name) = public.yk_norm3(g.full_name)
             or public.yk_norm3(public.yk_first2(s.full_name)) = public.yk_norm3(public.yk_first2(g.full_name))))
 order by 1, 2;

-- ################################ 75 ################################
-- Yangilanish 75: Guruh/repetitordagi o'quvchilarni asosiy sinfdagi farzand bilan AVTOMATIK bog'lash (ism o'xshashligi bo'yicha).
--   Ism yozilishidagi farqlar (x/h, o'/ö, ʻ/', qisqartma, otasining ismi, «-10 sinf» kabi qo'shimchalar, ism tartibi)
--   hisobga olinadi; guruh nomidagi sinflar (masalan «5-6-sinf», «(8-9-10)», «9-10») bo'yicha nomzodlar tanlanadi.
--   Faqat ISHONCHLI va YAGONA moslik bog'lanadi (ismlar o'zgartirilmaydi — bog'lanish alohida jadvalda).
--   Natija jadvali: «bog'landi» / «shubhali — tekshiring» / «topilmadi».
-- Supabase → SQL Editor ga to'liq nusxalab, "Run" bosing (loyiha: yurt-school). Avval 69 va 74 ishga tushgan bo'lsin.
-- Qayta ishga tushirish xavfsiz (yangi qo'shilgan o'quvchilar uchun ham ishlatsa bo'ladi).

create extension if not exists pg_trgm with schema extensions;

create table if not exists public.student_links (
  gid text primary key,            -- guruh/repetitordagi o'quvchi
  kid text not null,               -- asosiy sinfdagi o'quvchi
  score numeric,
  auto boolean not null default true,
  created_at timestamptz not null default now()
);
alter table public.student_links enable row level security;
revoke all on public.student_links from anon, authenticated;

create or replace function public.yk_grades_of(p_kids text[], p_from date, p_to date)
returns table (student_id text, day date, subject text, teacher text, src text, class_name text,
               att int, excused boolean, hw int, activity int, grade int, behavior int, beh_band int, ss_id bigint, at timestamptz)
language sql stable security definer set search_path = public as $$
  with k as (
    select s.id, s.full_name, public.yk_norm3(s.full_name) as nk, public.yk_norm3(public.yk_first2(s.full_name)) as nk2,
           coalesce(c.grade, nullif(substring(c.name from '^\s*(\d+)'), '')::int) as cg, c.name as cn
      from public.students s join public.classes c on c.id = s.class_id
     where s.id::text = any(p_kids)),
  links as (  -- guruh va repetitor yozuvlari: ism-familiya bir xil, sinf darajasi mos (yoki ko'rsatilmagan)
    select k.id as kid, g.id as gid, gc.id as gcid, gc.name::text as gname, gc.kind is not distinct from 'rep' as rep,
           coalesce(nullif(gc.subject, ''), gc.name)::text as subj
      from k join public.students g
        on g.id <> k.id and coalesce(btrim(g.full_name), '') <> ''
       and (public.yk_norm3(g.full_name) = k.nk or public.yk_norm3(public.yk_first2(g.full_name)) = k.nk2)
      join public.classes gc on gc.id = g.class_id
     where (gc.kind = 'rep' or coalesce(gc.grp, '') <> '' or coalesce(gc.subject, '') ~* '^(arab|koreys)')
       -- sinf darajasi: ko'rsatilmagan, teng yoki guruh nomida bor (masalan «5-6-sinf», «(8-9-10)»)
       and (gc.grade is null or k.cg is null or gc.grade = k.cg or gc.name ~ ('(^|[^0-9])' || k.cg || '([^0-9]|$)'))
    union  -- avtomatik / qo'lda bog'langanlar (student_links)
    select k.id, g.id, gc.id, gc.name::text, gc.kind is not distinct from 'rep', coalesce(nullif(gc.subject, ''), gc.name)::text
      from k join public.student_links sl on sl.kid = k.id::text
      join public.students g on g.id::text = sl.gid join public.classes gc on gc.id = g.class_id),
  tch as (
    select t.class_id, string_agg(p.full_name::text, ', ' order by p.full_name) as names
      from public.teacher_classes t join public.profiles p on p.id = t.user_id group by t.class_id)
  -- 1. fan baholari
  select ss.student_id::text, ss.day, coalesce(nullif(ss.subject, ''), p.full_name, 'Fan')::text, p.full_name::text, 'fan', null::text,
         ss.att, ss.excused, ss.hw, ss.activity, ss.grade, null::int, null::int, ss.id, ss.updated_at
    from public.subject_scores ss join k on k.id = ss.student_id
    left join public.profiles p on p.id = ss.teacher_id
   where ss.day between p_from and p_to
  union all
  -- 2. guruh baholari (3-, 4-, 6-guruh)
  select l.kid::text, d.day, l.subj, tch.names, 'guruh', l.gname,
         d.att, d.excused, d.hw, d.activity, null::int, d.behavior, d.beh_band::int, null::bigint, d.updated_at
    from links l join public.daily_scores d on d.student_id = l.gid
    left join tch on tch.class_id = l.gcid
   where not l.rep and d.day between p_from and p_to
  union all
  -- 3. repetitor
  select l.kid::text, r.day, l.subj, tch.names, 'rep', l.gname,
         r.att::int, null::boolean, null::int, null::int, (to_jsonb(r) ->> 'task')::int, null::int, null::int, null::bigint, (to_jsonb(r) ->> 'updated_at')::timestamptz
    from links l join public.rep_daily r on r.student_id = l.gid
    left join tch on tch.class_id = l.gcid
   where l.rep and r.day between p_from and p_to
$$;

-- Avtomatik bog'lash: p_min — eng kam o'xshashlik (0..1), p_gap — ikkinchi nomzoddan farq
create or replace function public.yk_link_groups(p_min numeric default 0.6, p_gap numeric default 0.1)
returns table (guruh text, guruhdagi_ism text, mos_oquvchi text, sinf text, oxshashlik numeric, holat text)
language plpgsql security definer set search_path = public, extensions as $$
#variable_conflict use_column
begin
  if coalesce(public.yk_role(), '') <> 'admin' and current_user not in ('postgres', 'supabase_admin') then
    raise exception 'Faqat admin' using errcode = '42501';
  end if;
  return query
  with mainst as (
    select s.id::text as sid, s.full_name::text as nm, c.name::text as cn,
           coalesce(c.grade, nullif(substring(c.name from '^\s*(\d+)'), '')::int) as cg,
           translate(public.yk_norm3(s.full_name), 'q', 'k') as n1, translate(public.yk_norm3(public.yk_first2(s.full_name)), 'q', 'k') as n2
      from public.students s join public.classes c on c.id = s.class_id
     where c.kind is distinct from 'rep' and coalesce(c.grp, '') = '' and coalesce(c.subject, '') !~* '^(arab|koreys)'
       and coalesce(btrim(s.full_name), '') <> ''),
  grp as (
    select g.id::text as gid, g.full_name::text as nm, gc.name::text as gn,
           -- guruh nomidagi sinf raqamlari (IELTS 7.0, A1/B1 kabilar hisobga olinmaydi)
           (select array_agg(distinct m[1]::int) from regexp_matches(
              regexp_replace(regexp_replace(gc.name, '\d+\.\d+', '', 'g'), '[A-Za-z]\d+', '', 'g'), '(\d{1,2})', 'g') m
             where m[1]::int between 1 and 11) || case when gc.grade is not null then array[gc.grade] else '{}'::int[] end as gs,
           translate(public.yk_norm3(regexp_replace(g.full_name, '[-\s]*\d+\s*-?\s*sinf\w*', '', 'gi')), 'q', 'k') as n1,
           translate(public.yk_norm3(public.yk_first2(regexp_replace(g.full_name, '[-\s]*\d+\s*-?\s*sinf\w*', '', 'gi'))), 'q', 'k') as n2
      from public.students g join public.classes gc on gc.id = g.class_id
     where coalesce(btrim(g.full_name), '') <> ''
       and (gc.kind = 'rep' or coalesce(gc.grp, '') <> '' or coalesce(gc.subject, '') ~* '^(arab|koreys)')
       and not exists (select 1 from public.student_links sl where sl.gid = g.id::text)
       and not exists (select 1 from public.students s join public.classes c on c.id = s.class_id
                        where c.kind is distinct from 'rep' and coalesce(c.grp, '') = '' and coalesce(c.subject, '') !~* '^(arab|koreys)'
                          and (public.yk_norm3(s.full_name) = public.yk_norm3(g.full_name)
                               or public.yk_norm3(public.yk_first2(s.full_name)) = public.yk_norm3(public.yk_first2(g.full_name))))),
  cand as (
    select g.gid, g.nm as gnm, g.gn, m.sid, m.nm as mnm, m.cn,
           greatest(similarity(g.n1, m.n1), similarity(g.n2, m.n2),
                    case when position(' ' in g.n1) = 0 then word_similarity(g.n1, m.n1) * 0.9 else 0 end)::numeric as sc
      from grp g join mainst m
        on (g.gs is null or cardinality(g.gs) = 0 or m.cg is null or m.cg = any(g.gs))
       and (g.n1 % m.n1 or g.n2 % m.n2 or (position(' ' in g.n1) = 0 and g.n1 <% m.n1))),
  rk as (
    select c.*, row_number() over (partition by c.gid order by c.sc desc) as r,
           lead(c.sc) over (partition by c.gid order by c.sc desc) as sc2
      from cand c),
  best as (select * from rk where r = 1),
  dcs as (
    select b.*, (b.sc >= p_min and (b.sc2 is null or b.sc2 <= b.sc - p_gap)) as ok from best b),
  ins as (
    insert into public.student_links (gid, kid, score)
    select d.gid, d.sid, round(d.sc, 2) from dcs d where d.ok
    on conflict (gid) do nothing
    returning gid)
  select d.gn, d.gnm, d.mnm, d.cn, round(d.sc, 2),
         case when d.ok then '✅ bog''landi' else '⚠️ shubhali — tekshiring' end
    from dcs d
  union all
  select g.gn, g.nm, null, null, null, '❌ topilmadi — ismni asosiy sinfdagidek yozing'
    from grp g where not exists (select 1 from best b where b.gid = g.gid)
  order by 6, 1, 2;
end $$;
revoke all on function public.yk_link_groups(numeric, numeric) from public, anon;
grant execute on function public.yk_link_groups(numeric, numeric) to authenticated;

-- Qo'lda tasdiqlash («shubhali» yoki «topilmadi» holatlar uchun):
--   select public.yk_link_one('10-sinf Matematika Alfa', 'Ahmadjon', 'Ahmadov Ahmadjon');
--   (guruh nomi, guruhdagi ism, asosiy sinfdagi to'liq ism — natija jadvalidagidek)
create or replace function public.yk_link_one(p_group text, p_gname text, p_main text) returns text
language plpgsql security definer set search_path = public as $$
declare g text; m text; n int;
begin
  if coalesce(public.yk_role(), '') <> 'admin' and current_user not in ('postgres', 'supabase_admin') then
    raise exception 'Faqat admin' using errcode = '42501';
  end if;
  select s.id::text into g from public.students s join public.classes c on c.id = s.class_id
   where btrim(c.name) = btrim(p_group) and btrim(s.full_name) = btrim(p_gname) limit 1;
  if g is null then return '❌ guruhda bunday o''quvchi topilmadi'; end if;
  select count(*), min(s.id::text) into n, m from public.students s join public.classes c on c.id = s.class_id
   where c.kind is distinct from 'rep' and coalesce(c.grp, '') = '' and coalesce(c.subject, '') !~* '^(arab|koreys)'
     and btrim(s.full_name) = btrim(p_main);
  if n = 0 then return '❌ asosiy sinfda bunday o''quvchi topilmadi'; end if;
  if n > 1 then return '⚠️ asosiy sinflarda bu ism ' || n || ' ta — aniqlab bo''lmaydi'; end if;
  insert into public.student_links (gid, kid, score, auto) values (g, m, null, false)
  on conflict (gid) do update set kid = excluded.kid, auto = false, created_at = now();
  return '✅ bog''landi: ' || p_gname || ' → ' || p_main;
end $$;
revoke all on function public.yk_link_one(text, text, text) from public, anon;
grant execute on function public.yk_link_one(text, text, text) to authenticated;

notify pgrst, 'reload schema';

-- Bog'lash va natija: ✅ — bog'landi, ⚠️ — o'xshash, lekin ishonchsiz (bog'lanmadi), ❌ — nomzod topilmadi
select * from public.yk_link_groups(0.6, 0.1);

-- ################################ 82 ################################
-- Yangilanish 82: Guruh/repetitor baholari ota-onaga yetib bormayotgan o'quvchilarni topish va tuzatish.
--   Guruhlarda (Matematika, Ingliz tili, Arab/Koreys tili, repetitor) o'quvchi alohida yozilgan; baho ota-onaga
--   faqat u asosiy sinfdagi farzand bilan bog'langanda boradi.
--   1) Avtomatik tuzatish:
--      * ism aynan bir xil, lekin guruhning sinf raqami mos kelmagani uchun bog'lanmay qolganlar —
--        maktabda shu ismli o'quvchi YAGONA bo'lsa, bog'lanadi;
--      * ism biroz boshqacha yozilganlar — o'xshashlik bo'yicha (yangilanish-75 dagi kabi).
--   2) Har kuni 06:30 da shu tuzatish o'zi ishlaydi (yangi qo'shilgan o'quvchilar ham bog'lanadi).
--   3) Oxirida — hali ham muammoli o'quvchilar ro'yxati (oxirgi 30 kunda baho olganlar).
-- Supabase → SQL Editor ga to'liq nusxalab, "Run" bosing (loyiha: yurt-school). Avval 75 ishga tushgan bo'lsin.
-- Qayta ishga tushirish xavfsiz.

-- Guruhdagi har bir o'quvchi qaysi asosiy sinf farzandlariga bog'langan (ota-ona sahifasidagi qoida bilan aynan bir xil)
create or replace function public.yk_link_map()
returns table (gid text, kid text)
language sql stable security definer set search_path = public as $$
  with k as (
    select s.id, public.yk_norm3(s.full_name) as nk, public.yk_norm3(public.yk_first2(s.full_name)) as nk2,
           coalesce(c.grade, nullif(substring(c.name from '^\s*(\d+)'), '')::int) as cg
      from public.students s join public.classes c on c.id = s.class_id
     where c.kind is distinct from 'rep' and coalesce(c.grp, '') = '' and coalesce(c.subject, '') !~* '^(arab|koreys)'
       and coalesce(btrim(s.full_name), '') <> ''),
  g as (
    select g.id, gc.name as gn, gc.grade as gg, public.yk_norm3(g.full_name) as ng, public.yk_norm3(public.yk_first2(g.full_name)) as ng2
      from public.students g join public.classes gc on gc.id = g.class_id
     where coalesce(btrim(g.full_name), '') <> ''
       and (gc.kind = 'rep' or coalesce(gc.grp, '') <> '' or coalesce(gc.subject, '') ~* '^(arab|koreys)'))
  select g.id::text, k.id::text
    from g join k on (g.ng = k.nk or g.ng2 = k.nk2)
     and (g.gg is null or k.cg is null or g.gg = k.cg or g.gn ~ ('(^|[^0-9])' || k.cg || '([^0-9]|$)'))
  union
  select sl.gid, sl.kid from public.student_links sl
$$;
revoke all on function public.yk_link_map() from public, anon, authenticated;

-- Avtomatik tuzatish
create or replace function public.yk_link_fix() returns int
language plpgsql security definer set search_path = public, extensions as $$
declare n int := 0; m int := 0;
begin
  -- 1) ism aynan bir xil, maktabda yagona — sinf raqamidan qat'i nazar bog'lanadi
  with lm as (select distinct gid from public.yk_link_map()),
  mainst as (
    select s.id::text as sid, public.yk_norm3(s.full_name) as nk, public.yk_norm3(public.yk_first2(s.full_name)) as nk2
      from public.students s join public.classes c on c.id = s.class_id
     where c.kind is distinct from 'rep' and coalesce(c.grp, '') = '' and coalesce(c.subject, '') !~* '^(arab|koreys)'
       and coalesce(btrim(s.full_name), '') <> ''),
  un as (
    select g.id::text as gid, public.yk_norm3(g.full_name) as ng, public.yk_norm3(public.yk_first2(g.full_name)) as ng2
      from public.students g join public.classes gc on gc.id = g.class_id
     where coalesce(btrim(g.full_name), '') <> ''
       and (gc.kind = 'rep' or coalesce(gc.grp, '') <> '' or coalesce(gc.subject, '') ~* '^(arab|koreys)')
       and g.id::text not in (select gid from lm)),
  c as (
    select u.gid, min(m.sid) as sid, count(distinct m.sid) as cnt
      from un u join mainst m on (u.ng = m.nk or u.ng2 = m.nk2) group by u.gid)
  insert into public.student_links (gid, kid, score)
  select c.gid, c.sid, 1 from c where c.cnt = 1
  on conflict (gid) do nothing;
  get diagnostics n = row_count;
  -- 2) ism biroz boshqacha yozilganlar — o'xshashlik bo'yicha (faqat ishonchli va yagona moslik)
  select count(*) into m from public.yk_link_groups(0.6, 0.1) r where r.holat like '✅%';
  return n + m;
end $$;
revoke all on function public.yk_link_fix() from public, anon, authenticated;

-- Hali ham muammoli o'quvchilar (oxirgi 30 kunda guruhda baho olgan)
create or replace function public.yk_link_diag(p_days int default 30)
returns table (guruh text, guruhdagi_ism text, baho_kunlari int, boglangan text, holat text)
language sql stable security definer set search_path = public as $$
  with gr as (
    select g.id, g.full_name::text as nm, gc.name::text as gn,
           (select count(distinct d.day) from public.daily_scores d
             where d.student_id = g.id and d.day > (now() at time zone 'Asia/Tashkent')::date - p_days)
         + (select count(distinct r.day) from public.rep_daily r
             where r.student_id = g.id and r.day > (now() at time zone 'Asia/Tashkent')::date - p_days) as nd
      from public.students g join public.classes gc on gc.id = g.class_id
     where coalesce(btrim(g.full_name), '') <> ''
       and (gc.kind = 'rep' or coalesce(gc.grp, '') <> '' or coalesce(gc.subject, '') ~* '^(arab|koreys)')),
  lm as (
    select l.gid, string_agg(s.full_name || ' (' || c.name || ')', '; ' order by s.full_name) as kids, count(*) as cnt
      from public.yk_link_map() l join public.students s on s.id::text = l.kid join public.classes c on c.id = s.class_id
     group by l.gid)
  select gr.gn, gr.nm, gr.nd::int, lm.kids,
         case when lm.cnt is null then '❌ bog''lanmagan — baholari ota-onaga BORMAYDI'
              else '⚠️ ' || lm.cnt || ' ta farzandga ketyapti — bittasi noto''g''ri' end
    from gr left join lm on lm.gid = gr.id::text
   where gr.nd > 0 and (lm.cnt is null or lm.cnt > 1)
   order by 5, 1, 2
$$;
revoke all on function public.yk_link_diag(int) from public, anon, authenticated;

-- Har kuni 06:30 (Toshkent) = 01:30 UTC, dushanba–shanba
do $$ begin perform cron.unschedule('yk-baho-boglash'); exception when others then null; end $$;
do $$ begin
  perform cron.schedule('yk-baho-boglash', '30 1 * * 1-6', 'select public.yk_link_fix()');
exception when others then raise notice 'pg_cron topilmadi — jadval qo''yilmadi: %', sqlerrm;
end $$;

-- Hozir bir marta tuzatish
select public.yk_link_fix() as "hozir bog'landi";

notify pgrst, 'reload schema';

-- Qolgan muammolar (bo'sh chiqsa — hammasi joyida)
select * from public.yk_link_diag(30);

-- ################################ 79 ################################
-- Yangilanish 79: «Kuzatuvchi admin» — butun platformani KO'RADI, hech narsani O'ZGARTIRA OLMAYDI.
--   * Bosh admin «O'qituvchilar» bo'limida yangi akkaunt ochadi (ism, telefon, parol) va unga
--     «👁 Kuzatuvchi» belgisini qo'yadi. Akkauntga sinf biriktirish shart emas.
--   * Kuzatuvchi ko'radi: bosh sahifa va statistika, barcha sinflar (baholar, reytinglar, infografika),
--     davomat (kelmaganlar, kech kelganlar, ketish), turniket holati, baho qo'yilmaganlar,
--     o'qituvchilar va ularning reytingi, ota-onalar ulanishi, fikr-mulohazalar, to'lovlar va hisobotlar,
--     xarajatlar, taomnoma.
--   * Ko'rmaydi: parollar va kirish kodlari, turniket/SMS/bildirishnoma kalitlari, zaxira nusxa.
--   * O'zgartira olmaydi: baza darajasida yozish taqiqlangan (har bir jadvalga cheklovchi qoida).
--     Belgi qo'yilganda akkaunt sinflardan ajratiladi — u baho qo'ya olmaydi.
-- Supabase → SQL Editor ga to'liq nusxalab, "Run" bosing (loyiha: yurt-school). Qayta ishga tushirish xavfsiz.

alter table public.profiles add column if not exists obs boolean not null default false;

create or replace function public.yk_obs() returns boolean
language sql stable security definer set search_path = public as $$
  select coalesce((select p.obs from public.profiles p where p.id = auth.uid() and p.role = 'teacher'), false)
$$;
grant execute on function public.yk_obs() to authenticated;

-- Kuzatuvchi ham 2-darajali admin kabi barcha O'QISH huquqlarini oladi (yozish huquqi — yo'q).
create or replace function public.yk_admin2() returns boolean
language sql stable security definer set search_path = public as $$
  select coalesce((select p.admin2 or p.obs from public.profiles p where p.id = auth.uid() and p.role = 'teacher'), false)
$$;
grant execute on function public.yk_admin2() to authenticated;

-- Bosh admin belgilaydi
create or replace function public.set_obs(p_id uuid, p_on boolean) returns void
language plpgsql security definer set search_path = public as $$
begin
  if public.yk_role() is distinct from 'admin' then raise exception 'Faqat bosh admin' using errcode = '42501'; end if;
  update public.profiles set obs = coalesce(p_on, false) where id = p_id and role = 'teacher';
  if not found then raise exception 'Akkaunt topilmadi'; end if;
  -- Kuzatuvchi faqat ko'radi: sinf biriktirishlari (va ular bilan birga baho qo'yish huquqi) olib tashlanadi
  if coalesce(p_on, false) then delete from public.teacher_classes where user_id = p_id; end if;
end $$;
revoke all on function public.set_obs(uuid, boolean) from public, anon;
grant execute on function public.set_obs(uuid, boolean) to authenticated;

-- Hech kim o'z profilidagi «kuzatuvchi» belgisini o'zi o'zgartira olmasin
create or replace function public.yk_obs_guard() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if new.obs is distinct from old.obs and public.yk_role() is distinct from 'admin'
     and current_user not in ('postgres', 'supabase_admin', 'service_role') then
    new.obs := old.obs;
  end if;
  return new;
end $$;
drop trigger if exists yk_obs_guard on public.profiles;
create trigger yk_obs_guard before update on public.profiles for each row execute function public.yk_obs_guard();

-- Faqat O'QISH: keyin qo'shilgan jadvallarga ham (maxfiylari bundan mustasno) «select» qoidasi
do $$
declare t text;
begin
  for t in select c.relname from pg_class c join pg_namespace n on n.oid = c.relnamespace
            where n.nspname = 'public' and c.relkind = 'r' and c.relrowsecurity
              and c.relname not in ('student_private', 'class_codes', 'tk_config', 'push_secret', 'push_subs', 'push_queue',
                                    'staff_devices', 'parent_code_fail', 'parent_pw_set', 'sms_config', 'sms_settings',
                                    'sms_secret', 'sms_queue', 'parent_checkin', 'tk_alert')
              and c.relname !~ '(secret|token|config)' loop
    execute format('drop policy if exists admin2_read on public.%I', t);
    execute format('create policy admin2_read on public.%I for select to authenticated using (public.yk_admin2())', t);
  end loop;
end $$;

-- Kafolat: kuzatuvchining HAR QANDAY yozish urinishini baza rad etadi (cheklovchi qoidalar)
do $$
declare t text;
begin
  for t in select c.relname from pg_class c join pg_namespace n on n.oid = c.relnamespace
            where n.nspname = 'public' and c.relkind = 'r' and c.relrowsecurity
              and c.relname <> 'push_subs' loop  -- o'z telefoniga bildirishnoma yoqishi mumkin
    execute format('drop policy if exists obs_no_ins on public.%I', t);
    execute format('drop policy if exists obs_no_upd on public.%I', t);
    execute format('drop policy if exists obs_no_del on public.%I', t);
    execute format('create policy obs_no_ins on public.%I as restrictive for insert to authenticated with check (not public.yk_obs())', t);
    execute format('create policy obs_no_upd on public.%I as restrictive for update to authenticated using (not public.yk_obs())', t);
    execute format('create policy obs_no_del on public.%I as restrictive for delete to authenticated using (not public.yk_obs())', t);
  end loop;
end $$;

notify pgrst, 'reload schema';

-- Tekshiruv: kuzatuvchi va 2-darajali adminlar
select full_name as "Ism", phone as "Telefon",
       case when obs then '👁 Kuzatuvchi' when admin2 then '2-darajali admin' end as "Huquq"
  from public.profiles where role = 'teacher' and (obs or admin2) order by 1;

-- ################################ 80 ################################
-- Yangilanish 80: Kuzatuvchi o'z telefoniga bildirishnoma yoqa oladi va turniket ogohlantirishlarini oladi.
-- Supabase → SQL Editor ga to'liq nusxalab, "Run" bosing (loyiha: yurt-school). Avval 79 ishga tushgan bo'lsin.

drop policy if exists obs_no_ins on public.push_subs;
drop policy if exists obs_no_upd on public.push_subs;
drop policy if exists obs_no_del on public.push_subs;

create or replace function public.yk_admin_push(p_key text, p_title text, p_body text) returns int
language plpgsql security definer set search_path = public as $$
declare n int;
begin
  insert into public.push_queue (user_id, kind, student_id, title, body)
  select p.id, 'tk', p_key, p_title, p_body
    from public.profiles p
   where (p.role = 'admin' or coalesce(p.admin2, false) or coalesce(p.obs, false))
     and exists (select 1 from public.push_subs s where s.user_id = p.id)
  on conflict do nothing;
  get diagnostics n = row_count;
  return n;
end $$;
revoke all on function public.yk_admin_push(text, text, text) from public, anon, authenticated;

notify pgrst, 'reload schema';
select 'Tayyor' as natija;

-- ################################ 81y ################################
-- «Ota-onaga yaxshilik» haftalik so'rovnomasi — ota-onalarga avtomatik eslatma (Yurt: weekly_kindness jadvali)
--   Juma 18:00 — so'rovnoma ochildi; yakshanba 18:00 — «bugun yopiladi» (hali javob bermaganlarga).
alter table public.push_queue drop constraint if exists push_queue_kind_check;
alter table public.push_queue add constraint push_queue_kind_check
  check (kind in ('keldi', 'ketdi', 'kelmadi', 'test', 'yomon', 'yaxshi', 'savol', 'javob', 'eslatma', 'tk', 'sorov'));

create or replace function public.yk_week_remind(p_last boolean) returns int
language plpgsql security definer set search_path = public as $$
declare d date := (now() at time zone 'Asia/Tashkent')::date; w date := date_trunc('week', d)::date; n int;
begin
  if extract(isodow from d) < 5 then return 0; end if;
  insert into public.push_queue (user_id, kind, student_id, title, body)
  select p.id, 'sorov', s.id::text,
         case when p_last then '⏰ So''rovnoma bugun yopiladi' else '📝 Haftalik so''rovnoma ochildi' end,
         case when p_last
              then s.full_name || ': «Ota-onaga yaxshilik» so''rovnomasiga hali javob bermadingiz. Bugun javob bering.'
              else s.full_name || ': shu hafta farzandingiz sizga qanday yaxshilik qildi? Ilovani ochib, 1 daqiqada javob bering (yakshanbagacha ochiq).' end
    from public.profiles p
    join public.students s on s.id = p.student_id
   where p.role = 'parent'
     and public.yurt_ctype(s.id) is not null
     and exists (select 1 from public.push_subs ps where ps.user_id = p.id)
     and not exists (select 1 from public.weekly_kindness wk where wk.student_id = s.id and wk.week_start = w)
  on conflict do nothing;
  get diagnostics n = row_count;
  return n;
end $$;
revoke all on function public.yk_week_remind(boolean) from public, anon, authenticated;

do $$ begin perform cron.unschedule('yk-sorov-juma'); exception when others then null; end $$;
do $$ begin perform cron.unschedule('yk-sorov-yakshanba'); exception when others then null; end $$;
do $$ begin
  perform cron.schedule('yk-sorov-juma', '0 13 * * 5', 'select public.yk_week_remind(false)');
  perform cron.schedule('yk-sorov-yakshanba', '0 13 * * 0', 'select public.yk_week_remind(true)');
exception when others then raise notice 'pg_cron topilmadi — jadval qo''yilmadi: %', sqlerrm;
end $$;

-- ################################ 83 ################################
-- Yangilanish 83: Ota-ona profili — «Reyting va o'rinlar».
--   Farzandning: 1) sinfdagi o'rni, 2) maktabdagi o'rni, 3) har bir guruh/fan (Matematika, Ingliz tili,
--   Arab/Koreys tili, repetitor) bo'yicha o'rni — ustozi, o'rtacha bali va o'tgan haftaga nisbatan o'zgarishi bilan.
--   O'rinlar shu o'quv yili boshidan (1-sentabr) hisoblanadi. O'zgarish — oxirgi 7 kunga nisbatan.
-- Supabase → SQL Editor ga to'liq nusxalab, "Run" bosing (loyiha: yurt-school). Avval 69 va 82 ishga tushgan bo'lsin.
-- Qayta ishga tushirish xavfsiz.

create or replace function public.parent_ranks(p_sid text default null) returns jsonb
language plpgsql stable security definer set search_path = public as $$
#variable_conflict use_variable
declare kid text; cid bigint; g1 boolean; cname text; today date; yfrom date; wk date;
        cls jsonb; sch jsonb; subs jsonb; avg5 numeric;
begin
  if p_sid is not null then
    if not public.yk_is_my_kid(p_sid) then raise exception 'Bu sizning farzandingiz emas' using errcode = '42501'; end if;
    kid := p_sid;
  else
    select k.id::text into kid from public.my_kids() k order by k.full_name limit 1;
  end if;
  if kid is null then return null; end if;
  select s.class_id, c.name into cid, cname from public.students s join public.classes c on c.id = s.class_id where s.id::text = kid;
  g1 := public.yk_g1(cid);
  today := (now() at time zone 'Asia/Tashkent')::date;
  yfrom := make_date(case when extract(month from today) >= 9 then extract(year from today)::int else extract(year from today)::int - 1 end, 9, 1);
  wk := today - 7;

  -- 1) Sinfdagi o'rin (asosiy sinf, jami ball bo'yicha)
  with st as (select s.id from public.students s where s.class_id = cid and coalesce(btrim(s.full_name), '') <> ''),
  tot as (
    select st.id,
      coalesce(sum(public.yk_day_total(g1, d.att, d.book, d.sport, d.behavior, d.kindness, d.activity))
               filter (where d.day between yfrom and today), 0) as tnow,
      coalesce(sum(public.yk_day_total(g1, d.att, d.book, d.sport, d.behavior, d.kindness, d.activity))
               filter (where d.day between yfrom and wk), 0) as told,
      count(*) filter (where d.att is not null and d.day between yfrom and today) as days
      from st left join public.daily_scores d on d.student_id = st.id group by st.id),
  rk as (select id, tnow, days, rank() over (order by tnow desc) rn, rank() over (order by told desc) ro, count(*) over () sz from tot)
  select jsonb_build_object('rank', rn, 'size', sz, 'delta', ro - rn),
         case when days > 0 then round(tnow * 5.0 / (days * 51), 1) else null end
    into cls, avg5 from rk where id::text = kid;

  -- 2) Maktabdagi o'rin (barcha asosiy sinf o'quvchilari)
  with st as (
    select s.id, public.yk_g1(s.class_id) as g1
      from public.students s join public.classes c on c.id = s.class_id
     where c.kind is distinct from 'rep' and coalesce(c.grp, '') = '' and coalesce(c.subject, '') !~* '^(arab|koreys)'
       and coalesce(btrim(s.full_name), '') <> ''),
  tot as (
    select st.id,
      coalesce(sum(public.yk_day_total(st.g1, d.att, d.book, d.sport, d.behavior, d.kindness, d.activity))
               filter (where d.day between yfrom and today), 0) as tnow,
      coalesce(sum(public.yk_day_total(st.g1, d.att, d.book, d.sport, d.behavior, d.kindness, d.activity))
               filter (where d.day between yfrom and wk), 0) as told
      from st left join public.daily_scores d on d.student_id = st.id group by st.id),
  rk as (select id, rank() over (order by tnow desc) rn, rank() over (order by told desc) ro, count(*) over () sz from tot)
  select jsonb_build_object('rank', rn, 'size', sz, 'delta', ro - rn) into sch from rk where id::text = kid;

  -- 3) Fan va guruhlar bo'yicha o'rin
  with k as (
    select public.yk_norm3((select full_name from public.students where id::text = kid)) as nk,
           public.yk_norm3(public.yk_first2((select full_name from public.students where id::text = kid))) as nk2,
           coalesce((select grade from public.classes where id = cid),
                    nullif(substring(cname from '^\s*(\d+)'), '')::int) as cg),
  links as (  -- kid bog'langan guruh yozuvlari (yk_grades_of bilan bir xil qoida + student_links)
    select distinct g.id::text as gid, gc.id as gcid, gc.name::text as gname,
           coalesce(nullif(gc.subject, ''), gc.name)::text as subj, gc.kind is not distinct from 'rep' as rep
      from k, public.students g join public.classes gc on gc.id = g.class_id
     where coalesce(btrim(g.full_name), '') <> ''
       and (gc.kind = 'rep' or coalesce(gc.grp, '') <> '' or coalesce(gc.subject, '') ~* '^(arab|koreys)')
       and (public.yk_norm3(g.full_name) = k.nk or public.yk_norm3(public.yk_first2(g.full_name)) = k.nk2)
       and (gc.grade is null or k.cg is null or gc.grade = k.cg or gc.name ~ ('(^|[^0-9])' || k.cg || '([^0-9]|$)'))
    union
    select distinct sl.gid, gc.id, gc.name::text, coalesce(nullif(gc.subject, ''), gc.name)::text, gc.kind is not distinct from 'rep'
      from public.student_links sl join public.students g on g.id::text = sl.gid join public.classes gc on gc.id = g.class_id
     where sl.kid = kid),
  mem as (select l.gcid, l.gname, l.subj, l.rep, s.id as sid from links l
            join public.students s on s.class_id = l.gcid and coalesce(btrim(s.full_name), '') <> ''),
  gsc as (  -- guruh (3/4/6): kunlik att+hw+activity+behavior; repetitor: rep_pct
    select m.gcid, m.sid,
      coalesce(sum(case when (d.att = 1) then 1 else 0 end + coalesce(d.hw, 0) + coalesce(d.activity, 0) + coalesce(d.behavior, 0))
               filter (where d.day between yfrom and today), 0) as gnow,
      coalesce(sum(case when (d.att = 1) then 1 else 0 end + coalesce(d.hw, 0) + coalesce(d.activity, 0) + coalesce(d.behavior, 0))
               filter (where d.day between yfrom and wk), 0) as gold,
      round(avg((coalesce(d.hw, 0) + coalesce(d.activity, 0) + coalesce(d.behavior, 0)) / 3.0)
            filter (where d.day between yfrom and today and d.att is not null), 1) as gavg
      from mem m left join public.daily_scores d on d.student_id = m.sid where not m.rep group by m.gcid, m.sid),
  rsc as (
    select m.gcid, m.sid,
      coalesce(round(avg(public.yk_rep_pct(r.att, r.task)) filter (where r.day between yfrom and today), 1), 0) as gnow,
      coalesce(round(avg(public.yk_rep_pct(r.att, r.task)) filter (where r.day between yfrom and wk), 1), 0) as gold,
      round(avg(r.task) filter (where r.day between yfrom and today), 1) as gavg
      from mem m left join public.rep_daily r on r.student_id = m.sid where m.rep group by m.gcid, m.sid),
  allsc as (select * from gsc union all select * from rsc),
  rkd as (
    select a.*, rank() over (partition by a.gcid order by a.gnow desc) rn,
           rank() over (partition by a.gcid order by a.gold desc) ro, count(*) over (partition by a.gcid) sz
      from allsc a),
  tch as (
    select t.class_id, string_agg(p.full_name::text, ', ' order by p.full_name) as names
      from public.teacher_classes t join public.profiles p on p.id = t.user_id group by t.class_id),
  mine as (
    select l.gcid, l.gname, l.subj, l.rep, r.rn, r.ro, r.sz, r.gavg, l.gid
      from links l join rkd r on r.gcid = l.gcid and r.sid::text = l.gid)
  select coalesce(jsonb_agg(jsonb_build_object(
           'class_id', mine.gcid, 'name', mine.subj, 'group_name', mine.gname,
           'teacher', (select names from tch where tch.class_id = mine.gcid),
           'kind', case when mine.rep then 'repetitor' else 'guruh' end,
           'rank', mine.rn, 'size', mine.sz, 'delta', mine.ro - mine.rn,
           'avg', mine.gavg, 'medal', case when mine.rn <= 3 then mine.rn else null end)
           order by mine.rn, mine.subj), '[]'::jsonb)
    into subs from mine;

  return jsonb_build_object('sid', kid, 'name', (select full_name from public.students where id::text = kid),
    'class_id', cid, 'class_name', cname, 'avg', avg5, 'class', cls, 'school', sch, 'subjects', subs);
end $$;
revoke all on function public.parent_ranks(text) from public, anon;
grant execute on function public.parent_ranks(text) to authenticated;

notify pgrst, 'reload schema';

-- Tekshiruv uchun (ota-ona sifatida): select public.parent_ranks();
select 'Tayyor — parent_ranks() yaratildi' as natija;

-- ################################ 84 ################################
-- Yangilanish 84: 1) Har bir fan/guruh o'qituvchisi o'zi dars o'tadigan hafta kunlarini belgilaydi.
--                 2) Ingliz tili / Matematika (va boshqa guruh) o'qituvchilari o'z o'quvchisiga ota-ona
--                    telefon raqamini yozadi va bitta tugma bilan qo'ng'iroq qiladi.
-- Supabase → SQL Editor ga to'liq nusxalab, "Run" bosing (loyiha: yurt-school). Qayta ishga tushirish xavfsiz.

-- Yordamchi: joriy foydalanuvchi shu sinf/guruhda o'qituvchimi?
create or replace function public.yk_teaches(p_class bigint) returns boolean
language sql stable security definer set search_path = public as $$
  select public.yk_role() = 'admin'
      or exists (select 1 from public.teacher_classes t where t.user_id = auth.uid() and t.class_id = p_class)
$$;
grant execute on function public.yk_teaches(bigint) to authenticated;

-- 1) O'qituvchi o'z dars kunlarini o'zi belgilaydi (o'z biriktirilgan sinfi uchun)
create or replace function public.set_my_days(p_class bigint, p_days smallint[]) returns smallint[]
language plpgsql security definer set search_path = public as $$
declare d smallint[];
begin
  if not exists (select 1 from public.teacher_classes t where t.user_id = auth.uid() and t.class_id = p_class)
     and public.yk_role() <> 'admin' then
    raise exception 'Bu sinf sizga biriktirilmagan' using errcode = '42501';
  end if;
  select array(select distinct x from unnest(coalesce(p_days, '{}'::smallint[])) x where x between 1 and 6 order by 1) into d;
  update public.teacher_classes set days = nullif(d, '{}'::smallint[])
   where user_id = auth.uid() and class_id = p_class;
  return d;
end $$;
revoke all on function public.set_my_days(bigint, smallint[]) from public, anon;
grant execute on function public.set_my_days(bigint, smallint[]) to authenticated;

-- 2a) Guruh o'qituvchisi: o'z o'quvchilarining ota-ona telefonlarini ko'radi
create or replace function public.group_phones(p_class bigint)
returns table (student_id text, parent_phone text)
language plpgsql stable security definer set search_path = public as $$
begin
  if not public.yk_teaches(p_class) then
    raise exception 'Bu sinf sizga biriktirilmagan' using errcode = '42501';
  end if;
  return query
  select s.id::text, sp.parent_phone::text
    from public.students s left join public.student_private sp on sp.student_id = s.id
   where s.class_id = p_class and coalesce(btrim(s.full_name), '') <> '';
end $$;
revoke all on function public.group_phones(bigint) from public, anon;
grant execute on function public.group_phones(bigint) to authenticated;

-- 2b) Guruh o'qituvchisi: o'quvchiga ota-ona telefon raqamini yozadi/yangilaydi
create or replace function public.set_group_phone(p_sid text, p_phone text) returns text
language plpgsql security definer set search_path = public as $$
declare cid bigint; ph text;
begin
  select s.class_id into cid from public.students s where s.id::text = p_sid;
  if cid is null then raise exception 'O''quvchi topilmadi'; end if;
  if not public.yk_teaches(cid) then
    raise exception 'Bu o''quvchi sizning guruhingizda emas' using errcode = '42501';
  end if;
  ph := nullif(regexp_replace(coalesce(p_phone, ''), '[^0-9+]', '', 'g'), '');
  if ph is not null and length(regexp_replace(ph, '\D', '', 'g')) < 9 then
    raise exception 'Telefon raqami to''liq emas';
  end if;
  update public.student_private set parent_phone = ph where student_id::text = p_sid;
  if not found then
    insert into public.student_private (student_id, parent_phone) values (p_sid::uuid, ph);
  end if;
  return ph;
end $$;
revoke all on function public.set_group_phone(text, text) from public, anon;
grant execute on function public.set_group_phone(text, text) to authenticated;

notify pgrst, 'reload schema';
select 'Tayyor — set_my_days, group_phones, set_group_phone yaratildi' as natija;

notify pgrst, 'reload schema';

-- Natija: o'rnatilgan imkoniyatlar
select (select count(*) from information_schema.columns where table_name = 'payments' and column_name in ('method', 'amount', 'yearly', 'rec_no')) = 4 as "to'lov",
       to_regclass('public.expenses') is not null as xarajatlar,
       to_regclass('public.pay_reports') is not null as hisobot,
       to_regprocedure('public.parent_grades(date,date)') is not null as "barcha baholar",
       to_regprocedure('public.parent_ranks(text)') is not null as reyting,
       to_regprocedure('public.teacher_gaps(date)') is not null as "baho qo'yilmaganlar",
       to_regclass('public.student_links') is not null as "guruh bog'lash",
       (select count(*) from information_schema.columns where table_name = 'profiles' and column_name in ('bux', 'obs', 'admin2')) = 3 as "buxgalter/kuzatuvchi";


-- =====================================================================================
-- yurt/sql/17-reyting-tuzatish.sql
-- =====================================================================================
-- =====================================================================================
-- Yurt School: «function public.yk_is_my_kid(text) does not exist» xatosini tuzatish
-- Ota-ona profilidagi «Reyting va o'rinlar» shu funksiyadan foydalanadi (o'quvchi shu ota-onaning farzandimi).
-- yurt-school → SQL Editor → Run. Qayta ishga tushirish xavfsiz.
-- =====================================================================================
create or replace function public.yk_is_my_kid(p_sid text) returns boolean
language sql stable security definer set search_path = public, auth as $$
  select exists (
    select 1 from public.student_private sp
     where sp.student_id::text = p_sid
       and (sp.claimed_by = auth.uid()
            or right(regexp_replace(coalesce(sp.parent_phone, ''), '\D', '', 'g'), 9)
               = (select substring(u.email from '^p(\d{9})@') from auth.users u where u.id = auth.uid())))
  or exists (select 1 from public.profiles p where p.id = auth.uid() and p.student_id::text = p_sid)
  or exists (select 1 from public.my_kids() k where k.id::text = p_sid)
$$;
revoke all on function public.yk_is_my_kid(text) from public, anon;
grant execute on function public.yk_is_my_kid(text) to authenticated;

notify pgrst, 'reload schema';

select to_regprocedure('public.yk_is_my_kid(text)') is not null as tuzatildi;


-- =====================================================================================
-- yurt/sql/18 — o'quvchilar reytingi va davomatsiz guruhlar (Yurt School sinflari qismi kirmaydi)
-- =====================================================================================
-- ---------- 3) Maktab bo'yicha o'quvchilar reytingi (admin va kuzatuvchi) ----------
create or replace function public.school_ranking(p_from date, p_to date)
 returns table (student_id text, full_name text, class_id bigint, total int, days int,
                class_rank int, class_size int, school_rank int, school_size int)
 language plpgsql stable security definer set search_path to 'public'
as $function$
begin
  if coalesce(public.yk_role(), '') <> 'admin' and not coalesce(public.yk_admin2(), false) then
    raise exception 'Ruxsat yo''q' using errcode = '42501';
  end if;
  return query
  with st as (
    select s.id, s.full_name, s.class_id, public.yk_g1(s.class_id) as g1
      from public.students s join public.classes c on c.id = s.class_id
     where c.kind = 'sinf' and coalesce(c.grp, '') = '' and coalesce(c.subject, '') = '' and btrim(s.full_name) <> ''),
  t as (
    select st.id, st.full_name, st.class_id,
           coalesce(sum(public.yk_day_total(st.g1, d.att, d.book, d.sport, d.behavior, d.kindness, d.activity)), 0)::int as tot,
           (count(d.day) filter (where d.att is not null))::int as dn
      from st left join public.daily_scores d on d.student_id = st.id and d.day between p_from and p_to
     group by st.id, st.full_name, st.class_id)
  select t.id::text, t.full_name::text, t.class_id::bigint, t.tot, t.dn,
         (rank() over (partition by t.class_id order by t.tot desc))::int,
         (count(*) over (partition by t.class_id))::int,
         (rank() over (order by t.tot desc))::int,
         (count(*) over ())::int
    from t;
end $function$;
revoke all on function public.school_ranking(date, date) from public, anon;
grant execute on function public.school_ranking(date, date) to authenticated;

-- ---------- 4) Davomatsiz guruhlar: Matematika (3), Rus tili (7), 8-guruh fanlari ----------
create or replace function public.yurt_noatt(p_class bigint)
 returns boolean language sql stable security definer set search_path to 'public'
as $function$
  select coalesce((select coalesce(c.grp, '') <> '' and c.kind is distinct from 'rep'
                          and coalesce(c.subject, '') ~* '^(matem|rus|kimyo|biologiya|tarix|fizika|geografiya)'
                     from public.classes c where c.id = p_class), false)
$function$;

-- Kun yakunlandi: davomatsiz guruhlarda — uyga vazifa, faollik va tartib-intizom qo'yilgan bo'lsa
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
      done := new.att is not null and (new.att = 0 or (new.behavior is not null
              and (t = 'g1' or new.book is not null) and (t = 'yuqori' or new.sport is not null)));
    end if;
  end if;
  if not done then new.done_at := null;
  elsif new.done_at is null then new.done_at := now();
  end if;
  return new;
end $function$;

-- Sinflar reytingi: davomatsiz guruhlarda kunlik maksimal 15 ball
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
              else round(d.t * 100.0 / (c.n * case when c.na then 15 when c.grp then 16 else 51 end), 1) end
    from c left join d on d.class_id = c.id left join r on r.class_id = c.id;
end $function$;

-- Mavjud yozuvlarni yangi qoida bo'yicha qayta belgilash (davomatsiz guruhlar)
update public.daily_scores d set att = d.att
  from public.students s where s.id = d.student_id and public.yurt_noatt(s.class_id);

notify pgrst, 'reload schema';


-- =====================================================================================
-- yurt/sql/19-parol-va-xodimlar.sql
-- =====================================================================================
-- =====================================================================================
-- Yurt School: 19-yangilanish — ota-ona parolini tiklash va xodimlar ruxsatlari
--  1) Ota-ona parolini unutsa: kirish oynasida «Parolni unutdingizmi?» → so'rov yuboradi →
--     admin (yoki sinf rahbari, yoki «parol» ruxsati bor xodim) 6 xonali TIKLASH KODINI beradi →
--     ota-ona telefon + kod bilan O'ZI yangi parol qo'yadi. Kod 24 soat amal qiladi, 5 ta noto'g'ri urinishdan
--     keyin bekor bo'ladi. Parol va kod faqat shifrlangan (bcrypt) holda saqlanadi.
--  2) Xodimlar: Buxgalter, Kuzatuvchi, Yordamchi admin. Bosh admin ularning profilini ko'radi
--     (oxirgi kirish vaqti), ismini va parolini o'zgartiradi, turini almashtiradi va QO'SHIMCHA RUXSATLAR beradi:
--       parol   — ota-onalar parolini tiklash (kod berish)
--       telefon — o'quvchilar ro'yxati va ota-ona telefonlari (ism, telefon, o'quvchi qo'shish)
--       baho    — baholar va davomatni tahrirlash
--       tolov   — to'lov qabul qilish va xarajatlar
--       taom    — taomnoma kiritish
--       fikr    — fikr-mulohazalarni ko'rish
--       zaxira  — zaxira nusxani yuklab olish
--     Ruxsatlar baza darajasida tekshiriladi: ruxsatsiz o'zgartirishni baza rad etadi.
-- yurt-school → SQL Editor → hammasini nusxalab → Run. Qayta ishga tushirish xavfsiz.
-- =====================================================================================

create extension if not exists pgcrypto with schema extensions;

-- ---------- Xodim belgilari va ruxsatlar ----------
alter table public.profiles add column if not exists admin2 boolean not null default false;
alter table public.profiles add column if not exists obs boolean not null default false;
alter table public.profiles add column if not exists bux boolean not null default false;
alter table public.profiles add column if not exists perms text[] not null default '{}';

-- Hech kim o'z ruxsatlarini o'zi o'zgartira olmasin (faqat bosh admin)
create or replace function public.yk_perms_guard() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if current_user in ('postgres', 'supabase_admin', 'service_role') or public.yk_role() = 'admin' then return new; end if;
  new.perms := old.perms; new.admin2 := old.admin2; new.obs := old.obs; new.bux := old.bux; new.role := old.role;
  return new;
end $$;
drop trigger if exists yk_perms_guard on public.profiles;
create trigger yk_perms_guard before update on public.profiles for each row execute function public.yk_perms_guard();

-- Ruxsat bormi? Bosh admin — hammasiga; xodim (buxgalter/kuzatuvchi/yordamchi admin) — berilganlariga
create or replace function public.yk_perm(p text) returns boolean
language sql stable security definer set search_path = public as $$
  select coalesce((select pr.role = 'admin'
                       or (pr.role = 'teacher' and (pr.obs or pr.admin2 or pr.bux) and p = any(pr.perms))
                     from public.profiles pr where pr.id = auth.uid()), false)
$$;
revoke all on function public.yk_perm(text) from public, anon;
grant execute on function public.yk_perm(text) to authenticated;

-- 2-darajali (yordamchi) admin va kuzatuvchi — hamma narsani O'QIYDI
create or replace function public.yk_admin2() returns boolean
language sql stable security definer set search_path = public as $$
  select coalesce((select p.admin2 or p.obs from public.profiles p where p.id = auth.uid() and p.role = 'teacher'), false)
$$;
grant execute on function public.yk_admin2() to authenticated;

-- «To'lovlar» ruxsati berilgan xodim buxgalter kabi ishlaydi (to'lov va xarajatlar)
create or replace function public.yk_bux() returns boolean
language sql stable security definer set search_path = public as $$
  select coalesce((select p.bux or ((p.obs or p.admin2) and 'tolov' = any(p.perms))
                     from public.profiles p where p.id = auth.uid() and p.role = 'teacher'), false)
$$;
grant execute on function public.yk_bux() to authenticated;

-- «O'quvchilar va telefonlar» ruxsati: barcha sinflarda o'quvchi ismi, ota-ona telefoni, o'quvchi qo'shish
create or replace function public.yk_can_class(p_class bigint) returns boolean
language sql stable security definer set search_path = public as $$
  select public.yk_role() = 'admin'
      or public.yk_perm('telefon')
      or exists (select 1 from public.teacher_classes t where t.user_id = auth.uid() and t.class_id = p_class and t.role = 'rahbar')
      or (exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'teacher' and p.class_id = p_class)
          and not exists (select 1 from public.teacher_classes t where t.user_id = auth.uid() and t.class_id = p_class))
$$;
grant execute on function public.yk_can_class(bigint) to authenticated;

-- Jadval darajasidagi ruxsatlar (mavjud qoidalarga QO'SHIMCHA)
do $$
declare r record;
begin
  for r in select * from (values
      ('menu', 'taom', 'all'), ('feedback', 'fikr', 'select'),
      ('students', 'telefon', 'update'), ('student_private', 'telefon', 'select'), ('student_private', 'telefon', 'update'),
      ('daily_scores', 'baho', 'all'), ('rep_daily', 'baho', 'all'), ('subject_scores', 'baho', 'all'), ('score_changes', 'baho', 'insert')
    ) v(t, p, op)
  loop
    if to_regclass('public.' || r.t) is null then continue; end if;
    execute format('drop policy if exists %I on public.%I', 'perm_' || r.p || '_' || r.op, r.t);
    if r.op = 'select' then
      execute format('create policy %I on public.%I for select to authenticated using (public.yk_perm(%L))', 'perm_' || r.p || '_' || r.op, r.t, r.p);
    elsif r.op = 'insert' then
      execute format('create policy %I on public.%I for insert to authenticated with check (public.yk_perm(%L))', 'perm_' || r.p || '_' || r.op, r.t, r.p);
    elsif r.op = 'update' then
      execute format('create policy %I on public.%I for update to authenticated using (public.yk_perm(%L)) with check (public.yk_perm(%L))', 'perm_' || r.p || '_' || r.op, r.t, r.p, r.p);
    else
      execute format('create policy %I on public.%I for all to authenticated using (public.yk_perm(%L)) with check (public.yk_perm(%L))', 'perm_' || r.p || '_' || r.op, r.t, r.p, r.p);
    end if;
  end loop;
end $$;

-- Kuzatuvchi: hech narsani o'zgartira olmaydi — faqat bosh admin bergan ruxsat doirasida
create or replace function public.yk_obs_ok(t text) returns boolean
language sql stable security definer set search_path = public as $$
  select case
    when t = 'menu' then public.yk_perm('taom')
    when t = 'feedback' then public.yk_perm('fikr')
    when t in ('students', 'student_private') then public.yk_perm('telefon')
    when t in ('daily_scores', 'subject_scores', 'rep_daily', 'score_changes') then public.yk_perm('baho')
    when t ~ '^(payments|expenses|pay_)' then public.yk_perm('tolov')
    else false end
$$;
grant execute on function public.yk_obs_ok(text) to authenticated;

do $$
declare t text;
begin
  for t in select c.relname from pg_class c join pg_namespace n on n.oid = c.relnamespace
            where n.nspname = 'public' and c.relkind = 'r' and c.relrowsecurity and c.relname <> 'push_subs' loop
    execute format('drop policy if exists obs_no_ins on public.%I', t);
    execute format('drop policy if exists obs_no_upd on public.%I', t);
    execute format('drop policy if exists obs_no_del on public.%I', t);
    execute format('create policy obs_no_ins on public.%I as restrictive for insert to authenticated with check (not public.yk_obs() or public.yk_obs_ok(%L))', t, t);
    execute format('create policy obs_no_upd on public.%I as restrictive for update to authenticated using (not public.yk_obs() or public.yk_obs_ok(%L))', t, t);
    execute format('create policy obs_no_del on public.%I as restrictive for delete to authenticated using (not public.yk_obs() or public.yk_obs_ok(%L))', t, t);
  end loop;
end $$;

-- ---------- Bosh admin: xodimlar ro'yxati va boshqaruvi ----------
create or replace function public.staff_list()
returns table (id uuid, full_name text, phone text, kind text, perms text[], last_sign_in timestamptz,
               created_at timestamptz, classes int)
language plpgsql stable security definer set search_path = public as $$
#variable_conflict use_column
begin
  if public.yk_role() is distinct from 'admin' then raise exception 'Faqat bosh admin' using errcode = '42501'; end if;
  return query
  select p.id, p.full_name::text, p.phone::text,
         case when p.bux then 'bux' when p.admin2 then 'admin2' when p.obs then 'obs' else '' end,
         coalesce(p.perms, '{}'), u.last_sign_in_at, u.created_at,
         (select count(*) from public.teacher_classes t where t.user_id = p.id)::int
    from public.profiles p left join auth.users u on u.id = p.id
   where p.role = 'teacher'
   order by (p.bux or p.admin2 or p.obs) desc, p.full_name;
end $$;
revoke all on function public.staff_list() from public, anon;
grant execute on function public.staff_list() to authenticated;

-- Turini va ruxsatlarini belgilash. p_kind: '' (oddiy o'qituvchi), 'bux', 'obs', 'admin2'
create or replace function public.set_staff(p_id uuid, p_kind text, p_perms text[]) returns void
language plpgsql security definer set search_path = public as $$
declare k text := coalesce(p_kind, ''); ps text[];
begin
  if public.yk_role() is distinct from 'admin' then raise exception 'Faqat bosh admin' using errcode = '42501'; end if;
  if k not in ('', 'bux', 'obs', 'admin2') then raise exception 'Noma''lum xodim turi: %', k; end if;
  select coalesce(array_agg(distinct x order by x), '{}') into ps from unnest(coalesce(p_perms, '{}')) x
   where x in ('parol', 'telefon', 'baho', 'tolov', 'taom', 'fikr', 'zaxira')
     and (k <> 'bux' or x in ('parol', 'taom', 'fikr'));
  if k = '' then ps := '{}'; end if;
  update public.profiles set bux = (k = 'bux'), obs = (k = 'obs'), admin2 = (k = 'admin2'), perms = ps
   where id = p_id and role = 'teacher';
  if not found then raise exception 'Akkaunt topilmadi'; end if;
  -- Kuzatuvchi va yordamchi admin boshqaruv panelida ishlaydi: sinf biriktirishlari olib tashlanadi
  if k in ('obs', 'admin2') then delete from public.teacher_classes where user_id = p_id; end if;
end $$;
revoke all on function public.set_staff(uuid, text, text[]) from public, anon;
grant execute on function public.set_staff(uuid, text, text[]) to authenticated;

-- ---------- Ota-ona parolini tiklash ----------
create table if not exists public.parent_pw_reset (
  phone text primary key,
  user_id uuid not null,
  code_hash text,
  expires_at timestamptz,
  tries int not null default 0,
  issued_by uuid,
  issued_name text,
  issued_at timestamptz,
  requested_at timestamptz,
  req_n int not null default 0,
  done_at timestamptz
);
alter table public.parent_pw_reset enable row level security;
revoke all on public.parent_pw_reset from anon, authenticated;
drop policy if exists admin2_read on public.parent_pw_reset;

-- Telefon bo'yicha ota-ona akkaunti
create or replace function public.yk_parent_uid(p_phone text) returns uuid
language sql stable security definer set search_path = public as $$
  select sp.claimed_by from public.student_private sp join public.profiles pr on pr.id = sp.claimed_by and pr.role = 'parent'
   where public.norm_phone(sp.parent_phone) = public.norm_phone(p_phone) and length(public.norm_phone(p_phone)) = 9
   order by sp.student_id limit 1
$$;
revoke all on function public.yk_parent_uid(text) from public, anon, authenticated;

-- Ota-ona: «Parolni unutdim» so'rovi. Javob: ok | none (raqam ro'yxatda yo'q) | noacc (hali ro'yxatdan o'tmagan) | bad
create or replace function public.pw_request(p_phone text) returns text
language plpgsql security definer set search_path = public as $$
declare ph text := public.norm_phone(p_phone); uid uuid;
begin
  if length(coalesce(ph, '')) <> 9 then return 'bad'; end if;
  uid := public.yk_parent_uid(ph);
  if uid is null then
    return case when exists (select 1 from public.student_private where public.norm_phone(parent_phone) = ph) then 'noacc' else 'none' end;
  end if;
  insert into public.parent_pw_reset as r (phone, user_id, requested_at, req_n) values (ph, uid, now(), 1)
  on conflict (phone) do update set user_id = excluded.user_id, requested_at = now(), done_at = null,
    req_n = case when r.requested_at > now() - interval '2 minutes' then r.req_n else least(r.req_n + 1, 99) end;
  return 'ok';
end $$;
revoke all on function public.pw_request(text) from public;
grant execute on function public.pw_request(text) to anon, authenticated;

-- Kod berish huquqi: bosh admin, «parol» ruxsati bor xodim yoki farzandining sinf rahbari
create or replace function public.yk_pw_can(p_phone text) returns boolean
language sql stable security definer set search_path = public as $$
  select public.yk_perm('parol') or exists (
    select 1 from public.student_private sp join public.students s on s.id = sp.student_id
      join public.teacher_classes t on t.class_id = s.class_id and t.user_id = auth.uid() and t.role = 'rahbar'
     where public.norm_phone(sp.parent_phone) = public.norm_phone(p_phone))
$$;
revoke all on function public.yk_pw_can(text) from public, anon, authenticated;

-- Kutilayotgan so'rovlar (so'nggi 14 kun)
create or replace function public.pw_requests()
returns table (phone text, requested_at timestamptz, req_n int, kids text, issued_at timestamptz, issued_name text, active boolean)
language sql stable security definer set search_path = public as $$
  select r.phone, r.requested_at, r.req_n,
         (select string_agg(s.full_name || ' (' || c.name || ')', ', ' order by c.id, s.slot)
            from public.student_private sp join public.students s on s.id = sp.student_id join public.classes c on c.id = s.class_id
           where public.norm_phone(sp.parent_phone) = r.phone and btrim(s.full_name) <> ''
             and coalesce(c.grp, '') = '' and c.kind is distinct from 'rep'),
         r.issued_at, r.issued_name, (r.code_hash is not null and r.expires_at > now())
    from public.parent_pw_reset r
   where r.requested_at > now() - interval '14 days' and r.done_at is null and public.yk_pw_can(r.phone)
   order by r.requested_at desc
$$;
revoke all on function public.pw_requests() from public, anon;
grant execute on function public.pw_requests() to authenticated;

-- 6 xonali tiklash kodi (24 soat). Kod faqat shu javobda bir marta ko'rinadi.
create or replace function public.pw_issue_code(p_phone text)
returns table (code text, kids text, expires_at timestamptz)
language plpgsql security definer set search_path = public as $$
#variable_conflict use_column
declare ph text := public.norm_phone(p_phone); uid uuid; c text; nm text;
begin
  if length(coalesce(ph, '')) <> 9 then raise exception 'Telefon raqam noto''g''ri (9 ta raqam)'; end if;
  if not public.yk_pw_can(ph) then raise exception 'Bu ota-onaga kod berishga ruxsatingiz yo''q' using errcode = '42501'; end if;
  uid := public.yk_parent_uid(ph);
  if uid is null then raise exception 'Bu raqam bilan ota-ona hali ro''yxatdan o''tmagan — unga «Ro''yxatdan o''tish» ni ayting'; end if;
  c := lpad(((('x' || encode(extensions.gen_random_bytes(4), 'hex'))::bit(32)::bigint) % 1000000)::text, 6, '0');
  select full_name into nm from public.profiles where id = auth.uid();
  insert into public.parent_pw_reset as r (phone, user_id, code_hash, expires_at, tries, issued_by, issued_name, issued_at, done_at)
  values (ph, uid, extensions.crypt(c, extensions.gen_salt('bf')), now() + interval '24 hours', 0, auth.uid(), nm, now(), now())
  on conflict (phone) do update set user_id = excluded.user_id, code_hash = excluded.code_hash, expires_at = excluded.expires_at,
    tries = 0, issued_by = excluded.issued_by, issued_name = excluded.issued_name, issued_at = now(), done_at = now();
  return query select c,
    (select string_agg(s.full_name, ', ' order by s.class_id, s.slot) from public.student_private sp join public.students s on s.id = sp.student_id
      join public.classes cl on cl.id = s.class_id
     where public.norm_phone(sp.parent_phone) = ph and btrim(s.full_name) <> '' and coalesce(cl.grp, '') = '' and cl.kind is distinct from 'rep'),
    now() + interval '24 hours';
end $$;
revoke all on function public.pw_issue_code(text) from public, anon;
grant execute on function public.pw_issue_code(text) to authenticated;

-- Ota-ona: telefon + kod + yangi parol. Javob: ok yoki xato matni
create or replace function public.pw_reset(p_phone text, p_code text, p_pw text) returns text
language plpgsql security definer set search_path = public as $$
declare ph text := public.norm_phone(p_phone); r public.parent_pw_reset;
begin
  if length(coalesce(ph, '')) <> 9 then return 'Telefon raqam noto''g''ri (9 ta raqam)'; end if;
  if length(coalesce(p_pw, '')) < 6 then return 'Yangi parol kamida 6 belgidan iborat bo''lsin'; end if;
  select * into r from public.parent_pw_reset where phone = ph for update;
  if not found or r.code_hash is null then return 'Bu raqamga tiklash kodi berilmagan. Avval so''rov yuboring va maktabdan kod oling'; end if;
  if r.expires_at < now() then update public.parent_pw_reset set code_hash = null where phone = ph;
    return 'Kod muddati tugagan (24 soat). Maktabdan yangi kod oling'; end if;
  if r.tries >= 5 then update public.parent_pw_reset set code_hash = null where phone = ph;
    return 'Juda ko''p noto''g''ri urinish. Maktabdan yangi kod oling'; end if;
  if extensions.crypt(btrim(coalesce(p_code, '')), r.code_hash) <> r.code_hash then
    update public.parent_pw_reset set tries = tries + 1 where phone = ph;
    return 'Kod noto''g''ri. Yana ' || (4 - r.tries) || ' marta urinish mumkin';
  end if;
  update auth.users set encrypted_password = extensions.crypt(p_pw, extensions.gen_salt('bf')), updated_at = now() where id = r.user_id;
  update public.parent_pw_reset set code_hash = null, tries = 0, done_at = now() where phone = ph;
  return 'ok';
end $$;
revoke all on function public.pw_reset(text, text, text) from public;
grant execute on function public.pw_reset(text, text, text) to anon, authenticated;

notify pgrst, 'reload schema';

-- Natija
select (select count(*) from public.profiles where role = 'teacher' and (bux or obs or admin2)) as xodimlar,
       to_regprocedure('public.pw_reset(text,text,text)') is not null as parol_tiklash,
       to_regprocedure('public.set_staff(uuid,text,text[])') is not null as ruxsatlar;


-- =====================================================================================
-- yurt/sql/20-boshlangich-fan-guruhlari.sql
-- =====================================================================================
-- =====================================================================================
-- Yurt School: 20-yangilanish — boshlang'ich sinflar (1–4) uchun fan guruhlari
--  1) Har bir boshlang'ich sinfga ALOHIDA uchta guruh, asosiy sinf nomi bilan:
--       «1-Fitratiy Arab tili», «1-Fitratiy Matematika», «1-Fitratiy Ingliz tili» va h.k.
--     Platformada ular «9-guruh: Boshlang'ich sinflar fan guruhlari» bo'limida chiqadi.
--  2) Asosiy sinf o'quvchilari guruhlarga KO'CHIRILADI va asosiy sinfdagi farzand bilan bog'lanadi —
--     guruh baholari ota-ona profilida va reytingda ko'rinadi.
--  3) Avtomatik moslash: asosiy sinfga yangi o'quvchi yozilsa, ismi o'zgartirilsa yoki o'chirilsa,
--     uchala guruhda ham o'zi o'zgaradi; o'quvchi boshqa boshlang'ich sinfga o'tkazilsa — guruhlari ham
--     (baholari saqlangan holda) yangi sinf guruhlariga o'tadi. Faylni qayta ishga tushirish shart emas.
--  4) Baholash: DAVOMATSIZ (davomat asosiy sinfda) — Uyga vazifa, Darsdagi faollik, Tartib-intizom
--     (har biri 0–5, kuniga ko'pi bilan 15 ball). Tartib-intizom 5 dan past bo'lsa, o'qituvchi izoh
--     (qaysi band buzilgani) tanlaydi — ota-onaga ko'rinadi.
-- yurt-school → SQL Editor → hammasini nusxalab → Run. Qayta ishga tushirish xavfsiz.
-- =====================================================================================

alter table public.daily_scores add column if not exists beh_band smallint;
do $$ begin
  alter table public.daily_scores add constraint daily_scores_beh_band_chk check (beh_band is null or beh_band between 1 and 3);
exception when duplicate_object then null; end $$;

-- Boshlang'ich asosiy sinfmi (1–4-sinf, guruh/fan emas)
create or replace function public.yurt_bosh_main(p_class bigint) returns boolean
language sql stable security definer set search_path = public as $$
  select coalesce((select c.kind = 'sinf' and coalesce(c.grp, '') = '' and coalesce(c.subject, '') = '' and c.grade between 1 and 4
                     from public.classes c where c.id = p_class), false)
$$;

-- Asosiy sinfning fan guruhlari (Arab tili, Matematika, Ingliz tili)
create or replace function public.yurt_bosh_groups(p_class bigint)
returns table (gid bigint, subject text)
language sql stable security definer set search_path = public as $$
  select g.id::bigint, g.subject::text from public.classes m
    join public.classes g on g.kind = 'sinf' and g.grade = m.grade
     and g.grp = btrim(regexp_replace(m.name, '^\s*\d+\s*-\s*', ''))
     and g.subject in ('Arab tili', 'Matematika', 'Ingliz tili')
   where m.id = p_class
$$;

-- ---------- 1) Guruhlarni yaratish ----------
do $$
declare m record; s text; k int; gname text; short text; nid int; n int := 0;
begin
  for m in select c.id, c.name, c.grade from public.classes c
            where c.kind = 'sinf' and coalesce(c.grp, '') = '' and coalesce(c.subject, '') = '' and c.grade between 1 and 4
            order by c.grade, c.id loop
    short := btrim(regexp_replace(m.name, '^\s*\d+\s*-\s*', ''));
    k := 0;
    foreach s in array array['Arab tili', 'Matematika', 'Ingliz tili'] loop
      k := k + 1;
      gname := m.name || ' ' || s;
      if exists (select 1 from public.classes where kind = 'sinf' and grade = m.grade and grp = short and subject = s) then
        update public.classes set name = gname where kind = 'sinf' and grade = m.grade and grp = short and subject = s and name <> gname;
        continue;
      end if;
      nid := 180 + k * 20 + m.id;                    -- Arab tili: 201…, Matematika: 221…, Ingliz tili: 241…
      if exists (select 1 from public.classes where id = nid) then nid := (select max(id) + 1 from public.classes); end if;
      insert into public.classes (id, name, kind, grade, grp, subject) values (nid, gname, 'sinf', m.grade, short, s);
      n := n + 1;
    end loop;
  end loop;
  raise notice 'Yangi guruhlar: %', n;
end $$;

-- ---------- 2) O'quvchilarni ko'chirish va 3) avtomatik moslash ----------
-- Bitta asosiy sinf o'quvchisini uning uchala guruhi bilan moslaydi
create or replace function public.yurt_bosh_sync_one(p_kid text) returns void
language plpgsql security definer set search_path = public as $$
declare s public.students; g record; cur record; nid public.students.id%type;
begin
  select * into s from public.students where id::text = p_kid;
  if not found or not public.yurt_bosh_main(s.class_id) then return; end if;
  for g in select * from public.yurt_bosh_groups(s.class_id) loop
    -- shu fan bo'yicha bog'langan guruh yozuvi (boshqa sinf guruhida bo'lsa ham)
    select gs.id, gs.class_id, gs.full_name into cur
      from public.student_links sl join public.students gs on gs.id::text = sl.gid join public.classes gc on gc.id = gs.class_id
     where sl.kid = p_kid and gc.subject = g.subject and gc.grade between 1 and 4 and coalesce(gc.grp, '') <> ''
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
end $$;
revoke all on function public.yurt_bosh_sync_one(text) from public, anon, authenticated;

create or replace function public.yurt_bosh_trg() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if pg_trigger_depth() > 1 then return null; end if;   -- guruh yozuvlarini o'zgartirganda qayta ishlamasin
  if public.yurt_bosh_main(new.class_id) then
    perform public.yurt_bosh_sync_one(new.id::text);
  elsif tg_op = 'UPDATE' and public.yurt_bosh_main(old.class_id) then
    -- yuqori sinfga o'tkazilgan: boshlang'ich guruhlardagi yozuvlari ro'yxatdan chiqariladi (baholari o'chmaydi)
    update public.students gs set full_name = ''
      from public.student_links sl, public.classes gc
     where sl.kid = new.id::text and gs.id::text = sl.gid and gc.id = gs.class_id
       and gc.grade between 1 and 4 and gc.subject in ('Arab tili', 'Matematika', 'Ingliz tili') and coalesce(gc.grp, '') <> '';
  end if;
  return null;
end $$;
drop trigger if exists yurt_bosh_sync on public.students;
create trigger yurt_bosh_sync after insert or update of full_name, class_id on public.students
  for each row execute function public.yurt_bosh_trg();

-- Hozirgi o'quvchilarni ko'chirish (bor bo'lganlari qayta qo'shilmaydi)
do $$
declare r record; n int := 0;
begin
  for r in select s.id from public.students s join public.classes c on c.id = s.class_id
            where c.kind = 'sinf' and coalesce(c.grp, '') = '' and coalesce(c.subject, '') = '' and c.grade between 1 and 4
              and btrim(s.full_name) <> '' order by c.id, s.slot loop
    perform public.yurt_bosh_sync_one(r.id::text); n := n + 1;
  end loop;
  raise notice 'Tekshirilgan o''quvchilar: %', n;
end $$;

-- ---------- 4) Davomatsiz guruhlar ro'yxatiga qo'shish ----------
create or replace function public.yurt_noatt(p_class bigint)
 returns boolean language sql stable security definer set search_path to 'public'
as $function$
  select coalesce((select coalesce(c.grp, '') <> '' and c.kind is distinct from 'rep'
                          and (coalesce(c.subject, '') ~* '^(matem|rus|kimyo|biologiya|tarix|fizika|geografiya)'
                               or (c.grade between 1 and 4 and coalesce(c.subject, '') ~* '^(arab|ingliz)'))
                     from public.classes c where c.id = p_class), false)
$function$;

notify pgrst, 'reload schema';

-- Natija: har bir boshlang'ich sinf guruhlari va o'quvchilar soni
select m.name as "Asosiy sinf",
       (select count(*) from public.students s where s.class_id = m.id and btrim(s.full_name) <> '') as "Sinfda",
       string_agg(g.subject || ': ' || (select count(*) from public.students s where s.class_id = g.gid and btrim(s.full_name) <> ''), ' · '
                  order by g.subject) as "Guruhlarda"
  from public.classes m cross join lateral public.yurt_bosh_groups(m.id) g
 where public.yurt_bosh_main(m.id)
 group by m.id, m.name order by m.grade, m.id;


-- =====================================================================================
-- yurt/sql/21-ustoz-farzandlari.sql
-- =====================================================================================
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


-- =====================================================================================
-- yurt/sql/23-sport-yoq-1-sinf.sql
-- =====================================================================================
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


-- =====================================================================================
-- yurt/sql/24-ball-yuksalishdek.sql
-- =====================================================================================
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


-- =====================================================================================
-- yurt/sql/27-platformani-toxtatish.sql
-- =====================================================================================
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


-- =====================================================================================
-- yurt/sql/28-tanga-tizimi.sql
-- =====================================================================================
-- =====================================================================================
-- Yurt School: 28-yangilanish — TANGA TIZIMI (Yuksalish maktabidagidek)
--  Mavjud 31/620 ballik kunlik vazifalar tizimi bilan PARALLEL ishlaydi, uni almashtirmaydi.
--  Kunlik tanga (eng ko'pi 10) — mavjud kiritishlardan AVTOMATIK hisoblanadi, hech kim qo'lda yozmaydi:
--    • maktabga keldi — 0,5
--    • kitob o'qish: 1–5 ball → 1, 6–8 → 1,5, 9–10 → 2
--    • odob: ball × 0,25 (eng ko'pi 2,5)
--    • Matematika va Ingliz tili (fan guruhlari va fan o'qituvchisi baholari):
--        5–9-sinf: uyga vazifa 5 → +2, bajarilmagan (1) → −1; faollik 5 → +2; tartib-intizom 4–5 → +1, 1–2 → −1;
--        1–4-sinf: uyga vazifa va faollik o'rtachasi bo'yicha pog'onali (5→5, 4→4, 3→2,5, 2→1, 1→0), shu kuni odob 8 dan past bo'lsa 0;
--        har fan bo'yicha haftasiga faqat dastlabki 3 kun hisoblanadi.
--  Haftalik «Ota-onaga yaxshilik» so'rovnomasi (juma–yakshanba): javob berilsa +2, ota-ona ulangan-u javob berilmasa −1
--  (−1 faqat tanga tizimi boshlangan 14-dekabr 2026 haftasidan boshlab).
--  Qo'lda ＋/−: o'qituvchi yoki sinf rahbari ro'yxatdan SABAB tanlab qo'shadi/ayiradi (jurnalga yoziladi, ota-ona ko'radi);
--  noto'g'ri yozuvni faqat bosh admin bekor qiladi (yozuv o'chmaydi, «bekor qilindi» deb qoladi).
--  Ko'rish: ota-ona — o'z farzandi; o'qituvchi — o'z sinfi/guruhi; admin, yordamchi admin, kuzatuvchi — butun maktab.
-- yurt-school → SQL Editor → hammasini nusxalab → Run. Qayta ishga tushirish xavfsiz.
-- =====================================================================================

-- ---------- 1) Qo'lda ＋/− sabablari ----------
create table if not exists public.coin_defs (code text primary key, label text not null, amount numeric not null, sort int not null default 0);
insert into public.coin_defs (code, label, amount, sort) values
  ('kitob85', 'Kitobxonlik ko''rsatkichi 85% dan yuqori', 10, 1),
  ('guruh_oshdi', 'Matematika yoki Ingliz tilidan bir guruh yuqoriga ko''tarildi', 10, 2),
  ('kitob_erta', 'O''qish uchun berilgan kitobni muddatidan oldin tugatdi', 3, 3),
  ('olimpiada', 'Olimpiada / tanlovda yutuq', 5, 4),
  ('yordam', 'Sinfga yordam', 2, 5),
  ('sokindi', 'So''kindi (asoslangan holda)', -5, 10),
  ('kech', 'Maktabga juda kech qoldi', -5, 11),
  ('formasiz', 'Formasiz keldi', -5, 12),
  ('xulq', 'Xulq-atvori buzildi', -5, 13)
on conflict (code) do nothing;
alter table public.coin_defs enable row level security;
revoke all on public.coin_defs from anon;
grant select on public.coin_defs to authenticated;
drop policy if exists coin_defs_read on public.coin_defs;
create policy coin_defs_read on public.coin_defs for select to authenticated using (true);

-- ---------- 2) Qo'lda ＋/− yozuvlari jurnali (faqat funksiyalar orqali) ----------
create table if not exists public.coin_events (
  id bigserial primary key,
  student_id uuid not null,
  day date not null default (now() at time zone 'Asia/Tashkent')::date,
  code text not null references public.coin_defs(code),
  amount numeric not null,
  note text,
  by_user uuid,
  by_name text,
  created_at timestamptz not null default now(),
  voided_at timestamptz, voided_by text, void_reason text
);
create index if not exists coin_events_st_idx on public.coin_events (student_id, day);
alter table public.coin_events enable row level security;
revoke all on public.coin_events from anon, authenticated;

-- ---------- 3) Funksiyalar ----------
create or replace function public.yk_coin_kid(p_sid uuid) returns uuid
language sql stable security definer set search_path = public as $$
  select case
    when exists (select 1 from public.students s join public.classes c on c.id = s.class_id
                  where s.id = p_sid and c.kind = 'sinf' and coalesce(c.grp, '') = '' and coalesce(c.subject, '') = '') then p_sid
    else coalesce(
      (select l.kid::uuid from public.student_links l where l.gid = p_sid::text limit 1),
      (select m.id from public.students g join public.classes gc on gc.id = g.class_id,
              public.students m join public.classes mc on mc.id = m.class_id
        where g.id = p_sid and public.yk_norm3(m.full_name) = public.yk_norm3(g.full_name)
          and mc.kind = 'sinf' and coalesce(mc.grp, '') = '' and coalesce(mc.subject, '') = ''
          and (gc.grade is null or mc.grade is null or mc.grade between gc.grade and gc.grade + 1)  -- «6-7-sinflar» guruhi: 6 va 7-sinf
        order by (gc.grade = mc.grade) desc limit 1))
  end
$$;
revoke all on function public.yk_coin_kid(uuid) from public, anon;
grant execute on function public.yk_coin_kid(uuid) to authenticated;

create or replace function public.yk_coin_can(p_sid uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select public.yk_role() = 'admin' or (
    not coalesce(public.yk_obs(), false) and exists (
      select 1 from public.teacher_classes t
       where t.user_id = auth.uid()
         and (t.class_id = (select s.class_id from public.students s where s.id = p_sid)
              or t.class_id in (select g.class_id from public.student_links l join public.students g on g.id::text = l.gid where l.kid = p_sid::text)
              or t.class_id in (select g.class_id from public.students g join public.classes gc on gc.id = g.class_id
                                 where coalesce(gc.grp, '') <> '' and public.yk_norm3(g.full_name) = (select public.yk_norm3(s2.full_name) from public.students s2 where s2.id = p_sid)))))
$$;
revoke all on function public.yk_coin_can(uuid) from public, anon;
grant execute on function public.yk_coin_can(uuid) to authenticated;

create or replace function public.coin_add(p_student uuid, p_code text, p_note text default null) returns bigint
language plpgsql security definer set search_path = public as $$
declare a numeric; nm text; new_id bigint; kid uuid;
begin
  kid := public.yk_coin_kid(p_student);
  if kid is null then raise exception 'Bu o''quvchining asosiy sinfdagi yozuvi topilmadi'; end if;
  if not (public.yk_coin_can(kid) or public.yk_coin_can(p_student)) then raise exception 'Bu o''quvchiga tanga qo''shish/ayirish huquqingiz yo''q' using errcode = '42501'; end if;
  select amount into a from public.coin_defs where code = p_code;
  if a is null then raise exception 'Sabab topilmadi'; end if;
  select p.full_name into nm from public.profiles p where p.id = auth.uid();
  insert into public.coin_events (student_id, code, amount, note, by_user, by_name)
  values (kid, p_code, a, nullif(btrim(p_note), ''), auth.uid(), coalesce(nm, 'Admin')) returning coin_events.id into new_id;
  return new_id;
end $$;
revoke all on function public.coin_add(uuid, text, text) from public, anon;
grant execute on function public.coin_add(uuid, text, text) to authenticated;

create or replace function public.coin_void(p_id bigint, p_reason text) returns void
language plpgsql security definer set search_path = public as $$
declare nm text;
begin
  if public.yk_role() is distinct from 'admin' then raise exception 'Faqat bosh admin' using errcode = '42501'; end if;
  select p.full_name into nm from public.profiles p where p.id = auth.uid();
  update public.coin_events set voided_at = now(), voided_by = coalesce(nm, 'Admin'), void_reason = nullif(btrim(p_reason), '')
   where id = p_id and voided_at is null;
end $$;
revoke all on function public.coin_void(bigint, text) from public, anon;
grant execute on function public.coin_void(bigint, text) to authenticated;

create or replace function public.coin_g(a numeric) returns numeric language sql immutable as $$
  select case when a is null or a <= 1 then 0::numeric when a <= 2 then (a - 1) when a <= 3 then 1 + (a - 2) * 1.5
              when a <= 4 then 2.5 + (a - 3) * 1.5 when a < 5 then 4 + (a - 4) else 5::numeric end
$$;
revoke all on function public.coin_g(numeric) from public, anon, authenticated;

create or replace function public.coin_days(p_from date, p_to date, p_sids uuid[] default null)
returns table (sid uuid, cid bigint, fname text, day date, kelish numeric, kitob numeric, odob numeric, mat numeric, eng numeric, tot numeric)
language sql stable security definer set search_path = public as $$
  with st as materialized (
    select s.id, s.class_id::bigint as cid, s.full_name::text as fname, public.yk_norm3(s.full_name) as nk, coalesce(c.grade, 0) as gr
      from public.students s join public.classes c on c.id = s.class_id
     where c.kind = 'sinf' and coalesce(c.grp, '') = '' and coalesce(c.subject, '') = ''
       and coalesce(btrim(s.full_name), '') <> '' and (p_sids is null or s.id = any(p_sids))),
  d as (select x.student_id, x.day, x.att, x.book, x.behavior from public.daily_scores x
         where x.day between p_from and p_to and x.student_id in (select id from st)),
  gs as (
    select s.id, public.yk_norm3(s.full_name) as nk, case when c.subject ~* '^matem' then 'm' else 'e' end as sj
      from public.students s join public.classes c on c.id = s.class_id
     where c.kind is distinct from 'rep' and coalesce(c.grp, '') <> '' and c.subject ~* '^(matem|ingliz|english)'
       and coalesce(btrim(s.full_name), '') <> ''),
  gk as (
    select gs.id as gid, gs.sj, l.kid::uuid as kid from gs join public.student_links l on l.gid = gs.id::text
    union
    select gs.id, gs.sj, st.id from gs join st on st.nk = gs.nk),
  g1 as (
    select gk.kid, x.day, gk.sj, x.hw, x.activity, x.behavior as ob
      from gk join public.daily_scores x on x.student_id = gk.gid
     where x.day between date_trunc('week', p_from)::date and p_to and gk.kid in (select id from st)),
  g2 as (
    select ss.student_id as kid, ss.day, case when ss.subject ~* '^matem' then 'm' else 'e' end as sj, ss.hw, ss.activity, null::int as ob
      from public.subject_scores ss
     where ss.day between date_trunc('week', p_from)::date and p_to and ss.subject ~* '^(matem|ingliz|english)' and ss.student_id in (select id from st)),
  sc0 as (
    select u.kid, u.day, u.sj, st.gr >= 5 as nw,
           max(case when st.gr >= 5
                    then (case when u.hw = 5 then 2 when u.hw = 1 then -1 else 0 end)
                       + (case when u.activity = 5 then 2 else 0 end)
                       + (case when u.ob >= 4 then 1 when u.ob <= 2 then -1 else 0 end)
                    else public.coin_g((select avg(v) from unnest(array[u.hw, u.activity]) v where v is not null)) end)::numeric as coin
      from (select * from g1 union all select * from g2) u join st on st.id = u.kid
     where case when st.gr >= 5 then (u.hw is not null or u.activity is not null or u.ob is not null) else (u.hw is not null or u.activity is not null) end
     group by u.kid, u.day, u.sj, st.gr),
  sc as (select sc0.*, row_number() over (partition by sc0.kid, sc0.sj, date_trunc('week', sc0.day) order by sc0.day) as rn from sc0),
  days as (select student_id as sid, day from d union select kid, day from sc where rn <= 3 and day >= p_from),
  calc as (
    select dd.sid, dd.day,
           case when d.att = 1 then 0.5 else 0 end as kelish,
           case when coalesce(d.book, 0) <= 0 then 0::numeric when d.book <= 5 then 1::numeric when d.book <= 8 then 1.5::numeric else 2::numeric end as kitob,
           least(2.5, coalesce(d.behavior, 0) * 0.25) as odob,
           coalesce((select max(case when sc.nw or d.behavior is null or d.behavior >= 8 then sc.coin else 0 end) from sc where sc.kid = dd.sid and sc.day = dd.day and sc.sj = 'm' and sc.rn <= 3), 0) as mat,
           coalesce((select max(case when sc.nw or d.behavior is null or d.behavior >= 8 then sc.coin else 0 end) from sc where sc.kid = dd.sid and sc.day = dd.day and sc.sj = 'e' and sc.rn <= 3), 0) as eng
      from days dd left join d on d.student_id = dd.sid and d.day = dd.day)
  select st.id, st.cid, st.fname, calc.day, calc.kelish, calc.kitob, calc.odob, calc.mat, calc.eng,
         least(10, calc.kelish + calc.kitob + calc.odob + calc.mat + calc.eng)
    from calc join st on st.id = calc.sid
$$;
revoke all on function public.coin_days(date, date, uuid[]) from public, anon, authenticated;

create or replace function public.coin_weeks(p_from date, p_to date, p_sids uuid[] default null)
returns table (sid uuid, week date, coin numeric)
language sql stable security definer set search_path = public as $$
  with t as (select (now() at time zone 'Asia/Tashkent')::date d),
  st as (
    select s.id from public.students s join public.classes c on c.id = s.class_id
     where c.kind = 'sinf' and coalesce(c.grp, '') = '' and coalesce(c.subject, '') = ''
       and coalesce(btrim(s.full_name), '') <> '' and (p_sids is null or s.id = any(p_sids))),
  w as (select generate_series(date_trunc('week', p_from)::date, p_to, interval '7 days')::date as ws)
  select st.id, w.ws,
         case when exists (select 1 from public.weekly_kindness wk where wk.student_id = st.id and wk.week_start = w.ws) then 2::numeric
              when w.ws + 6 < (select d from t) and w.ws >= date '2026-12-14'   -- −1 tanga tizimi boshlangan haftadan
                   and (exists (select 1 from public.student_private sp where sp.student_id = st.id and sp.claimed_by is not null)
                        or exists (select 1 from public.profiles p where p.student_id = st.id and p.role = 'parent')
                        or exists (select 1 from public.teacher_kid_links tk where tk.student_id = st.id)) then -1::numeric
              else 0::numeric end
    from st cross join w where w.ws >= date_trunc('week', p_from)::date and w.ws <= p_to
$$;
revoke all on function public.coin_weeks(date, date, uuid[]) from public, anon, authenticated;

create or replace function public.coin_totals(a date, b date, p_sids uuid[] default null)
returns table (sid uuid, class_id bigint, full_name text, days int, kelish numeric, kitob numeric, odob numeric, mat numeric, eng numeric, yax numeric, plus_ numeric, minus_ numeric, total numeric)
language sql stable security definer set search_path = public as $$
  with cd as (select * from public.coin_days(a, b, p_sids)),
  dsum as (select c.sid, max(c.cid) as cid, max(c.fname) as fname, count(*)::int as nd, sum(c.kelish) as k, sum(c.kitob) as kt, sum(c.odob) as od, sum(c.mat) as m, sum(c.eng) as e, sum(c.tot) as t from cd c group by c.sid),
  wk as (select w.sid, sum(w.coin) as y from public.coin_weeks(a, b, p_sids) w group by w.sid),
  ev as (select e.student_id as sid, coalesce(sum(e.amount) filter (where e.amount > 0), 0) as p, coalesce(sum(e.amount) filter (where e.amount < 0), 0) as mn
           from public.coin_events e where e.voided_at is null and e.day between a and b and (p_sids is null or e.student_id = any(p_sids)) group by e.student_id),
  st as (
    select s.id, s.class_id::bigint as cid, s.full_name::text as fname from public.students s join public.classes c on c.id = s.class_id
     where c.kind = 'sinf' and coalesce(c.grp, '') = '' and coalesce(c.subject, '') = '' and coalesce(btrim(s.full_name), '') <> ''
       and (p_sids is null or s.id = any(p_sids)))
  select st.id, st.cid, st.fname, coalesce(dsum.nd, 0), coalesce(dsum.k, 0), coalesce(dsum.kt, 0), coalesce(dsum.od, 0), coalesce(dsum.m, 0), coalesce(dsum.e, 0),
         coalesce(wk.y, 0), coalesce(ev.p, 0), coalesce(ev.mn, 0),
         coalesce(dsum.t, 0) + coalesce(wk.y, 0) + coalesce(ev.p, 0) + coalesce(ev.mn, 0)
    from st left join dsum on dsum.sid = st.id left join wk on wk.sid = st.id left join ev on ev.sid = st.id
   where dsum.sid is not null or wk.sid is not null or ev.sid is not null
$$;
revoke all on function public.coin_totals(date, date, uuid[]) from public, anon, authenticated;

drop function if exists public.coin_why(uuid, date, date);
create or replace function public.coin_why(p_kid uuid, p_from date, p_to date)
returns table (day date, subject text, ord int, amount numeric, txt text)
language sql stable security definer set search_path = public as $$
  with st as (select s.id, public.yk_norm3(s.full_name) as nk from public.students s join public.classes c on c.id = s.class_id
               where s.id = p_kid and coalesce(c.grade, 0) >= 5 and coalesce(c.grp, '') = ''),
  gs as (
    select s.id, public.yk_norm3(s.full_name) as nk, case when c.subject ~* '^matem' then 'm' else 'e' end as sj
      from public.students s join public.classes c on c.id = s.class_id
     where c.kind is distinct from 'rep' and coalesce(c.grp, '') <> '' and c.subject ~* '^(matem|ingliz|english)' and coalesce(btrim(s.full_name), '') <> ''),
  gk as (
    select gs.id as gid, gs.sj from gs join public.student_links l on l.gid = gs.id::text where l.kid::uuid in (select id from st)
    union
    select gs.id, gs.sj from gs join st on st.nk = gs.nk),
  u as (
    select x.day, gk.sj, x.hw, x.activity, x.behavior as ob from gk join public.daily_scores x on x.student_id = gk.gid where x.day between date_trunc('week', p_from)::date and p_to
    union all
    select ss.day, case when ss.subject ~* '^matem' then 'm' else 'e' end, ss.hw, ss.activity, null::int
      from public.subject_scores ss where ss.student_id in (select id from st) and ss.day between date_trunc('week', p_from)::date and p_to and ss.subject ~* '^(matem|ingliz|english)'),
  r as (select u.day, case when u.sj = 'm' then 'Matematika' else 'Ingliz tili' end as subj, max(u.hw) filter (where u.hw is not null) as hw,
               max(u.activity) as ac, max(u.ob) as ob from u group by u.day, u.sj),
  rk as (select r0.*, row_number() over (partition by r0.subj, date_trunc('week', r0.day) order by r0.day) as rn from r r0 where r0.hw is not null or r0.ac is not null or r0.ob is not null),
  rr as (select * from rk where rk.day between p_from and p_to and rk.rn <= 3)
  select r.day, r.subj, 1, case when r.hw = 5 then 2 when r.hw = 1 then -1 else 0 end::numeric,
         case when r.hw = 5 then 'Uyga vazifani to''liq bajarib 5 baho olgani uchun 2 tanga qo''shildi'
              when r.hw = 1 then 'Uyga vazifa bajarilmagani uchun 1 tanga ayrildi'
              else 'Uyga vazifa ' || r.hw || ' baho bo''lgani uchun tanga qo''shilmadi' end
    from rr r where r.hw is not null
  union all
  select r.day, r.subj, 2, case when r.ac = 5 then 2 else 0 end::numeric,
         case when r.ac = 5 then 'Darsdagi faolligi uchun 2 tanga qo''shildi' else 'Darsdagi faolligi belgilanmagani yoki yetarli bo''lmagani uchun tanga qo''shilmadi' end
    from rr r where r.hw is not null or r.ac is not null
  union all
  select r.day, r.subj, 3, case when r.ob >= 4 then 1 when r.ob <= 2 then -1 else 0 end::numeric,
         case when r.ob >= 4 then 'Odobi yaxshi bo''lgani uchun 1 tanga qo''shildi'
              when r.ob <= 2 then 'Odobi yomon bo''lgani uchun 1 tanga ayrildi'
              else 'Odobi o''rtacha bo''lgani uchun tanga qo''shilmadi' end
    from rr r where r.ob is not null
  union all
  select k.day, k.subj, 0, 0::numeric, 'Bu hafta ' || k.subj || ' bo''yicha 3 kun allaqachon hisoblangan — bugungi baho tangaga ta''sir qilmadi'
    from rk k where k.day between p_from and p_to and k.rn > 3
$$;
revoke all on function public.coin_why(uuid, date, date) from public, anon, authenticated;

create or replace function public.coin_month(p_month date)
returns table (sid text, class_id bigint, full_name text, days int, kelish numeric, kitob numeric, odob numeric, mat numeric, eng numeric, yax numeric, plus_ numeric, minus_ numeric, total numeric)
language plpgsql stable security definer set search_path = public as $$
declare a date; b date;
begin
  if not (public.yk_role() = 'admin' or coalesce(public.yk_admin2(), false) or coalesce(public.yk_obs(), false)) then raise exception 'Faqat admin, yordamchi admin yoki kuzatuvchi' using errcode = '42501'; end if;
  a := date_trunc('month', p_month)::date; b := (date_trunc('month', p_month) + interval '1 month - 1 day')::date;
  return query select t.sid::text, t.class_id, t.full_name, t.days, t.kelish, t.kitob, t.odob, t.mat, t.eng, t.yax, t.plus_, t.minus_, t.total from public.coin_totals(a, b, null) t;
end $$;
revoke all on function public.coin_month(date) from public, anon;
grant execute on function public.coin_month(date) to authenticated;

create or replace function public.coin_class(p_class bigint, p_month date)
returns table (student_id text, kid text, full_name text, total numeric, plus_ numeric, minus_ numeric)
language plpgsql stable security definer set search_path = public as $$
declare a date; b date;
begin
  if not (public.yk_role() = 'admin' or coalesce(public.yk_admin2(), false) or coalesce(public.yk_obs(), false)
          or exists (select 1 from public.teacher_classes t where t.user_id = auth.uid() and t.class_id = p_class)) then
    raise exception 'Bu sinf uchun ruxsat yo''q' using errcode = '42501'; end if;
  a := date_trunc('month', p_month)::date; b := (date_trunc('month', p_month) + interval '1 month - 1 day')::date;
  return query
  with m as (select s.id as rid, s.full_name::text as nm, s.slot as sl, public.yk_coin_kid(s.id) as kk from public.students s
              where s.class_id = p_class and coalesce(btrim(s.full_name), '') <> ''),
  t as (select * from public.coin_totals(a, b, (select array_agg(m2.kk) from m m2 where m2.kk is not null)))
  select m.rid::text, m.kk::text, m.nm, coalesce(t.total, 0), coalesce(t.plus_, 0), coalesce(t.minus_, 0)
    from m left join t on t.sid = m.kk order by m.sl;
end $$;
revoke all on function public.coin_class(bigint, date) from public, anon;
grant execute on function public.coin_class(bigint, date) to authenticated;

create or replace function public.coin_student(p_sid uuid, p_month date) returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare a date; b date; kid uuid;
begin
  kid := public.yk_coin_kid(p_sid);
  if kid is null then raise exception 'Asosiy sinfdagi yozuv topilmadi'; end if;
  if not (public.yk_coin_can(kid) or public.yk_coin_can(p_sid) or public.yk_is_my_kid(p_sid::text) or public.yk_is_my_kid(kid::text)
          or exists (select 1 from public.my_kids() k where k.id in (p_sid, kid)) or coalesce(public.yk_admin2(), false) or coalesce(public.yk_obs(), false)) then
    raise exception 'Ruxsat yo''q' using errcode = '42501'; end if;
  a := date_trunc('month', p_month)::date; b := (date_trunc('month', p_month) + interval '1 month - 1 day')::date;
  return jsonb_build_object(
    'kid', kid,
    'days', coalesce((select jsonb_agg(jsonb_build_object('day', c.day, 'kelish', c.kelish, 'kitob', round(c.kitob, 2), 'odob', round(c.odob, 2), 'mat', round(c.mat, 2), 'eng', round(c.eng, 2), 'tot', round(c.tot, 2)) order by c.day desc)
                        from public.coin_days(a, b, array[kid]) c), '[]'::jsonb),
    'weeks', coalesce((select jsonb_agg(jsonb_build_object('week', w.week, 'coin', w.coin) order by w.week desc) from public.coin_weeks(a, b, array[kid]) w where w.coin <> 0), '[]'::jsonb),
    'events', coalesce((select jsonb_agg(jsonb_build_object('id', e.id, 'day', e.day, 'code', e.code, 'label', d.label, 'amount', e.amount, 'note', e.note, 'by', e.by_name, 'at', e.created_at, 'voided', e.voided_at is not null, 'void_reason', e.void_reason) order by e.created_at desc)
                          from public.coin_events e join public.coin_defs d on d.code = e.code where e.student_id = kid and e.day between a and b), '[]'::jsonb),
    'why', coalesce((select jsonb_agg(jsonb_build_object('day', w.day, 'subject', w.subject, 'amount', w.amount, 'txt', w.txt) order by w.day desc, w.subject, w.ord) from public.coin_why(kid, a, b) w), '[]'::jsonb),
    'total', (select coalesce(sum(t.total), 0) from public.coin_totals(a, b, array[kid]) t));
end $$;
revoke all on function public.coin_student(uuid, date) from public, anon;
grant execute on function public.coin_student(uuid, date) to authenticated;

notify pgrst, 'reload schema';

-- Natija
select 'Tanga tizimi tayyor' as natija,
       count(*) as "Shu oy tanga olgan o'quvchilar",
       coalesce(round(max(t.total), 1), 0) as "Eng ko'p tanga",
       (select count(*) from public.coin_defs) as "＋/− sabablari"
  from public.coin_totals(date_trunc('month', (now() at time zone 'Asia/Tashkent'))::date, (now() at time zone 'Asia/Tashkent')::date, null) t;


-- =====================================================================================
-- yurt/sql/29-fan-hisobot.sql
-- =====================================================================================
-- Yurt School · 29: Matematika va Ingliz tili ustozlari — kunlik baholash hisoboti (Yuksalishdagidek, aynan bir xil).
--   1) fan_hisobot(kun): qaysi ustoz, qaysi sinf/guruhda — «Baholagan», «Qisman baholagan» yoki «Baholamagan»
--      (faqat shu kuni dars bo'lgan sinflar).
--   2) Har kuni soat 20:00 (Toshkent) da BOSH ADMINGA telefon bildirishnomasi (dushanba–shanba).
--   3) Admin profilida yangi bo'lim: «Matematika va Ingliz tili hisoboti» (istalgan kunni ko'rish va PDF).
--   Dars bo'lgan kun — O'qituvchilar bo'limidagi «Dars kunlari» bo'yicha (kunlar kiritilmagan guruhda — o'sha kuni biror baho bor bo'lsa).
-- Bildirishnoma kelishi uchun bosh admin shu bo'limdagi «Bildirishnomani yoqish» tugmasini bir marta bosgan bo'lishi kerak.
-- Supabase → SQL Editor: Ctrl+A, Delete → to'liq nusxalab qo'ying → Run. Avval 07 va 16 ishga tushgan bo'lsin. Qayta ishga tushirish xavfsiz.

create or replace function public.yk_fan_rows(p_day date)
returns table (teacher text, class_name text, subject text, n int, done int, status text)
language sql stable security definer set search_path = public as $$
  select g.teacher, g.class_name, coalesce(nullif(btrim(g.subject), ''), c.subject)::text as subject, g.n, g.done,
         case when g.n > 0 and g.done >= g.n then 'Baholagan' when g.done = 0 then 'Baholamagan' else 'Qisman baholagan' end
    from public.yk_gaps_all(p_day) g join public.classes c on c.id = g.class_id
   where g.role is distinct from 'rahbar' and g.n > 0
     and coalesce(nullif(btrim(g.subject), ''), c.subject, '') ~* '^(matem|ingliz|english)'
   order by (case when g.done >= g.n then 2 when g.done = 0 then 0 else 1 end), g.teacher, g.class_name
$$;
revoke all on function public.yk_fan_rows(date) from public, anon, authenticated;

-- Admin: istalgan kun uchun hisobot
create or replace function public.fan_hisobot(p_day date default null)
returns table (teacher text, class_name text, subject text, n int, done int, status text)
language plpgsql stable security definer set search_path = public as $$
begin
  if not (public.yk_role() = 'admin' or coalesce(public.yk_admin2(), false)) then raise exception 'Faqat admin' using errcode = '42501'; end if;
  return query select * from public.yk_fan_rows(coalesce(p_day, (now() at time zone 'Asia/Tashkent')::date));
end $$;
revoke all on function public.fan_hisobot(date) from public, anon;
grant execute on function public.fan_hisobot(date) to authenticated;

-- Har kuni 20:00: bosh adminga qisqa hisobot (bildirishnoma)
create or replace function public.yk_fan_push() returns int
language plpgsql security definer set search_path = public as $$
declare t date := (now() at time zone 'Asia/Tashkent')::date; tot int; ok int; bad text; nb int; n int;
begin
  if extract(isodow from t) = 7 then return 0; end if;
  select count(*), count(*) filter (where status = 'Baholagan') into tot, ok from public.yk_fan_rows(t);
  if tot = 0 then return 0; end if;
  select count(*) into nb from public.yk_fan_rows(t) where status <> 'Baholagan';
  select string_agg(x.teacher || ' (' || x.class_name || ', ' || x.status || ')', '; ') into bad
    from (select * from public.yk_fan_rows(t) where status <> 'Baholagan' limit 12) x;
  insert into public.push_queue (user_id, kind, student_id, title, body, day)
  select p.id, 'tk', 'fan:' || t, '📋 Matematika va Ingliz tili — kunlik hisobot',
         'Dars bo''lgan ' || tot || ' ta sinfdan baholangan: ' || ok || ', baholanmagan: ' || nb || '.'
         || case when nb > 0 then ' ' || bad || case when nb > 12 then ' … va yana ' || (nb - 12) || ' ta (to''liq ro''yxat — platformada).' else '.' end else ' Hammasi baholangan ✅' end, t
    from public.profiles p
   where p.role = 'admin' and exists (select 1 from public.push_subs s where s.user_id = p.id)
  on conflict do nothing;
  get diagnostics n = row_count;
  return n;
end $$;
revoke all on function public.yk_fan_push() from public, anon, authenticated;

-- Jadval: har kuni 20:00 Toshkent = 15:00 UTC, dushanba–shanba
do $$ begin perform cron.unschedule('yk-fan-hisobot'); exception when others then null; end $$;
do $$ begin
  perform cron.schedule('yk-fan-hisobot', '0 15 * * 1-6', 'select public.yk_fan_push()');
exception when others then raise notice 'pg_cron topilmadi — jadval qo''yilmadi: %', sqlerrm;
end $$;

notify pgrst, 'reload schema';
select 'Matematika va Ingliz tili hisoboti tayyor' as natija,
       (select count(*) from public.yk_fan_rows((now() at time zone 'Asia/Tashkent')::date)) as bugungi_qatorlar,
       (select schedule from cron.job where jobname = 'yk-fan-hisobot') as "jadval (UTC, 20:00 Toshkent)";


-- =====================================================================================
-- yurt/sql/30-qatiy-rejim.sql
-- =====================================================================================
-- Yurt School · 30: QAT'IY REJIM — baho qo'ymagan o'qituvchilar ro'yxati NOLDAN boshlanadi (Yuksalishdagidek, 109).
--   Boshlanish sanasidan oldingi kunlar uchun hech kim «baho qo'ymagan» deb hisoblanmaydi:
--   «Baho qo'yilmaganlar», O'qituvchilar reytingi (kech/qoldirilgan kunlar), 15:00 eslatmalari va
--   «Matematika va Ingliz tili hisoboti» (20:00) faqat boshlanish sanasidan boshlab hisoblaydi. Eski baholar O'CHMAYDI.
--   Boshlanish sanasi: shu faylni BIRINCHI marta ishga tushirgan kun (Toshkent vaqti bilan). Qayta ishga tushirish sanani o'zgartirmaydi.
--   Boshqa sana kerak bo'lsa — eng pastdagi izohdagi qatorni ishlating.
-- Supabase → SQL Editor: Ctrl+A, Delete → to'liq nusxalab qo'ying → Run. Avval 16 ishga tushgan bo'lsin. Qayta ishga tushirish xavfsiz.

create table if not exists public.app_cfg (key text primary key, d date, updated_at timestamptz not null default now());
alter table public.app_cfg enable row level security;
revoke all on public.app_cfg from public, anon, authenticated;
insert into public.app_cfg (key, d) values ('strict_from', (now() at time zone 'Asia/Tashkent')::date) on conflict (key) do nothing;

create or replace function public.yk_strict_from() returns date
language sql stable security definer set search_path = public as $$
  select coalesce((select d from public.app_cfg where key = 'strict_from'), date '2000-01-01')
$$;
revoke all on function public.yk_strict_from() from public, anon, authenticated;

create or replace function public.yk_gaps_all(p_day date)
returns table (user_id uuid, teacher text, phone text, class_id bigint, class_name text, role text, subject text,
               sched boolean, n int, done int, missing text[], missing_ids text[])
language plpgsql stable security definer set search_path = public as $$
#variable_conflict use_column
declare dw int := extract(isodow from p_day)::int;
begin
  if p_day < public.yk_strict_from() then return; end if;
  return query
  with tc as (
    select t.user_id, t.class_id::bigint as cid, coalesce(t.role, 'fan')::text as role, t.subject::text as subject, t.days,
           c.name::text as cname, c.kind = 'rep' as rep, (c.kind is distinct from 'rep' and coalesce(c.grp, '') = '') as is_main
      from public.teacher_classes t join public.classes c on c.id = t.class_id),
  st as (select s.id, s.class_id::bigint as class_id, s.full_name::text as full_name, s.slot
           from public.students s where coalesce(btrim(s.full_name), '') <> ''),
  has_rows as (  -- guruhda shu kuni biror baho bormi (jadval kiritilmagan guruhlar uchun)
    select distinct s.class_id::bigint as cid from public.daily_scores d join public.students s on s.id = d.student_id where d.day = p_day
    union
    select distinct s.class_id::bigint from public.rep_daily r join public.students s on s.id = r.student_id where r.day = p_day),
  act as (  -- shu kuni dars/vazifa bo'lgan biriktirishlar
    select tc.* from tc
     where (tc.is_main and tc.role = 'rahbar' and dw <= 5)
        or (tc.is_main and tc.role <> 'rahbar' and tc.days is not null and dw = any(tc.days))
        or (not tc.is_main and tc.days is not null and dw = any(tc.days))
        or (not tc.is_main and tc.days is null and tc.cid in (select cid from has_rows))),
  chk as (
    select a.user_id, a.cid, st.id::text as sid, st.full_name, st.slot,
           case when a.is_main and a.role <> 'rahbar' then
                  exists (select 1 from public.subject_scores ss where ss.student_id = st.id and ss.day = p_day and ss.teacher_id = a.user_id
                                and ss.att is not null and (ss.att = 0 or ss.grade is not null))
                when a.rep then exists (select 1 from public.rep_daily r where r.student_id = st.id and r.day = p_day and r.done_at is not null)
                else exists (select 1 from public.daily_scores d where d.student_id = st.id and d.day = p_day and d.done_at is not null) end as ok
      from act a join st on st.class_id = a.cid)
  select a.user_id, p.full_name::text, p.phone::text, a.cid, a.cname, a.role, a.subject, a.days is not null,
         (select count(*) from chk where chk.user_id = a.user_id and chk.cid = a.cid)::int,
         (select count(*) from chk where chk.user_id = a.user_id and chk.cid = a.cid and chk.ok)::int,
         coalesce((select array_agg(chk.full_name order by chk.slot) from chk where chk.user_id = a.user_id and chk.cid = a.cid and not chk.ok), '{}'::text[]),
         coalesce((select array_agg(chk.sid order by chk.slot) from chk where chk.user_id = a.user_id and chk.cid = a.cid and not chk.ok), '{}'::text[])
    from act a join public.profiles p on p.id = a.user_id
   order by p.full_name, a.cname;
end $$;

create or replace function public.grade_gaps(p_from date, p_to date)
returns table (class_id bigint, class_name text, day date, n int, done int, missing text[], teachers text)
language plpgsql stable security definer set search_path = public as $$
#variable_conflict use_column
begin
  if not (public.yk_role() = 'admin' or coalesce(public.yk_admin2(), false)) then
    raise exception 'Faqat admin' using errcode = '42501';
  end if;
  p_to := least(p_to, (now() at time zone 'Asia/Tashkent')::date);
  p_from := greatest(p_from, public.yk_strict_from());
  if p_to < p_from then return; end if;
  return query
  with cls as (
    select c.id::bigint as id, c.name::text as name, c.kind = 'rep' as rep,
           (c.kind is distinct from 'rep' and coalesce(c.grp, '') = '') as is_main
      from public.classes c),
  st as (select s.id, s.class_id::bigint as class_id, s.full_name::text as full_name, s.slot
           from public.students s where coalesce(btrim(s.full_name), '') <> ''),
  sd as (
    select distinct ds.day from public.daily_scores ds
      join public.students s on s.id = ds.student_id join cls c on c.id = s.class_id and c.is_main
     where ds.day between p_from and p_to and extract(isodow from ds.day) <= 5),
  cday as (
    select c.id as cid, sd.day from cls c join sd on c.is_main
    union
    select s.class_id::bigint, ds.day from public.daily_scores ds join public.students s on s.id = ds.student_id
      join cls c on c.id = s.class_id and not c.is_main and not c.rep
     where ds.day between p_from and p_to
    union
    select s.class_id::bigint, r.day from public.rep_daily r join public.students s on s.id = r.student_id
     where r.day between p_from and p_to),
  rws as (
    select student_id, day, done_at from public.daily_scores where day between p_from and p_to
    union all
    select student_id, day, done_at from public.rep_daily where day between p_from and p_to),
  g as (
    select cd.cid, cd.day, count(st.id)::int as n,
           (count(st.id) filter (where r.done_at is not null))::int as done,
           array_agg(st.full_name order by st.slot) filter (where r.done_at is null) as missing
      from cday cd join st on st.class_id = cd.cid
      left join rws r on r.student_id = st.id and r.day = cd.day
     group by cd.cid, cd.day)
  select g.cid, c.name, g.day, g.n, g.done, coalesce(g.missing, '{}'::text[]),
         (select string_agg(p.full_name::text || case when t.role = 'rahbar' then ' (sinf rahbari)' else '' end, ', '
                            order by t.role = 'rahbar' desc, p.full_name)
            from public.teacher_classes t join public.profiles p on p.id = t.user_id
           where t.class_id = g.cid and (not c.is_main or t.role = 'rahbar'))::text
    from g join cls c on c.id = g.cid
   order by g.day desc, (g.n - g.done) desc, c.name;
end $$;

create or replace function public.teacher_gaps(p_day date)
returns table (user_id uuid, teacher text, phone text, class_id bigint, class_name text, role text, subject text,
               sched boolean, n int, done int, missing text[])
language plpgsql stable security definer set search_path = public as $$
#variable_conflict use_column
declare dw int := extract(isodow from p_day)::int;
begin
  if not (public.yk_role() = 'admin' or coalesce(public.yk_admin2(), false)) then
    raise exception 'Faqat admin' using errcode = '42501';
  end if;
  if p_day > (now() at time zone 'Asia/Tashkent')::date or p_day < public.yk_strict_from() then return; end if;
  return query
  with tc as (
    select t.user_id, t.class_id::bigint as cid, coalesce(t.role, 'fan')::text as role, t.subject::text as subject, t.days,
           c.name::text as cname, c.kind = 'rep' as rep, (c.kind is distinct from 'rep' and coalesce(c.grp, '') = '') as is_main
      from public.teacher_classes t join public.classes c on c.id = t.class_id),
  st as (select s.id, s.class_id::bigint as class_id, s.full_name::text as full_name, s.slot
           from public.students s where coalesce(btrim(s.full_name), '') <> ''),
  has_rows as (  -- guruhda shu kuni biror baho bormi (jadval kiritilmagan guruhlar uchun)
    select distinct s.class_id::bigint as cid from public.daily_scores d join public.students s on s.id = d.student_id where d.day = p_day
    union
    select distinct s.class_id::bigint from public.rep_daily r join public.students s on s.id = r.student_id where r.day = p_day),
  act as (  -- shu kuni dars/vazifa bo'lgan biriktirishlar
    select tc.* from tc
     where (tc.is_main and tc.role = 'rahbar' and dw <= 5)
        or (tc.is_main and tc.role <> 'rahbar' and tc.days is not null and dw = any(tc.days))
        or (not tc.is_main and tc.days is not null and dw = any(tc.days))
        or (not tc.is_main and tc.days is null and tc.cid in (select cid from has_rows))),
  chk as (
    select a.user_id, a.cid, st.full_name, st.slot,
           case when a.is_main and a.role <> 'rahbar' then
                  exists (select 1 from public.subject_scores ss where ss.student_id = st.id and ss.day = p_day and ss.teacher_id = a.user_id
                                and ss.att is not null and (ss.att = 0 or ss.grade is not null))
                when a.rep then exists (select 1 from public.rep_daily r where r.student_id = st.id and r.day = p_day and r.done_at is not null)
                else exists (select 1 from public.daily_scores d where d.student_id = st.id and d.day = p_day and d.done_at is not null) end as ok
      from act a join st on st.class_id = a.cid)
  select a.user_id, p.full_name::text, p.phone::text, a.cid, a.cname, a.role, a.subject, a.days is not null,
         (select count(*) from chk where chk.user_id = a.user_id and chk.cid = a.cid)::int,
         (select count(*) from chk where chk.user_id = a.user_id and chk.cid = a.cid and chk.ok)::int,
         coalesce((select array_agg(chk.full_name order by chk.slot) from chk where chk.user_id = a.user_id and chk.cid = a.cid and not chk.ok), '{}'::text[])
    from act a join public.profiles p on p.id = a.user_id
   order by p.full_name, a.cname;
end $$;

create or replace function public.teacher_rating(p_from date, p_to date)
returns table (user_id uuid, full_name text, phone text, classes text, class_days int, on_time int, late int, missed int, score int)
language sql stable security definer set search_path = public as $$
with nowt as (select (now() at time zone 'Asia/Tashkent') t),
cut as (  -- bugungi kun faqat 21:00 dan keyin hisoblanadi
  select case when (select t from nowt)::time >= time '21:00' then (select t from nowt)::date
              else (select t from nowt)::date - 1 end as last_day
),
cls as (
  select c.id, c.name, (c.kind is distinct from 'rep' and coalesce(c.grp, '') = '') as is_main from public.classes c
),
st as (select s.id, s.class_id from public.students s where coalesce(btrim(s.full_name), '') <> ''),
sd as (  -- maktab ish kunlari: asosiy sinflarning birortasida baho bor kunlar
  select distinct ds.day from public.daily_scores ds
    join public.students s on s.id = ds.student_id join cls c on c.id = s.class_id and c.is_main
   where ds.day between greatest(p_from, public.yk_strict_from()) and least(p_to, (select last_day from cut))
),
cday as (
  select c.id as class_id, sd.day from cls c join sd on c.is_main
  union
  select s.class_id, ds.day from public.daily_scores ds join public.students s on s.id = ds.student_id
    join cls c on c.id = s.class_id and not c.is_main
   where ds.day between greatest(p_from, public.yk_strict_from()) and least(p_to, (select last_day from cut))
  union
  select s.class_id, r.day from public.rep_daily r join public.students s on s.id = r.student_id
   where r.day between greatest(p_from, public.yk_strict_from()) and least(p_to, (select last_day from cut))
),
rws as (
  select student_id, day, done_at from public.daily_scores where day between greatest(p_from, public.yk_strict_from()) and p_to
  union all
  select student_id, day, done_at from public.rep_daily where day between greatest(p_from, public.yk_strict_from()) and p_to
),
cstat as (
  select cd.class_id, cd.day, count(st.id) as n,
         count(r.student_id) filter (where r.done_at is not null) as done,
         count(r.student_id) filter (where r.done_at <= ((cd.day + time '21:00') at time zone 'Asia/Tashkent')) as ok
    from cday cd join st on st.class_id = cd.class_id
    left join rws r on r.student_id = st.id and r.day = cd.day
   group by cd.class_id, cd.day
),
tc as (
  select t.user_id, t.class_id from public.teacher_classes t
   where public.yk_role() = 'admin' or public.yk_admin2() or t.user_id = auth.uid()
)
select p.id, p.full_name, p.phone,
       (select string_agg(c.name, ', ' order by c.name) from tc t2 join public.classes c on c.id = t2.class_id where t2.user_id = p.id),
       count(cs.class_id)::int,
       (count(cs.class_id) filter (where cs.ok = cs.n))::int,
       (count(cs.class_id) filter (where cs.done = cs.n and cs.ok < cs.n))::int,
       (count(cs.class_id) filter (where cs.done < cs.n))::int,
       greatest(0, 100 - 2 * (count(cs.class_id) filter (where cs.done = cs.n and cs.ok < cs.n))
                       - 5 * (count(cs.class_id) filter (where cs.done < cs.n)))::int
  from public.profiles p
  join (select distinct user_id from tc) u on u.user_id = p.id
  left join tc on tc.user_id = p.id
  left join cstat cs on cs.class_id = tc.class_id
 group by p.id, p.full_name, p.phone
 order by 9 desc, 6 desc, 2
$$;

revoke all on function public.yk_gaps_all(date) from public, anon, authenticated;
revoke all on function public.grade_gaps(date, date) from public, anon;
grant execute on function public.grade_gaps(date, date) to authenticated;
revoke all on function public.teacher_gaps(date) from public, anon;
grant execute on function public.teacher_gaps(date) to authenticated;

notify pgrst, 'reload schema';
select 'Tayyor — qat''iy rejim boshlandi, ro''yxat noldan' as natija,
       to_char(public.yk_strict_from(), 'DD.MM.YYYY') as "boshlanish sanasi";

-- Boshqa sanadan boshlash kerak bo'lsa (masalan, 20-dekabrdan), faqat shu qatorni alohida ishga tushiring:
-- update public.app_cfg set d = date '2026-12-20', updated_at = now() where key = 'strict_from';


-- =====================================================================================
-- yurt/sql/31-uzoq-kelmaganlar.sql
-- =====================================================================================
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


-- =====================================================================================
-- yurt/sql/32-mas-ul-xodim.sql
-- =====================================================================================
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


-- =====================================================================================
-- yurt/sql/33-qongiroq-hisobot.sql
-- =====================================================================================
-- Yurt School · 33: Qo'ng'iroq natijalari hisoboti (kunlik / haftalik, sabablar bilan PDF) — Yuksalishdagidek.
--   abs_report(dan, gacha): shu oraliqdagi barcha qo'ng'iroqlar — sinf, o'quvchi, telefon, xodim, natija, sabab (izoh)
--   va qo'ng'iroq qilingan paytda o'quvchi necha kundan beri kelmayotgani.
--   Ko'rish: bosh admin, yordamchi admin, kuzatuvchi va davomat mas'uli.
-- Supabase → SQL Editor: Ctrl+A, Delete → to'liq nusxalab qo'ying → Run. Avval 31 ishga tushgan bo'lsin. Qayta ishga tushirish xavfsiz.

create or replace function public.abs_report(p_from date, p_to date)
returns table (called_at timestamptz, class_name text, full_name text, phone text, by_name text, result text, note text, days_absent int)
language plpgsql stable security definer set search_path = public as $$
begin
  if not public.yk_abs_read() then raise exception 'Ruxsat yo''q' using errcode = '42501'; end if;
  if p_from is null or p_to is null or p_to < p_from or p_to - p_from > 62 then raise exception 'Sana oralig''i noto''g''ri (eng ko''pi 2 oy)'; end if;
  return query
  select c.called_at, cl.name::text, s.full_name::text, coalesce(nullif(btrim(sp.parent_phone), ''), '')::text,
         coalesce(p.full_name, '')::text, c.result::text, c.note::text,
         (select count(*) from public.daily_scores d
           where d.student_id = c.student_id and d.att = 0
             and d.day <= (c.called_at at time zone 'Asia/Tashkent')::date
             and d.day > coalesce((select max(d2.day) from public.daily_scores d2
                                    where d2.student_id = c.student_id and d2.att = 1
                                      and d2.day <= (c.called_at at time zone 'Asia/Tashkent')::date), date '2000-01-01'))::int
    from public.absence_calls c
    join public.students s on s.id = c.student_id
    join public.classes cl on cl.id = s.class_id
    left join public.student_private sp on sp.student_id = c.student_id
    left join public.profiles p on p.id = c.called_by
   where (c.called_at at time zone 'Asia/Tashkent')::date between p_from and p_to
   order by c.called_at;
end $$;
revoke all on function public.abs_report(date, date) from public, anon;
grant execute on function public.abs_report(date, date) to authenticated;

notify pgrst, 'reload schema';
select 'Qo''ng''iroq hisoboti tayyor' as natija, (select count(*) from public.absence_calls) as "jami qo'ng'iroqlar";


-- =====================================================================================
-- yurt/sql/34-login-parol-koordinator.sql
-- =====================================================================================
-- Yurt School · 34: Koordinatorlar (sinf rahbarlari) o'quvchi oilasining login parolini tiklab beradi.
--   * pw_roster()   — koordinatorning sinflari: har bir o'quvchi, ota-ona telefoni (login), akkaunt holati, oxirgi kirish, kod holati.
--   * pw_issue_code — kod berish (24 soat, bir marta ko'rinadi). Yangi: kuniga limit, har bir berilgan kod JURNALGA yoziladi.
--   * pw_revoke     — berilgan kodni bekor qilish (adashib berilsa yoki telefon begonaga tushsa).
--   * pw_reset      — ota-ona kod bilan o'zi yangi parol qo'yadi (parolni hech kim bilmaydi). Natija jurnalga yoziladi.
--   * pw_log_list   — jurnal: kim, kimga, qachon kod bergan, parol tiklandimi. Bosh admin hammasini, koordinator o'zinikini ko'radi.
-- Parol hech qachon ochiq ko'rinmaydi: faqat 6 xonali bir martalik kod; kod bcrypt bilan saqlanadi.
-- Supabase → SQL Editor: Ctrl+A, Delete → to'liq nusxalab qo'ying → Run. Avval 19 ishga tushgan bo'lsin. Qayta ishga tushirish xavfsiz.

create extension if not exists pgcrypto with schema extensions;

-- ---------- Huquq: sinf bo'yicha ----------
-- Bosh admin / «parol» ruxsati bor xodim — hamma sinf; koordinator (sinf rahbari) — faqat o'z sinfi
create or replace function public.yk_pw_class(p_class bigint) returns boolean
language sql stable security definer set search_path = public as $$
  select coalesce(public.yk_perm('parol'), false)
      or exists (select 1 from public.teacher_classes t where t.user_id = auth.uid() and t.class_id = p_class and t.role = 'rahbar')
      or (exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'teacher' and p.class_id = p_class)
          and not exists (select 1 from public.teacher_classes t where t.user_id = auth.uid() and t.class_id = p_class))
$$;
revoke all on function public.yk_pw_class(bigint) from public, anon;
grant execute on function public.yk_pw_class(bigint) to authenticated;

create or replace function public.yk_pw_can(p_phone text) returns boolean
language sql stable security definer set search_path = public as $$
  select coalesce(public.yk_perm('parol'), false) or exists (
    select 1 from public.student_private sp join public.students s on s.id = sp.student_id
     where public.norm_phone(sp.parent_phone) = public.norm_phone(p_phone) and public.yk_pw_class(s.class_id))
$$;
revoke all on function public.yk_pw_can(text) from public, anon, authenticated;

-- ---------- Jurnal ----------
create table if not exists public.pw_log (
  id bigint generated by default as identity primary key,
  at timestamptz not null default now(),
  phone text not null,
  kids text,
  action text not null check (action in ('kod', 'bekor', 'tiklandi')),
  by_id uuid,
  by_name text
);
create index if not exists pw_log_at_idx on public.pw_log (at desc);
create index if not exists pw_log_phone_idx on public.pw_log (phone, at desc);
alter table public.pw_log enable row level security;
revoke all on public.pw_log from anon, authenticated;

create or replace function public.yk_pw_kids(p_phone text) returns text
language sql stable security definer set search_path = public as $$
  select string_agg(s.full_name || ' (' || c.name || ')', ', ' order by c.id, s.slot)
    from public.student_private sp join public.students s on s.id = sp.student_id join public.classes c on c.id = s.class_id
   where public.norm_phone(sp.parent_phone) = public.norm_phone(p_phone) and btrim(s.full_name) <> ''
     and coalesce(c.grp, '') = '' and c.kind is distinct from 'rep'
$$;
revoke all on function public.yk_pw_kids(text) from public, anon, authenticated;

-- ---------- Koordinator ro'yxati ----------
-- holat: nophone (telefon yozilmagan) | noacc (ota-ona hali ro'yxatdan o'tmagan) | kod (kod berilgan, kutilmoqda)
--        | sorov (ota-ona kod so'ragan) | ok (akkaunt bor)
drop function if exists public.pw_roster();
create or replace function public.pw_roster()
returns table (class_id int, class_name text, student_id uuid, full_name text, phone text, state text,
               last_sign_in timestamptz, issued_at timestamptz, issued_name text, expires_at timestamptz,
               requested_at timestamptz, req_n int, last_reset timestamptz)
language sql stable security definer set search_path = public, auth as $$
  select s.class_id, c.name, s.id, s.full_name, public.norm_phone(sp.parent_phone),
         case
           when length(coalesce(public.norm_phone(sp.parent_phone), '')) <> 9 then 'nophone'
           when pr.id is null then 'noacc'
           when r.code_hash is not null and r.expires_at > now() and r.tries < 5 then 'kod'
           when r.requested_at is not null and r.done_at is null and r.requested_at > now() - interval '14 days' then 'sorov'
           else 'ok' end,
         u.last_sign_in_at,
         case when r.code_hash is not null and r.expires_at > now() and r.tries < 5 then r.issued_at end,
         case when r.code_hash is not null and r.expires_at > now() and r.tries < 5 then r.issued_name end,
         case when r.code_hash is not null and r.expires_at > now() and r.tries < 5 then r.expires_at end,
         case when r.done_at is null then r.requested_at end, case when r.done_at is null then r.req_n end,
         (select max(l.at) from public.pw_log l where l.phone = public.norm_phone(sp.parent_phone) and l.action = 'tiklandi')
    from public.students s
    join public.classes c on c.id = s.class_id and coalesce(c.grp, '') = '' and c.kind is distinct from 'rep'
    left join public.student_private sp on sp.student_id = s.id
    left join lateral (select public.yk_parent_uid(sp.parent_phone) as uid) a on true
    left join public.profiles pr on pr.id = a.uid
    left join auth.users u on u.id = pr.id
    left join public.parent_pw_reset r on r.phone = public.norm_phone(sp.parent_phone)
   where btrim(s.full_name) <> '' and public.yk_pw_class(s.class_id)
   order by c.id, s.slot
$$;
revoke all on function public.pw_roster() from public, anon;
grant execute on function public.pw_roster() to authenticated;

-- ---------- Kod berish (limit + jurnal) ----------
create or replace function public.pw_issue_code(p_phone text)
returns table (code text, kids text, expires_at timestamptz)
language plpgsql security definer set search_path = public as $$
#variable_conflict use_column
declare ph text := public.norm_phone(p_phone); uid uuid; c text; nm text; kd text;
begin
  if length(coalesce(ph, '')) <> 9 then raise exception 'Telefon raqam noto''g''ri (9 ta raqam)'; end if;
  if not public.yk_pw_can(ph) then raise exception 'Bu ota-onaga kod berishga ruxsatingiz yo''q' using errcode = '42501'; end if;
  uid := public.yk_parent_uid(ph);
  if uid is null then raise exception 'Bu raqam bilan ota-ona hali ro''yxatdan o''tmagan — unga «Ro''yxatdan o''tish» ni ayting'; end if;
  -- Suiiste'molga qarshi: bir raqamga kuniga 5 tadan ko'p emas; koordinator kuniga 60 tadan ko'p emas (bosh admin cheklanmaydi)
  if (select count(*) from public.pw_log l where l.phone = ph and l.action = 'kod' and l.at > now() - interval '24 hours') >= 5 then
    raise exception 'Bu raqamga bugun 5 ta kod berilgan. Ertaga urinib ko''ring yoki bosh admin bilan bog''laning'; end if;
  if public.yk_role() <> 'admin' and (select count(*) from public.pw_log l where l.by_id = auth.uid() and l.action = 'kod' and l.at > now() - interval '24 hours') >= 60 then
    raise exception 'Kunlik limit (60 ta kod) tugadi'; end if;
  c := lpad(((('x' || encode(extensions.gen_random_bytes(4), 'hex'))::bit(32)::bigint) % 1000000)::text, 6, '0');
  select full_name into nm from public.profiles where id = auth.uid();
  kd := public.yk_pw_kids(ph);
  insert into public.parent_pw_reset as r (phone, user_id, code_hash, expires_at, tries, issued_by, issued_name, issued_at, done_at)
  values (ph, uid, extensions.crypt(c, extensions.gen_salt('bf')), now() + interval '24 hours', 0, auth.uid(), nm, now(), now())
  on conflict (phone) do update set user_id = excluded.user_id, code_hash = excluded.code_hash, expires_at = excluded.expires_at,
    tries = 0, issued_by = excluded.issued_by, issued_name = excluded.issued_name, issued_at = now(), done_at = now();
  insert into public.pw_log (phone, kids, action, by_id, by_name) values (ph, kd, 'kod', auth.uid(), nm);
  return query select c, kd, now() + interval '24 hours';
end $$;
revoke all on function public.pw_issue_code(text) from public, anon;
grant execute on function public.pw_issue_code(text) to authenticated;

-- ---------- Kodni bekor qilish ----------
create or replace function public.pw_revoke(p_phone text) returns text
language plpgsql security definer set search_path = public as $$
declare ph text := public.norm_phone(p_phone); nm text;
begin
  if length(coalesce(ph, '')) <> 9 or not public.yk_pw_can(ph) then raise exception 'Ruxsat yo''q' using errcode = '42501'; end if;
  update public.parent_pw_reset set code_hash = null, tries = 0 where phone = ph and code_hash is not null;
  if not found then return 'none'; end if;
  select full_name into nm from public.profiles where id = auth.uid();
  insert into public.pw_log (phone, kids, action, by_id, by_name) values (ph, public.yk_pw_kids(ph), 'bekor', auth.uid(), nm);
  return 'ok';
end $$;
revoke all on function public.pw_revoke(text) from public, anon;
grant execute on function public.pw_revoke(text) to authenticated;

-- ---------- Ota-ona yangi parol qo'yadi (jurnalga yoziladi) ----------
create or replace function public.pw_reset(p_phone text, p_code text, p_pw text) returns text
language plpgsql security definer set search_path = public as $$
declare ph text := public.norm_phone(p_phone); r public.parent_pw_reset;
begin
  if length(coalesce(ph, '')) <> 9 then return 'Telefon raqam noto''g''ri (9 ta raqam)'; end if;
  if length(coalesce(p_pw, '')) < 6 then return 'Yangi parol kamida 6 belgidan iborat bo''lsin'; end if;
  select * into r from public.parent_pw_reset where phone = ph for update;
  if not found or r.code_hash is null then return 'Bu raqamga tiklash kodi berilmagan. Avval so''rov yuboring va maktabdan kod oling'; end if;
  if r.expires_at < now() then update public.parent_pw_reset set code_hash = null where phone = ph;
    return 'Kod muddati tugagan (24 soat). Maktabdan yangi kod oling'; end if;
  if r.tries >= 5 then update public.parent_pw_reset set code_hash = null where phone = ph;
    return 'Juda ko''p noto''g''ri urinish. Maktabdan yangi kod oling'; end if;
  if extensions.crypt(btrim(coalesce(p_code, '')), r.code_hash) <> r.code_hash then
    update public.parent_pw_reset set tries = tries + 1 where phone = ph;
    return 'Kod noto''g''ri. Yana ' || (4 - r.tries) || ' marta urinish mumkin';
  end if;
  update auth.users set encrypted_password = extensions.crypt(p_pw, extensions.gen_salt('bf')), updated_at = now() where id = r.user_id;
  update public.parent_pw_reset set code_hash = null, tries = 0, done_at = now() where phone = ph;
  insert into public.pw_log (phone, kids, action, by_id, by_name) values (ph, public.yk_pw_kids(ph), 'tiklandi', r.issued_by, r.issued_name);
  return 'ok';
end $$;
revoke all on function public.pw_reset(text, text, text) from public;
grant execute on function public.pw_reset(text, text, text) to anon, authenticated;

-- ---------- Jurnalni ko'rish ----------
create or replace function public.pw_log_list(p_days int default 30)
returns table (at timestamptz, phone text, kids text, action text, by_name text)
language sql stable security definer set search_path = public as $$
  select l.at, l.phone, l.kids, l.action, l.by_name
    from public.pw_log l
   where l.at > now() - make_interval(days => least(greatest(coalesce(p_days, 30), 1), 180))
     and (coalesce(public.yk_perm('parol'), false) or l.by_id = auth.uid())
   order by l.at desc limit 500
$$;
revoke all on function public.pw_log_list(int) from public, anon;
grant execute on function public.pw_log_list(int) to authenticated;

notify pgrst, 'reload schema';
select 'Login va parol tiklash (koordinator) tayyor' as natija,
       to_regprocedure('public.pw_roster()') is not null as royxat,
       to_regprocedure('public.pw_revoke(text)') is not null as bekor,
       (select count(*) from public.pw_log) as jurnal;


notify pgrst, 'reload schema';

-- Natija
select (select count(*) from information_schema.tables where table_schema = 'public') as jadvallar,
       (select count(*) from pg_proc p join pg_namespace n on n.oid = p.pronamespace where n.nspname = 'public') as funksiyalar,
       'Tayyor — endi 01-sinflar.sql va 02-admin.sql' as natija;
