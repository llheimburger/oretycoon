const CACHE_NAME = "erz-tycoon-v11";

const ASSETS = [
  "./",
  "./index.html",
  "./manifest.json",
  "./assets/gen-amethyst-1.png",
  "./assets/gen-amethyst-2.png",
  "./assets/gen-amethyst-3.png",
  "./assets/gen-blackstone-1.png",
  "./assets/gen-blackstone-2.png",
  "./assets/gen-blackstone-3.png",
  "./assets/gen-chorus-1.png",
  "./assets/gen-chorus-2.png",
  "./assets/gen-chorus-3.png",
  "./assets/gen-clay-1.png",
  "./assets/gen-clay-2.png",
  "./assets/gen-clay-3.png",
  "./assets/gen-coal-1.png",
  "./assets/gen-coal-2.png",
  "./assets/gen-coal-3.png",
  "./assets/gen-copper-1.png",
  "./assets/gen-copper-2.png",
  "./assets/gen-copper-3.png",
  "./assets/gen-diamond-1.png",
  "./assets/gen-diamond-2.png",
  "./assets/gen-diamond-3.png",
  "./assets/gen-dirt-1.png",
  "./assets/gen-dirt-2.png",
  "./assets/gen-dirt-3.png",
  "./assets/gen-emerald-1.png",
  "./assets/gen-emerald-2.png",
  "./assets/gen-emerald-3.png",
  "./assets/gen-enderpearl-1.png",
  "./assets/gen-enderpearl-2.png",
  "./assets/gen-enderpearl-3.png",
  "./assets/gen-glowstone-1.png",
  "./assets/gen-glowstone-2.png",
  "./assets/gen-glowstone-3.png",
  "./assets/gen-gold-1.png",
  "./assets/gen-gold-2.png",
  "./assets/gen-gold-3.png",
  "./assets/gen-granite-1.png",
  "./assets/gen-granite-2.png",
  "./assets/gen-granite-3.png",
  "./assets/gen-gravel-1.png",
  "./assets/gen-gravel-2.png",
  "./assets/gen-gravel-3.png",
  "./assets/gen-iron-1.png",
  "./assets/gen-iron-2.png",
  "./assets/gen-iron-3.png",
  "./assets/gen-lapis-1.png",
  "./assets/gen-lapis-2.png",
  "./assets/gen-lapis-3.png",
  "./assets/gen-magma-1.png",
  "./assets/gen-magma-2.png",
  "./assets/gen-magma-3.png",
  "./assets/gen-nethergold-1.png",
  "./assets/gen-nethergold-2.png",
  "./assets/gen-nethergold-3.png",
  "./assets/gen-netherite-1.png",
  "./assets/gen-netherite-2.png",
  "./assets/gen-netherite-3.png",
  "./assets/gen-netherrack-1.png",
  "./assets/gen-netherrack-2.png",
  "./assets/gen-netherrack-3.png",
  "./assets/gen-obsidian-1.png",
  "./assets/gen-obsidian-2.png",
  "./assets/gen-obsidian-3.png",
  "./assets/gen-quartz-1.png",
  "./assets/gen-quartz-2.png",
  "./assets/gen-quartz-3.png",
  "./assets/gen-redstone-1.png",
  "./assets/gen-redstone-2.png",
  "./assets/gen-redstone-3.png",
  "./assets/gen-sand-1.png",
  "./assets/gen-sand-2.png",
  "./assets/gen-sand-3.png",
  "./assets/gen-stone-1.png",
  "./assets/gen-stone-2.png",
  "./assets/gen-stone-3.png",
  "./assets/icon-180.png",
  "./assets/icon-192.png",
  "./assets/icon-512.png",
  "./assets/icon-clickmult.png",
  "./assets/icon-multiplier.png",
  "./assets/icon-premium.png",
  "./assets/icon-shop.png",
  "./assets/ore-amethyst.png",
  "./assets/ore-blackstone.png",
  "./assets/ore-chorus.png",
  "./assets/ore-clay.png",
  "./assets/ore-coal.png",
  "./assets/ore-copper.png",
  "./assets/ore-diamond.png",
  "./assets/ore-dirt.png",
  "./assets/ore-emerald.png",
  "./assets/ore-enderpearl.png",
  "./assets/ore-glowstone.png",
  "./assets/ore-gold.png",
  "./assets/ore-granite.png",
  "./assets/ore-gravel.png",
  "./assets/ore-iron.png",
  "./assets/ore-lapis.png",
  "./assets/ore-magma.png",
  "./assets/ore-nethergold.png",
  "./assets/ore-netherite.png",
  "./assets/ore-netherrack.png",
  "./assets/ore-obsidian.png",
  "./assets/ore-quartz.png",
  "./assets/ore-redstone.png",
  "./assets/ore-sand.png",
  "./assets/ore-stone.png"
];

self.addEventListener("install", (event) => {
  event.waitUntil(
    caches.open(CACHE_NAME).then((cache) => cache.addAll(ASSETS))
  );
  self.skipWaiting();
});

self.addEventListener("activate", (event) => {
  event.waitUntil(
    caches.keys()
      .then((keys) =>
        Promise.all(keys.filter((key) => key !== CACHE_NAME).map((key) => caches.delete(key)))
      )
      .then(() => self.clients.claim())
      .then(() => self.clients.matchAll({ type: "window" }))
      .then((clients) => clients.forEach((client) => client.postMessage({ type: "SW_UPDATED" })))
  );
});

self.addEventListener("fetch", (event) => {
  if (event.request.method !== "GET") return;

  event.respondWith(
    fetch(event.request)
      .then((response) => {
        const copy = response.clone();
        caches.open(CACHE_NAME).then((cache) => cache.put(event.request, copy));
        return response;
      })
      .catch(() => caches.match(event.request))
  );
});
