-- =====================================================================================
-- Yurt School 2: birinchi (bosh) admin
--  1) Supabase → YurtSchool2 → Authentication → Users → «Add user» → «Create new user»:
--     Email: admin@yurtschool2.uz (yoki o'zingiz xohlagan email), Password: kuchli parol,
--     «Auto Confirm User» belgisini qo'ying → «Create user».
--  2) Email boshqa bo'lsa, pastdagi qatordagi emailni o'shanga almashtiring va shu faylni Run qiling.
--  Shundan keyin platformaga «Admin» bo'limidan shu email va parol bilan kirasiz.
-- =====================================================================================
update public.profiles
   set role = 'admin', full_name = 'Administrator'
 where id = (select id from auth.users where email = 'admin@yurtschool2.uz');

-- Natija: «admin» chiqsa — tayyor
select u.email, p.role from auth.users u join public.profiles p on p.id = u.id where p.role = 'admin';
