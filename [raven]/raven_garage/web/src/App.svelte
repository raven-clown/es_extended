<script>
  import { applyLook } from "./lib/look.js";
  import { onMount, tick } from "svelte";
  import VehicleCard from "./components/VehicleCard.svelte";
  import RentDialog from "./components/RentDialog.svelte";
  import RentOffer from "./components/RentOffer.svelte";
  import Tabs from "./components/Tabs.svelte";
  import SubtleNumber from "./components/SubtleNumber.svelte";
  import Icon from "./components/Icon.svelte";
  import { fetchNui, onNuiMessage, inGame } from "./lib/nui.js";
  import { sortVehicles, actionsFor, reconcile, actionLabel, actionPrice, showPrice, matches, groupsOf, inTab, sc } from "./lib/vehicles.js";
  import { shuffle, tileIn, tileOut, fade, cssMs } from "./lib/motion.js";
  import { mockOpen, mockLocale, mockOffer } from "./lib/mock.js";

  const ACTION_ICON = {
    spawn: "play",
    refuel: "fuel",
    repair: "wrench",
    trunk: "trunk",
    rename: "pencil",
    rent: "key",
    retrieve: "tow",
    retrieve_repair: "wrench",
    send: "arrow",
  };

  let shown = $state(false);
  let phase = $state("");
  let kind = $state("garage");
  let title = $state("");
  let vehicles = $state([]);
  let options = $state({});
  let images = $state({});
  let delay = $state(3000);
  let levels = $state({ low: 25, mid: 60 });
  let t = $state(mockLocale);

  let menu = $state(null);
  let menuEl = $state(null);
  let menuPos = $state({ left: 0, top: 0, origin: "top-left" });
  let menuPhase = $state("");
  let menuKey = $state(0);
  let progress = $state(null);
  let renaming = $state(null);
  let pending = $state(null);
  let favorites = $state(new Set());
  let filter = $state("all");
  let query = $state("");
  let meta = $state({ warn: 86400, rent: null });
  let offset = $state(0);
  let clock = $state(Math.floor(Date.now() / 1000));
  let renting = $state(null);
  let rentV = $state(null);
  let offer = $state(null);
  let offerKeep = $state(null);
  let offerT = $state(mockLocale);
  let offerImages = $state({});
  let revealed = $state(false);
  let skelPulse = $state(false);
  const now = $derived(clock + offset);

  let frame = 0;
  let pendingTimer = 0;
  let phaseTimer = 0;
  let phaseFrame = 0;
  let menuTimer = 0;
  let revealTimer = 0;
  let firstOpen = true;
  const settledPlates = new Set();
  let settleNeed = 0;
  let revealStart = 0;

  function setMeta(m) {
    if (!m) return;
    meta = m;
    clock = Math.floor(Date.now() / 1000);
    if (m.now) offset = m.now - clock;
  }

  const actionMap = $derived(new Map(vehicles.map((v) => [v.plate, actionsFor(v, kind, options)])));
  const sorted = $derived(sortVehicles(vehicles, kind, options, favorites));
  const readyCount = $derived(vehicles.filter((v) => actionMap.get(v.plate)?.length > 0).length);
  const favCount = $derived(vehicles.filter((v) => favorites.has(v.plate)).length);
  const list = $derived(
    sorted.filter((v) => {
      if (!inTab(v, filter, favorites, actionMap.get(v.plate)?.length > 0)) return false;
      return matches(v, query.trim());
    })
  );
  const countParts = $derived(sc(t.count).split("%d"));
  const readyParts = $derived(sc(t.ready).split("%d"));
  const readyWord = $derived(sc(String(t.ready).replace("%d", "").trim()));
  const groups = $derived(groupsOf(vehicles));
  const other = $derived(t.second?.[kind] ?? "");
  const headIcon = $derived(filter === "fav" ? "star-fill" : filter === "ready" ? "play" : filter.startsWith("group:") ? "group" : kind === "pound" ? "tow" : "garage");
  const tabs = $derived([
    { id: "all", label: sc(t.all), count: vehicles.length },
    ...(groups.length ? [{ id: "mine", label: sc(t.mine), count: vehicles.filter((v) => v.role !== "group").length }] : []),
    ...groups.map((g) => ({ id: `group:${g.name}`, label: g.name, icon: "group", count: g.count })),
    { id: "ready", label: readyWord.charAt(0).toUpperCase() + readyWord.slice(1), count: readyCount },
    { id: "fav", label: sc(t.favorites), icon: "star-fill", count: favCount },
  ]);

  $effect(() => {
    if (!tabs.some((x) => x.id === filter)) filter = "all";
  });

  function toggleFavorite(v, on) {
    const next = new Set(favorites);
    if (on) next.add(v.plate);
    else next.delete(v.plate);
    favorites = next;
    fetchNui("favorite", { plate: v.plate, on });
  }

  function cancelProgress() {
    cancelAnimationFrame(frame);
    progress = null;
  }

  function reset() {
    cancelProgress();
    clearTimeout(pendingTimer);
    closeMenu(true);
    renaming = null;
    renting = null;
    pending = null;
  }

  function startReveal() {
    if (!firstOpen) return;
    firstOpen = false;
    revealed = false;
    skelPulse = true;
    settledPlates.clear();
    settleNeed = Math.min(8, list.length);
    revealStart = performance.now();
    clearTimeout(revealTimer);
    revealTimer = setTimeout(finishReveal, 900);
    if (settleNeed === 0) finishReveal();
  }

  function finishReveal() {
    if (revealed) return;
    clearTimeout(revealTimer);
    const wait = Math.max(0, 320 - (performance.now() - revealStart));
    revealTimer = setTimeout(() => (revealed = true), wait);
  }

  function onsettle(plate) {
    if (revealed) return;
    settledPlates.add(plate);
    if (settledPlates.size >= settleNeed) finishReveal();
  }

  function setShown(on) {
    clearTimeout(phaseTimer);
    cancelAnimationFrame(phaseFrame);
    shown = on;
    if (on) {
      phaseFrame = requestAnimationFrame(() => {
        phaseFrame = requestAnimationFrame(() => (phase = "is-open"));
      });
    } else {
      phase = "is-closing";
      phaseTimer = setTimeout(() => (phase = ""), cssMs("--modal-close-dur", 150));
    }
  }

  function open(msg) {
    reset();
    t = msg.locale || t;
    images = msg.images || {};
    delay = msg.delay ?? 3000;
    if (msg.levels) levels = { ...levels, ...msg.levels };
    kind = msg.data.kind;
    title = msg.data.title;
    vehicles = msg.data.vehicles || [];
    options = msg.data.options || {};
    setMeta(msg.data.meta || msg.meta);
    favorites = new Set(Array.isArray(msg.favorites) ? msg.favorites : []);
    if (filter === "fav" && !vehicles.some((v) => favorites.has(v.plate))) filter = "all";
    startReveal();
    setShown(true);
  }

  function close(tell = true) {
    if (!shown) return;
    reset();
    setShown(false);
    if (tell) fetchNui("close");
  }

  function send(plate, a, value) {
    pending = plate;
    clearTimeout(pendingTimer);
    pendingTimer = setTimeout(() => (pending = null), inGame ? 5000 : 400);
    fetchNui("action", { action: a.id, plate, value: value ?? a.value });
  }

  function run(v, a) {
    closeMenu();
    if (pending || renting || progress?.plate === v.plate) return;
    if (progress) cancelProgress();
    renaming = null;
    if (a.id === "rename") {
      renaming = v.plate;
      return;
    }
    if (a.id === "rent") {
      rentV = v;
      renting = v;
      return;
    }
    const wait = Number(typeof delay === "object" ? delay[a.id] ?? delay.default : delay) || 0;
    if (wait <= 0) return send(v.plate, a);
    const start = performance.now();
    progress = { plate: v.plate, action: a.id, target: a.target, value: 0 };
    const step = (time) => {
      if (!progress) return;
      const value = Math.min(1, (time - start) / wait);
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

  async function openMenu(at, v) {
    if (pending || progress?.plate === v.plate) return;
    renaming = null;
    clearTimeout(menuTimer);
    menuPhase = "";
    if (menu) menuKey++;
    menu = { v, actions: actionMap.get(v.plate) || [], at };
    await tick();
    if (!menuEl || !menu) return;
    const w = menuEl.offsetWidth;
    const h = menuEl.offsetHeight;
    const pad = 8;
    let left = at.align === "right" ? at.x - w : at.x;
    let top = at.y;
    let h1 = at.align === "right" ? "right" : "left";
    let v1 = "top";
    if (left + w > window.innerWidth - pad) {
      left = at.x - w;
      h1 = "right";
    }
    if (top + h > window.innerHeight - pad) {
      top = Math.max(pad, (at.align === "right" ? at.y - 6 - 34 : at.y) - h);
      v1 = "bottom";
    }
    left = Math.max(pad, left);
    menuPos = { left, top, origin: `${v1}-${h1}` };
    requestAnimationFrame(() => {
      if (menu) menuPhase = "is-open";
    });
  }

  function closeMenu(instant = false) {
    if (!menu) return;
    clearTimeout(menuTimer);
    if (instant) {
      menu = null;
      menuPhase = "";
      return;
    }
    menuPhase = "is-closing";
    menuTimer = setTimeout(() => {
      menu = null;
      menuPhase = "";
    }, cssMs("--dropdown-close-dur", 150));
  }

  function rename(v, name) {
    renaming = null;
    if (progress || pending) return;
    const a = actionMap.get(v.plate)?.find((x) => x.id === "rename");
    if (a) send(v.plate, a, name);
  }

  function sendRent(v, value) {
    renting = null;
    if (progress || pending) return;
    const a = actionMap.get(v.plate)?.find((x) => x.id === "rent");
    if (a) send(v.plate, a, value);
  }

  function setOffer(o) {
    offer = o;
    if (o) offerKeep = o;
  }

  function answer(accept) {
    if (!offer) return;
    fetchNui("rentAnswer", { id: offer.id, accept });
    setOffer(null);
  }

  onMount(() => {
    const off = onNuiMessage((msg) => {
      applyLook(msg.look);
      if (msg.action === "open") open(msg);
      else if (msg.action === "update") {
        vehicles = reconcile(vehicles, msg.vehicles || [], (v) => v.plate);
        if (msg.options) options = msg.options;
        setMeta(msg.meta);
        pending = null;
        closeMenu();
      } else if (msg.action === "close") close(false);
      else if (msg.action === "offer") {
        offerT = msg.locale || offerT;
        offerImages = msg.images || offerImages;
        setOffer(msg.offer);
      } else if (msg.action === "offerClosed" && offer?.id === msg.id) setOffer(null);
    });
    if (!inGame) {
      document.body.style.background = "radial-gradient(circle at 30% 20%, #4b5a6e, #1d232c)";
      open(mockOpen());
      if (new URLSearchParams(location.search).has("offer")) setOffer(mockOffer);
    }
    const tickTimer = setInterval(() => (clock = Math.floor(Date.now() / 1000)), 15000);
    return () => {
      off();
      clearInterval(tickTimer);
    };
  });

  function keydown(e) {
    if (e.key !== "Escape") return;
    if (offer && !shown) return answer(false);
    if (!shown) return;
    if (renting) renting = null;
    else if (renaming) renaming = null;
    else if (progress) cancelProgress();
    else if (menu && menuPhase !== "is-closing") closeMenu();
    else close();
  }

  function searchKey(e) {
    if (e.key === "Escape" && query) {
      e.stopPropagation();
      query = "";
    } else if (e.key === "Escape") {
      e.currentTarget.blur();
    }
  }

  function clickAway(e) {
    if (menu && !e.target.closest(".menu")) closeMenu();
  }
</script>

<svelte:window onkeydown={keydown} onclick={clickAway} oncontextmenu={(e) => e.preventDefault()} />

<svg class="paint" aria-hidden="true">
  <linearGradient id="car-body" x2="0.35" y2="1">
    <stop offset="0" stop-color="#dfe8f7" stop-opacity="0.5" />
    <stop offset="0.45" stop-color="#8b98b3" stop-opacity="0.34" />
    <stop offset="1" stop-color="#2a3246" stop-opacity="0.72" />
  </linearGradient>
</svg>

<div class="stage" class:shown class:live={phase !== ""}>
  <div class="scrim" class:on={phase === "is-open"}></div>
  <div class="t-modal whole {phase}">
    <div class="top">
      <h1 class="r-name"><span>{title}</span>{#if other}<span>{other}</span>{/if}</h1>
      <button class="r-pill close-btn" onclick={() => close()} aria-label="Close"><kbd>ESC</kbd><Icon name="x" /></button>
    </div>
    <div class="r-win r-lit frame">
      <header class="head">
        <i class="r-disc" style="--size:42">
          {#key headIcon}<span class="head-icon" in:fade={{ duration: 250 }} out:fade={{ duration: 150 }}><Icon name={headIcon} /></span>{/key}
        </i>
        <div class="r-head head-titles">
          <h2 class="r-blue">{tabs.find((x) => x.id === filter)?.label ?? ""}</h2>
          <div class="head-counts">
            <span>{countParts[0]}<SubtleNumber value={vehicles.length} />{countParts[1] ?? ""}</span>
            <span class="sep"></span>
            <span class="ready">{readyParts[0]}<SubtleNumber value={readyCount} />{readyParts[1] ?? ""}</span>
          </div>
        </div>
        <div class="head-tools">
          <Tabs items={tabs} value={filter} onchange={(id) => (filter = id)} />
          <label class="search r-pill" class:has={query}>
            <input bind:value={query} placeholder={t.search || "Search plate or name"} spellcheck="false" onkeydown={searchKey} />
            <button class="search-clear" tabindex="-1" aria-label="Clear" onclick={() => (query = "")}><Icon name="x" /></button>
            <span class="r-knob"><Icon name="search" /></span>
          </label>
        </div>
      </header>

      <div class="t-skel r-well body" class:is-revealed={revealed}>
        <div class="t-skel-skeleton skel-grid" class:is-pulsing={skelPulse} aria-hidden="true">
          {#each Array(8) as _, i (i)}
            <div class="skel-card r-card">
              <div class="sk sk-title"></div>
              <div class="sk sk-line"></div>
              <div class="sk sk-media"></div>
              <div class="sk sk-line w70"></div>
              <div class="sk sk-rings"></div>
              <div class="sk sk-tyres"></div>
              <div class="sk sk-trunk"></div>
              <div class="sk sk-btn"></div>
            </div>
          {/each}
        </div>
        <div class="t-skel-content scroller" class:hold={!revealed}>
          <div class="grid">
            {#each list as v (v.plate)}
              <div class="cell" animate:shuffle in:tileIn out:tileOut>
                <VehicleCard
                  {v}
                  {t}
                  {images}
                  actions={actionMap.get(v.plate) || []}
                  favorite={favorites.has(v.plate)}
                  onfavorite={toggleFavorite}
                  progress={progress?.plate === v.plate ? progress : pending === v.plate ? { action: "wait", value: 1 } : null}
                  renaming={renaming === v.plate}
                  {now}
                  warn={meta.warn || 86400}
                  {levels}
                  onmenu={openMenu}
                  onrun={run}
                  onrename={rename}
                  oncancelrename={() => (renaming = null)}
                  {onsettle}
                />
              </div>
            {/each}
          </div>
          {#if list.length === 0}
            <div class="empty" in:fade={{ duration: 250, delay: 150 }} out:fade={{ duration: 150 }}>
              <i class="r-disc off" style="--size:62"><Icon name={query ? "search" : filter === "fav" ? "star" : "car"} /></i>
              <div class="empty-title">{query ? (t.no_match || 'No match for "%s"').replace("%s", () => query.trim()) : sc(t.empty)}</div>
              {#if query || filter !== "all"}
                <button
                  class="r-pill"
                  onclick={() => {
                    query = "";
                    filter = "all";
                  }}>{sc(t.all)}</button
                >
              {/if}
            </div>
          {/if}
        </div>
      </div>
    </div>
  </div>
  <i class="r-shards" class:on={phase === "is-open"}></i>
</div>

{#if menu}
  {#key menuKey}
  <div
    class="t-dropdown r-win menu {menuPhase}"
    data-origin={menuPos.origin}
    bind:this={menuEl}
    style:left="{menuPos.left}px"
    style:top="{menuPos.top}px"
  >
    <div class="menu-head">
      <span class="menu-name">{menu.v.name || menu.v.label}</span>
      <span class="plate-tag">{menu.v.plate}</span>
    </div>
    {#each menu.actions as a (a.id + (a.value ?? ""))}
      <button class="menu-item" onclick={() => run(menu.v, a)}>
        <span class="r-disc off mi-icon" style="--size:26"><Icon name={ACTION_ICON[a.id] || "arrow"} /></span>
        <span class="mi-label">{actionLabel(a, t)}</span>
        {#if showPrice(a)}<small class:free={!(a.price > 0)}>{actionPrice(a, t)}</small>{/if}
      </button>
    {/each}
  </div>
  {/key}
{/if}

<RentDialog open={!!renting && shown} v={rentV} {t} rent={meta.rent} onsend={sendRent} oncancel={() => (renting = null)} />

<RentOffer open={!!offer} offer={offerKeep} t={offerT} images={offerImages} onanswer={answer} />
