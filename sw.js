// Service worker minimal agar aplikasi bisa dipasang di HP.
// Sengaja tidak menyimpan cache halaman, supaya selalu memuat versi terbaru dan data terkini.
self.addEventListener('install', () => self.skipWaiting());
self.addEventListener('activate', e => e.waitUntil(self.clients.claim()));
self.addEventListener('fetch', e => {
  if (e.request.mode !== 'navigate') return;
  e.respondWith(fetch(e.request).catch(() => new Response(
    '<!DOCTYPE html><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Offline</title>' +
    '<body style="font-family:system-ui,sans-serif;padding:32px;text-align:center"><h2>Tidak ada koneksi internet</h2><p>Absensi Gym butuh internet. Periksa koneksi lalu coba lagi.</p><button onclick="location.reload()" style="padding:12px 20px;font-size:16px">Coba lagi</button></body>',
    { headers: { 'Content-Type': 'text/html; charset=utf-8' } })));
});
