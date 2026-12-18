#!/usr/bin/env python3
"""Yurt School 2: yangi (bo'sh) Supabase bazasi uchun BITTA o'rnatish faylini yig'adi -> yurt2/sql/00-ornatish.sql

Ishlatish (repozitoriy ildizidan):  python3 yurt2/sql/yigish.py
Ichiga platforma va Yurt School'ning barcha umumiy yangilanishlari kiradi (01–27, Yurt School sinflariga oid qismlarsiz).
Yurt School'ning o'ziga tegishli ma'lumotlar (sinflar, o'quvchilar, guruhlar) KIRMAYDI —
Yurt School 2 sinflari alohida faylda (01-sinflar.sql).
"""
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
REF_ESKI, REF_YANGI = 'qthlpzkcxdvgpsnjgdrx', 'jeslhjthxuobwswcqmth'


def oqi(p):
    return (ROOT / p).read_text(encoding='utf-8')


def bolim(matn, boshi, oxiri=None):
    """matn ichidan [boshi, oxiri) oralig'ini qaytaradi (oxiri bo'lmasa — oxirigacha)."""
    i = matn.index(boshi)
    j = matn.index(oxiri, i + len(boshi)) if oxiri else len(matn)
    return matn[i:j]


QISMLAR = []

def qosh(nomi, matn):
    QISMLAR.append(f"\n\n-- {'=' * 85}\n-- {nomi}\n-- {'=' * 85}\n{matn.strip()}\n")


qosh('platforma/sql/01-baza-ornatish.sql — asosiy jadvallar, funksiyalar va himoya qoidalari', oqi('platforma/sql/01-baza-ornatish.sql'))
qosh('platforma/sql/02-ota-ona-suhbat.sql', oqi('platforma/sql/02-ota-ona-suhbat.sql'))
qosh('platforma/sql/03-ota-ona-savolnoma.sql', oqi('platforma/sql/03-ota-ona-savolnoma.sql'))

# 07 — bildirishnoma jadvallari (server funksiyasi YurtSchool2 manziliga); har daqiqalik yuborish vazifasi
# «push-yubor» funksiyasi o'rnatilgach yoqiladi (bo'sh chaqiruvlar jurnalni to'ldirmasin)
b07 = oqi('yurt/sql/07-bildirishnoma.sql').replace(REF_ESKI, REF_YANGI)
b07 = b07.replace("select cron.schedule('yk-push-yubor', '* * * * *', 'select public.yk_push_kick()');",
                  "-- «push-yubor» server funksiyasi o'rnatilgach yoqiladi:\n"
                  "-- select cron.schedule('yk-push-yubor', '* * * * *', 'select public.yk_push_kick()');")
assert REF_ESKI not in b07 and "-- select cron.schedule('yk-push-yubor'" in b07
qosh('yurt/sql/07-bildirishnoma.sql (YurtSchool2 uchun moslangan)', b07)

# 14 = 10 + 11 + 12 (+ 13 Rus tili — bu Yurt School sinflari, kirmaydi)
b14 = oqi('yurt/sql/14-hammasi-birda.sql')
qosh('yurt/sql/14-hammasi-birda.sql — 10, 11, 12 (Yurt School sinflari bo\'lgan 13-qism kirmaydi)',
     bolim(b14, '-- ################################ 10-baholash-qoidalari', '-- ################################ 13-rus-tili'))

qosh('yurt/sql/16-yuksalish-imkoniyatlari.sql', oqi('yurt/sql/16-yuksalish-imkoniyatlari.sql'))
qosh('yurt/sql/17-reyting-tuzatish.sql', oqi('yurt/sql/17-reyting-tuzatish.sql'))

# 18 — faqat umumiy qismlar (3: o'quvchilar reytingi, 4: davomatsiz guruhlar); 1–2 Yurt School sinflari uchun edi
b18 = oqi('yurt/sql/18-ibn-sino-va-guruhlar.sql')
qosh("yurt/sql/18 — o'quvchilar reytingi va davomatsiz guruhlar (Yurt School sinflari qismi kirmaydi)",
     bolim(b18, "-- ---------- 3) Maktab bo'yicha o'quvchilar reytingi", '-- Natija'))

for f in ['19-parol-va-xodimlar.sql', '20-boshlangich-fan-guruhlari.sql', '21-ustoz-farzandlari.sql', '23-sport-yoq-1-sinf.sql', '24-ball-yuksalishdek.sql', '27-platformani-toxtatish.sql', '28-tanga-tizimi.sql', '29-fan-hisobot.sql', '30-qatiy-rejim.sql', '31-uzoq-kelmaganlar.sql', '32-mas-ul-xodim.sql', '33-qongiroq-hisobot.sql', '34-login-parol-koordinator.sql']:
    qosh('yurt/sql/' + f, oqi('yurt/sql/' + f))

BOSH = """-- =====================================================================================
-- Yurt School 2: YANGI BAZANI O'RNATISH — BITTA FAYL (yurt2/sql/yigish.py yig'adi, qo'lda o'zgartirmang)
--  Supabase → YurtSchool2 loyihasi → SQL Editor → hammasini nusxalab → Run.
--  Ichida: platformaning barcha jadvallari, funksiyalari va himoya qoidalari hamda Yurt School'dagi barcha
--  imkoniyatlar (baholash qoidalari, to'lovlar, xodimlar, parol tiklash, reytinglar, ustoz-ota-ona va h.k.).
--  Yurt School'ning sinflari va o'quvchilari KIRMAYDI — Yurt School 2 sinflari: 01-sinflar.sql.
--  Qayta ishga tushirish xavfsiz.
-- =====================================================================================
"""
OXIRI = """

notify pgrst, 'reload schema';

-- Natija
select (select count(*) from information_schema.tables where table_schema = 'public') as jadvallar,
       (select count(*) from pg_proc p join pg_namespace n on n.oid = p.pronamespace where n.nspname = 'public') as funksiyalar,
       'Tayyor — endi 01-sinflar.sql va 02-admin.sql' as natija;
"""
out = ROOT / 'yurt2/sql/00-ornatish.sql'
out.write_text(BOSH + ''.join(QISMLAR) + OXIRI, encoding='utf-8')
print(out, f'{out.stat().st_size // 1024} KB', sum(1 for _ in out.open(encoding="utf-8")), 'qator')
