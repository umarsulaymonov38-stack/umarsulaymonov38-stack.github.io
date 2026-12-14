// Yurt School 2 sozlamalari (o'z Supabase bazasi: YurtSchool2 loyihasi). Kod va dizayn Yurt School bilan umumiy (../yurt/). Umumiy kod (platforma/) shu fayldan o'qiydi.
// Yangi maktab qo'shish: shu papkani nusxalab, quyidagi qiymatlarni o'zgartirish kifoya.
window.MAKTAB = {
  kod: 'yurt2',                          // qisqa lotin nomi: brauzer xotirasi va zaxira fayl nomi uchun
  nomi: 'Yurt School 2',
  qisqa: 'Yurt School 2',                 // telefon ekranidagi ilova belgisi nomi
  portal: '../',                        // "Maktabni almashtirish" tugmasi manzili

  // Maktabning o'z Supabase bazasi (Project Settings → API). Bo'sh bo'lsa, kirish oynasi "tayyorlanmoqda" deydi.
  baza: { url: 'https://jeslhjthxuobwswcqmth.supabase.co', kalit: 'sb_publishable_ll3XjsJ_TJRlc17ALvUmXg_qYbTe9fW' },
  email_domen: 'ota.yurtschool2.app',    // ota-ona va o'qituvchi akkauntlari ichki emaili (telefon@shu domen)

  ob_havo: { shahar: 'Samarqand', lat: 39.65, lon: 66.96 },  // ota-ona profilidagi ob-havo
  yuqori_sinflar: '5–9',              // maktabda 9-sinfgacha o'qitiladi
  til_fanlar: '^(arab|ona tili)',       // 6-guruhga kiradigan fanlar (fan nomining boshi)
  til_nomi: 'Arab tili va Ona tili',    // 6-guruh nomi
  yuqori_sportsiz: true,                // yuqori sinflarda (5–9) Sport yo'q: qolgan 4 mezon ×1.25 (yurt/sql/10-baholash-qoidalari.sql)
  sportsiz_dan: 2,                      // Sport yo'q sinflar: 2-sinfdan yuqori (1-sinfda Sport bor) — yurt/sql/12-sportsiz-2-4.sql
  sport_yoq_1sinf: '2026-12-04',        // 1-sinfda ham Sport yo'q — shu sanadan boshlab (yurt/sql/23-sport-yoq-1-sinf.sql)
  kun_max: 31, oy_max: 620,             // kunlik vazifalar bali Yuksalishdagidek: kuniga 31, oyiga 620 (yurt/sql/24-ball-yuksalishdek.sql)
  tanga_tizimi: true,                   // Tanga tizimi Yuksalishdagidek (platforma/modullar/tangalar.js, yurt/sql/28-tanga-tizimi.sql); eski Oltin/Kumush/Bronza medallari ko'rsatilmaydi
  mezon_nomlari: { behavior: 'Odoblar' }, // kunlik vazifalar nomlari
  faolliksiz: true,                     // 1- va 2-guruh sinflarida «Fanlardagi faollik» yo'q (yurt/sql/11-faolliksiz.sql)
  qoshimcha_guruhlar: [                 // [raqam, nomi, belgi, fan nomi (boshi), sinflar oralig'i (ixtiyoriy)]
    [7, '7-guruh: Rus tili', 'globe', '^rus'],                                                  // yurt/sql/13-rus-tili.sql
    [8, '8-guruh: 8–9-sinflar fanlari', 'flask', '^(kimyo|biologiya|tarix|fizika|geografiya)'], // yurt/sql/15-fanlar-8-9.sql
    [9, "9-guruh: Boshlang'ich sinflar fan guruhlari", 'bag', '^(arab|matem|ingliz)', [1, 4]] // yurt/sql/20-boshlangich-fan-guruhlari.sql
  ],
  davomatsiz_guruhlar: [3, 7, 8, 9],     // Matematika, Rus tili, 8-guruh fanlari, boshlang'ich fan guruhlari: davomat yo'q (18- va 20-SQL)
  jadval: 'jadval.json',                // dars jadvali (Excel kelgach: python3 yurt/jadval/jadval-yasash.py <fayl.xlsx> yurt2/jadval.json)
  guruh_nomi: 'toliq',                  // fan guruhlari ro'yxatda to'liq nomi bilan ko'rinadi (masalan, «6-7-sinflar Ingliz tili B1»)

  kirish: {
    rasm: 'img/kirish.jpg',             // admin, ota-ona va o'qituvchi uchun bitta fon
    en: 1200, boy: 1280,                // rasm o'lchami (piksel)
    joy: '38% 40%',                     // rasmning qaysi qismi markazda turadi (kichik ekranda)
    rasm_izoh: "Yurt School o'quvchisi maktab binosi oldida",
    // Rasm ustidagi yozuv va imkoniyatlar (kerak bo'lmasa, ustki: null)
    ustki: {
      sarlavha: 'Assalomu alaykum!',
      matn: "Yurt School 2 boshqaruv platformasiga xush kelibsiz.",
      imkoniyatlar: [['chart', 'Kunlik ball va reyting'], ['cal', 'Davomat nazorati'], ['card', "To'lovlar holati"], ['food', 'Kunlik taomnoma']]
    },
    salom: 'Xush kelibsiz'
  },

  // Modullar: false — o'chirilgan (bo'lim ko'rinmaydi). Yozilmagani — yoqilgan.
  modullar: {
    ota_ona: true,            // Ota-ona kabineti va ro'yxatdan o'tish
    bildirishnoma: false,     // Push-xabar: «push-yubor» server funksiyasi YurtSchool2 loyihasiga o'rnatilgach yoqiladi
    baho_izoh: true,          // Fan bahosi o'zgartirilsa sabab so'raladi, ota-onaga ko'rinadi (platforma/modullar/baho-izoh.js)
    haftalik_yaxshilik: true, // «Ota-onaga yaxshilik» — har juma ota-ona so'rovnomasi (platforma/modullar/haftalik-yaxshilik.js)
    yuksalish_imkon: true,    // Yuksalishdagi imkoniyatlar: to'lov, buxgalter, kuzatuvchi, baholanmaganlar, reyting (yurt/sql/16-yuksalish-imkoniyatlari.sql)
    suhbat: true,             // Ota-onaga kunlik savolnoma: farzand bilan suhbat (platforma/sql/03-ota-ona-savolnoma.sql)
    tolov: true,              // To'lovlar va to'lov eslatmalari
    sms: true,                // Avtomatik SMS
    taomnoma: true,           // Kunlik taomnoma
    turniket: false,          // Turniket: kech kelganlar va ketish davomati
    fikr: true,               // Fikr-mulohazalar
    oqituvchi_reyting: true,  // O'qituvchilar reytingi
    infografika: true,        // Oylik infografika va tangalar
    kitoblar: false,          // Fan darsliklari (fayl yuklash)
    akkauntlar: true,         // Bitta qurilmada o'qituvchi va ota-ona profillari (farzandi shu maktabda o'qiydigan ustozlar uchun)
    jonli_dars: false,        // Jonli darslar (dars jadvali Excel'i kelgach yoqiladi): dars jadvali bo'yicha hozir qaysi dars (yurt/jadval.json, yurt/jadval/jadval-yasash.py)
    xodimlar: true            // Ota-ona parolini tiklash; xodimlar (buxgalter, kuzatuvchi, yordamchi admin) va ruxsatlar (platforma/modullar/xodimlar.js)
  }
};
