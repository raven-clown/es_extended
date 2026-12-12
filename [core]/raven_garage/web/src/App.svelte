<script>
  import { onMount } from "svelte";
  import VehicleCard from "./components/VehicleCard.svelte";
  import { fetchNui, onNuiMessage, inGame } from "./lib/nui.js";
  import { sortVehicles, actionsFor, money } from "./lib/vehicles.js";
  import { mockOpen, mockLocale } from "./lib/mock.js";

  let shown = $state(false);
  let kind = $state("garage");
  let title = $state("");
  let vehicles = $state([]);
  let options = $state({});
  let images = $state({});
  let delay = $state(3000);
  let t = $state(mockLocale);

  let menu = $state(null);
  let menuEl = $state(null);
  let progress = $state(null);
  let renaming = $state(null);
  let pending = $state(null);
  let favorites = $state(new Set());
  let filter = $state("all");
  let frame = 0;
  let pendingTimer = 0;

  const sorted = $derived(sortVehicles(vehicles, kind, options, favorites));
  const list = $derived(filter === "fav" ? sorted.filter((v) => favorites.has(v.plate)) : sorted);
  const readyCount = $derived(vehicles.filter((v) => actionsFor(v, kind, options).length > 0).length);

  function toggleFavorite(v, on) {
    const next = new Set(favorites);
    if (on) next.add(v.plate);
    else next.delete(v.plate);
    favorites = next;
    fetchNui("favorite", { plate: v.plate, on });
  }

  function labelOf(a) {
    return a.id === "send" ? t.send.replace("%s", String(a.target).toUpperCase()) : t[a.id];
  }

  function priceOf(a) {
    return a.price > 0 ? money(a.price) : t.free;
  }

  function cancelProgress() {
    cancelAnimationFrame(frame);
    progress = null;
  }

  function reset() {
    cancelProgress();
    clearTimeout(pendingTimer);
    menu = null;
    renaming = null;
    pending = null;
  }

  function open(msg) {
    reset();
    t = msg.locale || t;
    images = msg.images || {};
    delay = Number(msg.delay ?? 3000);
    kind = msg.data.kind;
    title = msg.data.title;
    vehicles = msg.data.vehicles || [];
    options = msg.data.options || {};
    favorites = new Set(Array.isArray(msg.favorites) ? msg.favorites : []);
    if (filter === "fav" && !vehicles.some((v) => favorites.has(v.plate))) filter = "all";
    shown = true;
  }

  function close(tell = true) {
    if (!shown) return;
    reset();
    shown = false;
    if (tell) fetchNui("close");
  }

  function send(plate, a, value) {
    pending = plate;
    clearTimeout(pendingTimer);
    pendingTimer = setTimeout(() => (pending = null), inGame ? 5000 : 400);
    fetchNui("action", { action: a.id, plate, value: value ?? a.value });
  }

  function run(v, a) {
    menu = null;
    if (progress || pending || renaming) return;
    if (a.id === "rename") {
      renaming = v.plate;
      return;
    }
    if (!delay || delay <= 0) return send(v.plate, a);
    const start = performance.now();
    progress = { plate: v.plate, action: a.id, value: 0 };
    const step = (now) => {
      if (!progress) return;
      const value = Math.min(1, (now - start) / delay);
      progress = { ...progress, value };
      if (value < 1) {
        frame = requestAnimationFrame(step);
      } else {
        progress = null;
        send(v.plate, a);
      }
    };
    frame = requestAnimationFrame(step);
  }

  function openMenu(e, v) {
    if (progress || pending) return;
    renaming = null;
    menu = { v, actions: actionsFor(v, kind, options), x: e.clientX, y: e.clientY };
    queueMicrotask(() => {
      if (!menuEl || !menu) return;
      const w = menuEl.offsetWidth;
      const h = menuEl.offsetHeight;
      const pad = 8;
      menu = {
        ...menu,
        left: Math.max(pad, Math.min(menu.x - w / 2, window.innerWidth - w - pad)),
        top: Math.max(pad, Math.min(menu.y - h / 2, window.innerHeight - h - pad)),
      };
    });
  }

  function quick(v) {
    const first = actionsFor(v, kind, options).find((a) => a.id !== "rename");
    if (first) run(v, first);
  }

  function rename(v, name) {
    renaming = null;
    if (progress || pending) return;
    const a = actionsFor(v, kind, options).find((x) => x.id === "rename");
    if (a) send(v.plate, a, name);
  }

  onMount(() => {
    const off = onNuiMessage((msg) => {
      if (msg.action === "open") open(msg);
      else if (msg.action === "update") {
        vehicles = msg.vehicles || [];
        if (msg.options) options = msg.options;
        pending = null;
        menu = null;
      } else if (msg.action === "close") close(false);
    });
    if (!inGame) {
      document.body.style.background = "radial-gradient(circle at 30% 20%, #4b5a6e, #1d232c)";
      open(mockOpen());
    }
    return off;
  });

  function keydown(e) {
    if (e.key !== "Escape" || !shown) return;
    if (renaming) renaming = null;
    else if (progress) cancelProgress();
    else if (menu) menu = null;
    else close();
  }

  function clickAway(e) {
    if (menu && !e.target.closest(".context-menu")) menu = null;
  }
</script>

<svelte:window onkeydown={keydown} onclick={clickAway} oncontextmenu={(e) => e.preventDefault()} />

<div id="raven-wrapper" class:shown>
  <div id="raven-app">
    <div class="raven-header">
      <iconify-icon class="icon" icon={kind === "pound" ? "mdi:tow-truck" : "mdi:garage-variant"}></iconify-icon>
      <div class="label">{String(title).toUpperCase()}</div>
      <div class="stats">
        <span>{t.count.replace("%d", vehicles.length)}</span>
        <span class="dot"></span>
        <span class="ready">{t.ready.replace("%d", readyCount)}</span>
      </div>
      <div class="tabs">
        <button class:active={filter === "all"} onclick={() => (filter = "all")}>{t.all}</button>
        <button class:active={filter === "fav"} onclick={() => (filter = "fav")}>
          <iconify-icon icon="mdi:star"></iconify-icon>{t.favorites}
        </button>
      </div>
      <button class="close" onclick={() => close()}>ESC</button>
    </div>
    <div class="raven-inventory">
      {#each list as v (v.plate)}
        <VehicleCard
          {v}
          {t}
          {images}
          favorite={favorites.has(v.plate)}
          onfavorite={toggleFavorite}
          ready={actionsFor(v, kind, options).length > 0}
          progress={progress?.plate === v.plate ? progress : pending === v.plate ? { action: "wait", value: 1 } : null}
          renaming={renaming === v.plate}
          onmenu={openMenu}
          onquick={quick}
          onrename={rename}
          oncancelrename={() => (renaming = null)}
        />
      {:else}
        <div class="empty">{t.empty}</div>
      {/each}
    </div>
  </div>
</div>

{#if menu}
  <div
    class="context-menu"
    bind:this={menuEl}
    style:left="{menu.left ?? menu.x}px"
    style:top="{menu.top ?? menu.y}px"
    style:visibility={menu.left == null ? "hidden" : "visible"}
  >
    {#each menu.actions as a (a.id + (a.value ?? ""))}
      <div class="input-items" onclick={() => run(menu.v, a)}>
        <span>{labelOf(a)}</span>
        {#if a.id !== "rename" || a.price > 0}<small>{priceOf(a)}</small>{/if}
      </div>
    {/each}
  </div>
{/if}
