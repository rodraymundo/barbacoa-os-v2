// Service Worker de Barbacoa OS: guarda la "cascara" de la app para que abra sin conexion.
// Los datos (API en otro dominio) NO se guardan: sin red la app muestra su aviso de falta de conexion.
const CACHE = 'barbacoa-v1';
const PRECARGA = ['/', '/index.html', '/manifest.webmanifest', '/assets/logo.png',
  '/assets/icons/icon-192.png', '/assets/icons/icon-512.png'];

self.addEventListener('install', e => {
  e.waitUntil(caches.open(CACHE).then(c => c.addAll(PRECARGA)).then(() => self.skipWaiting()));
});

self.addEventListener('activate', e => {
  e.waitUntil(
    caches.keys()
      .then(claves => Promise.all(claves.filter(k => k !== CACHE).map(k => caches.delete(k))))
      .then(() => self.clients.claim()));
});

self.addEventListener('fetch', e => {
  const req = e.request;
  const url = new URL(req.url);
  if (req.method !== 'GET' || url.origin !== self.location.origin) return; // API y otros dominios: red normal

  // Navegacion: red primero; sin red, la pagina principal guardada (la app Angular maneja las rutas).
  if (req.mode === 'navigate') {
    e.respondWith(fetch(req).catch(() => caches.match('/index.html')));
    return;
  }

  // Archivos estaticos: guardados primero; si no estan, red y se guardan para la proxima.
  e.respondWith(
    caches.match(req).then(guardado => guardado || fetch(req).then(res => {
      if (res.ok) { const copia = res.clone(); caches.open(CACHE).then(c => c.put(req, copia)); }
      return res;
    })));
});
