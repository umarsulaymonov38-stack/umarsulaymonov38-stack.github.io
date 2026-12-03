// Maktab veb-ilovasi: har doim avval internetdan ENG YANGI versiya olinadi,
// internet bo'lmasa — oxirgi saqlangan nusxa ochiladi. Ma'lumotlar (Supabase) keshlanmaydi.
const CACHE = 'yurt-v27';
const CORE = ['./', 'index.html', 'sozlama.js', 'manifest.webmanifest', 'img/icon-192.png', 'img/kirish.jpg', '../platforma/app.js', '../platforma/app.css', 'dizayn.css', 'dizayn.js', 'panel.css', 'panel.js', 'jadval.json', '../platforma/modullar/jonli-dars.js', 'ornatish.js'];

self.addEventListener('install', e => {
  e.waitUntil(caches.open(CACHE).then(c => c.addAll(CORE)).catch(() => {}));
  self.skipWaiting();
});

self.addEventListener('activate', e => {
  e.waitUntil(caches.keys().then(keys => Promise.all(keys.filter(k => k !== CACHE).map(k => caches.delete(k))))
    .then(() => self.clients.claim()));
});

self.addEventListener('fetch', e => {
  const req = e.request, url = new URL(req.url);
  if (req.method !== 'GET') return;
  // Supabase kutubxonasi (versiyasi qat'iy, o'zgarmaydi): bir marta yuklab, keshdan beriladi — tezroq ochiladi
  if (url.hostname === 'cdn.jsdelivr.net' || url.hostname === 'unpkg.com') {
    e.respondWith(caches.match(req).then(r => r || fetch(req).then(res => {
      if (res.ok) { const copy = res.clone(); caches.open(CACHE).then(c => c.put(req, copy)); }
      return res;
    })));
    return;
  }
  if (url.origin !== location.origin) return; // API (Supabase) va boshqa saytlar — keshlanmaydi
  e.respondWith(
    fetch(req, { cache: 'no-cache' })
      .then(res => {
        if (res.ok) { const copy = res.clone(); caches.open(CACHE).then(c => c.put(req, copy)); }
        return res;
      })
      .catch(() => caches.match(req).then(r => r || (req.mode === 'navigate' ? caches.match('index.html') : undefined)))
  );
});

// Push-bildirishnoma (ota-onaga: davomat belgilanganda)
self.addEventListener('push', e => {
  let d = {};
  try { d = e.data ? e.data.json() : {}; } catch (_) { d = { body: e.data ? e.data.text() : '' }; }
  e.waitUntil(self.registration.showNotification(d.title || 'Yurt School', {
    body: d.body || '', tag: d.tag || undefined, icon: 'img/icon-192.png', badge: 'img/icon-192.png',
    lang: 'uz', data: { url: './' }
  }));
});
self.addEventListener('notificationclick', e => {
  e.notification.close();
  e.waitUntil(self.clients.matchAll({ type: 'window', includeUncontrolled: true }).then(ws => {
    for (const w of ws) if ('focus' in w) return w.focus();
    return self.clients.openWindow('./');
  }));
});
