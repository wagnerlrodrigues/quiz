/* QuizFeira — service worker simples: tenta a rede primeiro e, se estiver sem internet,
   abre a última versão guardada do site (para o quiz abrir mesmo com o Wi-Fi caindo). */
const CACHE = 'quizfeira-shell-v1';

self.addEventListener('install', function () { self.skipWaiting(); });
self.addEventListener('activate', function (e) { e.waitUntil(self.clients.claim()); });

self.addEventListener('fetch', function (e) {
  const req = e.request;
  if (req.method !== 'GET') return;
  const url = new URL(req.url);
  if (url.origin !== self.location.origin) return;   // só arquivos do próprio site (nunca a API do Supabase)

  e.respondWith(
    fetch(req)
      .then(function (res) {
        if (res && res.ok) {
          const copy = res.clone();
          caches.open(CACHE).then(function (c) { c.put(req, copy); });
        }
        return res;
      })
      .catch(function () {
        return caches.match(req, { ignoreSearch: true }).then(function (hit) {
          if (hit) return hit;
          if (req.mode === 'navigate') {
            return caches.match('./index.html').then(function (idx) { return idx || Response.error(); });
          }
          return Response.error();
        });
      })
  );
});
