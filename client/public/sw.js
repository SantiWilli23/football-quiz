// Service worker: recibe notificaciones push y deja abrir la app sin señal (Futotal 2.0).
//   /assets/*   primero la copia guardada (el nombre lleva la huella del contenido: no cambia nunca).
//   Navegación  primero la red; si no responde en 3 s, la copia guardada de la app.
//   El resto    primero la red, con la copia como respaldo.
// Nunca guarda la API (/api) ni los sockets (/ws).
const SHELL_CACHE = "futotal-shell-v2";
const ASSET_CACHE = "futotal-assets-v2";
const NAV_TIMEOUT_MS = 3000;
const MAX_ASSETS = 200;

self.addEventListener("install", (event) => {
  self.skipWaiting();
  event.waitUntil(fetch("/", { cache: "no-cache" }).then(saveShell).catch(() => {}));
});

self.addEventListener("activate", (event) =>
  event.waitUntil(
    caches
      .keys()
      .then((keys) => Promise.all(keys.filter((k) => k.startsWith("futotal-") && k !== SHELL_CACHE && k !== ASSET_CACHE).map((k) => caches.delete(k))))
      .then(() => self.clients.claim())
  )
);

// Un archivo de /assets que ya no existe no puede quedar guardado como si fuera la página.
const isAsset = (res) => res.ok && !(res.headers.get("content-type") || "").includes("text/html");

async function asset(req) {
  const cache = await caches.open(ASSET_CACHE);
  const hit = await cache.match(req);
  if (hit) return hit;
  const res = await fetch(req);
  if (isAsset(res)) {
    await cache.put(req, res.clone());
    const keys = await cache.keys();
    await Promise.all(keys.slice(0, Math.max(0, keys.length - MAX_ASSETS)).map((k) => cache.delete(k)));
  }
  return res;
}

// La copia de la página se actualiza recién cuando los archivos que pide ya están guardados:
// así la copia nunca apunta a archivos que no existen después de un despliegue.
async function saveShell(res) {
  if (!res.ok || !(res.headers.get("content-type") || "").includes("text/html")) return;
  const copy = res.clone();
  const html = await res.text();
  const files = [...new Set([...html.matchAll(/(?:src|href)="(\/assets\/[^"]+)"/g)].map((m) => m[1]))];
  const loaded = await Promise.all(files.map((f) => asset(new Request(f)).then(isAsset)));
  if (loaded.every(Boolean)) await (await caches.open(SHELL_CACHE)).put("/", copy);
}

function navigation(event) {
  const req = event.request;
  // La app es de una sola página: «/» respalda cualquier ruta. Las páginas .html sueltas van aparte.
  const page = new URL(req.url).pathname.includes(".");
  const saved = () => caches.match(page ? req : "/", { cacheName: SHELL_CACHE });
  const network = fetch(req).then(async (res) => {
    if (res.ok) {
      const copy = res.clone();
      const store = page ? caches.open(SHELL_CACHE).then((c) => c.put(req, copy)) : saveShell(copy);
      event.waitUntil(store.catch(() => {}));
    }
    return res;
  });
  // Aunque se responda con la copia, la red termina y deja lista la versión nueva.
  event.waitUntil(network.catch(() => {}));
  const slow = new Promise((resolve) => setTimeout(resolve, NAV_TIMEOUT_MS)).then(saved);
  return Promise.race([network, slow.then((hit) => hit || network)]).catch(async () => (await saved()) || Response.error());
}

function networkFirst(req) {
  return fetch(req)
    .then((res) => {
      if (res.ok) {
        const copy = res.clone();
        caches.open(SHELL_CACHE).then((cache) => cache.put(req, copy));
      }
      return res;
    })
    .catch(() => caches.match(req).then((hit) => hit || Response.error()));
}

self.addEventListener("fetch", (event) => {
  const req = event.request;
  if (req.method !== "GET") return;
  const url = new URL(req.url);
  if (url.origin !== self.location.origin || url.pathname.startsWith("/api/") || url.pathname.startsWith("/ws")) return;
  if (url.pathname.startsWith("/assets/")) event.respondWith(asset(req));
  else if (req.mode === "navigate") event.respondWith(navigation(event));
  else event.respondWith(networkFirst(req));
});

self.addEventListener("push", (event) => {
  let payload = { title: "Futotal", body: "Tenés preguntas nuevas.", url: "/" };
  try {
    if (event.data) payload = { ...payload, ...event.data.json() };
  } catch {
    // Si el cuerpo no es JSON válido se muestra el aviso genérico.
  }

  event.waitUntil(
    self.registration.showNotification(payload.title, {
      body: payload.body,
      icon: "/icon-192.png",
      badge: "/icon-192.png",
      data: { url: payload.url },
      tag: "football-quiz-diario",
    })
  );
});

self.addEventListener("notificationclick", (event) => {
  event.notification.close();
  const target = event.notification.data?.url || "/";

  // Si la app ya está abierta en alguna pestaña se enfoca esa en vez de abrir
  // otra copia.
  event.waitUntil(
    self.clients.matchAll({ type: "window", includeUncontrolled: true }).then((clients) => {
      for (const client of clients) {
        if (client.url.includes(self.location.origin) && "focus" in client) {
          client.navigate(target);
          return client.focus();
        }
      }
      return self.clients.openWindow(target);
    })
  );
});
