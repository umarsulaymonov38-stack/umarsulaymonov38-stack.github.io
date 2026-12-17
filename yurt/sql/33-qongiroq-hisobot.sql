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
