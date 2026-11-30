#!/usr/bin/env python3
"""Yurt School dars jadvali: Excel (Jadval_Yurt*.xlsx) -> yurt/jadval.json

Ishlatish:  python3 yurt/jadval/jadval-yasash.py <jadval.xlsx> [yurt/jadval.json]

Excel tuzilishi (maktab o'quv bo'limining jadvali):
  * 5-qator — sarlavha: sinf ustuni, yonida «O'qituvchi» ustuni (D/E, F/G, ... AF/AG).
  * A ustunida hafta kuni (Dushanba … Juma), B — dars raqami, C — vaqt («08:30-09:15»).
  * Nonushta (08:00) va tushlik (12:35-13:20) qatorlarida B bo'sh bo'ladi.
  * Birlashtirilgan kataklar: bir nechta sinf (masalan, 6- va 7-sinf) yoki ketma-ket ikki dars uchun bitta fan.
    Bunday holatda o'qituvchi birlashtirilgan katakdan keyingi «O'qituvchi» ustunida bo'ladi.
Natija sinf ID si bo'yicha (platformadagi classes.id) yoziladi.
"""
import json, re, sys, datetime
from collections import defaultdict
import openpyxl
from openpyxl.utils import column_index_from_string as ci, get_column_letter as cl

# Excel ustuni -> platformadagi sinf (id, nomi). Sarlavhadagi sinf raqami tekshiriladi.
KLASS = {
    'D': (1, '1-Fitratiy'), 'F': (2, '1-Temuriy'), 'H': (4, "2-Ulug'bek"), 'J': (5, '2-Navoiy'),
    'L': (7, "3-Farg'oniy"), 'N': (8, '3-Beruniy'), 'P': (10, '4-Boburiy'), 'R': (11, '4-Buxoriy'),
    'T': (13, "5-Marg'inoniy"), 'V': (23, '5-Ibn Sino'), 'Z': (15, '6-Avloniy'), 'AB': (17, "7-Marg'inoniy"),
    'AD': (19, '8-Behbudiy'), 'AF': (21, '9-Qodiriy'),
}
# Fan nomlaridagi imlo xatolari va qisqartmalar (jadvalda chiroyli ko'rinishi uchun)
FIX = {
    'Texnilogiya + IT': 'Texnologiya + IT', 'Texnalogiya': 'Texnologiya', 'Takvanudo / Gimnastika': 'Taekvondo / Gimnastika',
    "Tasviriy san'at + Uyga v": "Tasviriy san'at + Uyga vazifa", "Matem to'garak": "Matematika to'garagi",
    "O'zb. Tarixi": "O'zbekiston tarixi", 'Mental.ar': 'Mental arifmetika', 'Science': 'Science (Tabiiy fanlar)',
    'Урок будущ': 'Урок будущего', 'Урок будущ.': 'Урок будущего', 'Русс.язык': 'Русский язык', 'Рус. яз': 'Русский язык',
    'Узб. Яз': 'Узбекский язык', 'Узб.яз': 'Узбекский язык', 'Араб.яз': 'Арабский язык', 'Ментал. ар': 'Ментальная арифметика',
    'Читательская грамотнось': 'Читательская грамотность', 'Физра': 'Физкультура', 'Таквандо / Гимнастика': 'Тхэквондо / Гимнастика',
    'Д/З': 'Домашнее задание', 'Кружок матем': 'Кружок математики', 'ИЗО': 'ИЗО (рисование)',
    'Воспитание + ур.Юрт': 'Воспитание + урок Юрт',
}
KUN = {'dushanba': 1, 'seshanba': 2, 'chorshanba': 3, 'payshanba': 4, 'juma': 5, 'shanba': 6}


def tozala(s, oqituvchi=False):
    if s is None:
        return ''
    if isinstance(s, (datetime.time, datetime.datetime)):
        return s.strftime('%H:%M')
    s = re.sub(r'\s+', ' ', str(s)).strip()
    s = re.sub(r'\s*\+\s*$', '', s)                      # oxiridagi «+» belgisi
    s = re.sub(r'\s*\+\s*', ' + ', s)
    # «Takvanudo/Gimnastika», «Isamiddinova S/Abdusalomov Z» -> « / »; «Д/З» o'zgarmaydi
    s = re.sub(r'(\S{3,})\s*/\s*(\S{2,})', r'\1 / \2', s)
    if oqituvchi:
        s = re.sub(r'\s*/\s*', ' / ', s)                   # «Abdurahmonov B/ Qurbonova S»
        s = re.sub(r'[A-Z]{3,}', lambda m: m[0].capitalize(), s)   # D.F.RAXMONOV -> D.F.Raxmonov
        return s.strip()
    if len(s) > 3 and s.upper() == s and re.search('[A-Z]', s):
        s = s[0] + s[1:].lower()                         # MATEMATIKA -> Matematika
    s = s.strip()
    return FIX.get(s, s)


def vaqt(s):
    m = re.match(r'\s*(\d{1,2})[:.](\d{2})\s*[-–]\s*(\d{1,2})[:.](\d{2})', str(s or ''))
    return (f'{int(m[1]):02d}:{m[2]}', f'{int(m[3]):02d}:{m[4]}') if m else None


def main(src, dst):
    wb = openpyxl.load_workbook(src, data_only=True)
    ws = wb.active
    # birlashtirilgan kataklar: har bir katak -> (qiymat, diapazon)
    mrg = {}
    for r in ws.merged_cells.ranges:
        v = ws.cell(r.min_row, r.min_col).value
        for rr in range(r.min_row, r.max_row + 1):
            for cc in range(r.min_col, r.max_col + 1):
                mrg[(rr, cc)] = (v, r)
    val = lambda r, c: mrg[(r, c)][0] if (r, c) in mrg else ws.cell(r, c).value

    # sarlavhani tekshirish
    for col, (cid, nom) in KLASS.items():
        h = str(ws[f'{col}5'].value or '')
        g = re.match(r'\s*(\d+)', h)
        if not g or int(g[1]) != int(nom.split('-')[0]):
            raise SystemExit(f'{col}5 sarlavhasi kutilganidek emas: {h!r} (kutilgan: {nom})')

    days = defaultdict(lambda: defaultdict(list))   # cid -> kun -> darslar
    kun = None; p = 0
    for r in range(6, ws.max_row + 1):
        a = str(val(r, 1) or '').strip().lower()
        d = next((n for k, n in KUN.items() if a.startswith(k)), None)
        if d and d != kun:
            kun, p = d, 0
        if a.startswith('hafta'):
            continue
        tm = vaqt(val(r, 3))
        b = val(r, 2)
        if not kun or not tm:
            continue
        if b in (None, ''):                               # tushlik
            for cid, _ in KLASS.values():
                days[cid][kun].append({'lunch': True, 'name': 'Tushlik', 'start': tm[0], 'end': tm[1]})
            continue
        p += 1
        for col, (cid, _) in KLASS.items():
            c = ci(col)
            fan = tozala(val(r, c))
            if not fan:
                continue
            rng = mrg.get((r, c), (None, None))[1]
            tc = (rng.max_col + 1) if (rng is not None and rng.max_col > c) else c + 1
            t = tozala(val(r, tc), True)
            les = {'p': p, 'start': tm[0], 'end': tm[1], 'subject': fan}
            if t and t != fan:
                les['teacher'] = t
            days[cid][kun].append(les)

    # Sinf rahbarlari («S/R» qatori) va haftalik dars soatlari («Dars soat»)
    rahbar, soat = {}, {}
    for r in range(ws.max_row, 6, -1):
        c3 = str(ws.cell(r, 3).value or '').strip().lower()
        for col, (cid, _) in KLASS.items():
            v = ws.cell(r, ci(col)).value
            if c3.startswith('s/r') and v:
                rahbar[cid] = tozala(v, True)
            if c3.startswith('dars soat') and v:
                soat[cid] = int(v)

    out = {'updated': datetime.date.today().isoformat(), 'manba': src.split('/')[-1].split('____')[-1],
           'kunlar': {'1': 'Dushanba', '2': 'Seshanba', '3': 'Chorshanba', '4': 'Payshanba', '5': 'Juma'},
           'classes': {}}
    for col, (cid, nom) in KLASS.items():
        dd = {}
        for k, L in sorted(days[cid].items()):
            L = sorted(L, key=lambda x: x['start'])
            first = next((x for x in L if not x.get('lunch')), None)
            if first and first['start'] > '08:00':      # nonushta (08:00) — birinchi dargacha
                L.insert(0, {'lunch': True, 'name': 'Nonushta', 'start': '08:00', 'end': first['start']})
            dd[str(k)] = L
        n = sum(1 for L in dd.values() for x in L if not x.get('lunch'))
        out['classes'][str(cid)] = {'label': nom, 'grade': int(nom.split('-')[0]), 'rahbar': rahbar.get(cid, ''),
                                    'soat': soat.get(cid), 'days': dd}
        print(f'{nom:15s} darslar: {n:2d}  (Excel «Dars soat»: {soat.get(cid)})  rahbar: {rahbar.get(cid, "")}')
    with open(dst, 'w', encoding='utf-8') as f:
        json.dump(out, f, ensure_ascii=False, separators=(',', ':'))
    print('Yozildi:', dst)


if __name__ == '__main__':
    if len(sys.argv) < 2:
        raise SystemExit(__doc__)
    main(sys.argv[1], sys.argv[2] if len(sys.argv) > 2 else 'yurt/jadval.json')
