<script>
  import { onMount } from "svelte";
  import { ui, defaultFilter, DEFAULT_LOCALE } from "./lib/state.svelte.js";
  import { fetchNui, onNuiMessage, inGame } from "./lib/nui.js";
  import { keyOf, patchList, replaceList, sortItems, matchesFilter, actionAllowed, isBlocked, imageOf, FALLBACK_IMAGE } from "./lib/items.js";
  import { mockMessages } from "./lib/mock.js";
  import ItemCard from "./components/ItemCard.svelte";
  import Hotbar from "./components/Hotbar.svelte";
  import ContextMenu from "./components/ContextMenu.svelte";
  import AmountDialog from "./components/AmountDialog.svelte";
  import KeyCard from "./components/KeyCard.svelte";
  import KeyMenu from "./components/KeyMenu.svelte";
  import KeyDialog from "./components/KeyDialog.svelte";

  const timers = {};
  let pending = null;
  let closing = false;
  let flashTimer = null;

  function view(list) {
    const q = ui.search.trim().toLowerCase();
    const favs = new Set(ui.favorites);
    return sortItems(
      list.filter((it) => matchesFilter(it, ui.filter) && (!q || String(it.label || it.name).toLowerCase().includes(q))),
      ui.config,
      favs,
    );
  }

  const primary = $derived(view(ui.items));
  const second = $derived(view(ui.sec));

  const KEYS = "keys";
  const showKeys = $derived(ui.keys !== null && !ui.secondary);
  const filters = $derived(
    showKeys ? [...ui.config.filters, { name: KEYS, label: ui.config.locale.keys, icon: "mdi:car-key" }] : ui.config.filters,
  );
  const onKeys = $derived(showKeys && ui.filter === KEYS);
  const keyList = $derived.by(() => {
    if (!ui.keys) return [];
    const q = ui.search.trim().toLowerCase();
    return ui.keys.list.filter(
      (k) => !q || [k.plate, k.label, k.display].some((s) => String(s || "").toLowerCase().includes(q)),
    );
  });

  $effect(() => {
    if (ui.filter === KEYS && !showKeys) ui.filter = defaultFilter();
  });

  function openKeyMenu(e, k) {
    ui.menu = null;
    ui.keyMenu = { x: e.clientX, y: e.clientY, k };
  }

  function keyAction(id, k) {
    ui.keyMenu = null;
    if (id === "info") {
      ui.keyDialog = { mode: "info", k, info: null };
      fetchNui("keyAction", { action: "info", plate: k.plate });
      return;
    }
    ui.keyDialog = { mode: id, k };
  }

  function sendKey(mode, k, value) {
    ui.keyDialog = null;
    fetchNui("keyAction", { action: mode, plate: k.plate, value });
  }

  function action(name, item) {
    fetchNui("action", { action: name, item });
  }

  function show() {
    closing = false;
    ui.shown = true;
    requestAnimationFrame(() => (ui.visible = true));
  }

  function close() {
    if (closing || !ui.shown) return;
    closing = true;
    ui.menu = null;
    ui.dialog = null;
    ui.keyMenu = null;
    ui.keyDialog = null;
    ui.drag = null;
    ui.visible = false;
    setTimeout(() => {
      ui.shown = false;
      ui.secondary = false;
      ui.sec = [];
      ui.block = null;
      ui.search = "";
      if (ui.config.resetFilter) ui.filter = defaultFilter();
      closing = false;
      fetchNui("close");
    }, 200);
  }

  function flashHotbar(ms) {
    ui.flash = true;
    clearTimeout(flashTimer);
    flashTimer = setTimeout(() => (ui.flash = false), ms);
  }

  function setShortcuts(list) {
    const rows = [[], []];
    for (const s of list || []) {
      if (s && s.item && (s.row === 1 || s.row === 2)) rows[s.row - 1][s.slot - 1] = s.item;
    }
    ui.shortcuts = rows;
  }

  const handlers = {
    init(d) {
      ui.config = { ...ui.config, ...d.config, locale: { ...DEFAULT_LOCALE, ...(d.config?.locale || {}) } };
      ui.filter = defaultFilter();
      if (d.favorites) ui.favorites = d.favorites;
      if (d.items) replaceList(ui.items, d.items);
    },
    open(d) {
      replaceList(ui.items, d.items);
      if (d.favorites) ui.favorites = d.favorites;
      ui.secondary = false;
      ui.block = null;
      ui.title = "";
      show();
    },
    secondary(d) {
      replaceList(ui.items, d.items);
      replaceList(ui.sec, d.sec);
      ui.block = d.block || null;
      ui.title = d.title || "";
      ui.label = d.label || ui.config.locale.player;
      ui.icon = d.icon || "material-symbols:personal-bag";
      if (d.favorites) ui.favorites = d.favorites;
      ui.secondary = true;
      show();
    },
    update(d) {
      replaceList(ui.items, d.items);
    },
    updateSecondary(d) {
      replaceList(ui.sec, d.sec);
      if (d.title) ui.title = d.title;
    },
    patch(d) {
      patchList(d.list === "sec" ? ui.sec : ui.items, d.set, d.del);
    },
    title(d) {
      if (d.title) ui.title = d.title;
    },
    close() {
      close();
    },
    shortcuts(d) {
      setShortcuts(d.data);
    },
    hotbar(d) {
      ui.row = d.row === 2 ? 2 : 1;
      if (!ui.shown) flashHotbar(d.mode === "switch" ? 1000 : 1500);
    },
    image(d) {
      if (d.src) ui.images[d.name] = d.src;
      else delete ui.images[d.name];
    },
    expiry(d) {
      ui.expiry = { offset: d.now ? Number(d.now) - Math.floor(Date.now() / 1000) : Number(d.offset) || 0, warn: Number(d.warn) || 86400, items: d.items || {}, weapon: d.weapon || {} };
      ui.now = Math.floor(Date.now() / 1000);
    },
    bound(d) {
      ui.bound = { items: d.data?.items || {}, weapon: d.data?.weapon || {} };
    },
    keys(d) {
      const k = d.data || {};
      ui.now = Math.floor(Date.now() / 1000);
      ui.keys = {
        list: Array.isArray(k.keys) ? k.keys : [],
        offset: (Number(k.now) || ui.now) - ui.now,
        images: k.images || {},
        rent: k.rent || {},
        transferFee: Number(k.transferFee) || 0,
      };
      if (ui.keyDialog) {
        const fresh = ui.keys.list.find((x) => x.plate === ui.keyDialog.k.plate);
        if (!fresh) ui.keyDialog = null;
        else ui.keyDialog.k = fresh;
      }
    },
    keyInfo(d) {
      if (ui.keyDialog?.mode === "info" && ui.keyDialog.k.plate === d.data?.plate) ui.keyDialog.info = d.data;
    },
  };

  function pick(e, payload) {
    if (e.button !== 0) return;
    ui.menu = null;
    pending = { payload, x: e.clientX, y: e.clientY };
  }

  function move(e) {
    if (ui.drag) {
      ui.drag.x = e.clientX;
      ui.drag.y = e.clientY;
      return;
    }
    if (pending && Math.hypot(e.clientX - pending.x, e.clientY - pending.y) > 4) {
      ui.drag = { ...pending.payload, x: e.clientX, y: e.clientY };
    }
  }

  function pack(item) {
    return { name: item.name, type: item.type || "items", label: item.label || item.name, category: item.category || "items" };
  }

  function drop(e) {
    const drag = ui.drag;
    pending = null;
    ui.drag = null;
    if (!drag) return;

    const target = document.elementFromPoint(e.clientX, e.clientY)?.closest("[data-drop]");
    const zone = target?.dataset.drop;

    if (drag.from === "slot") {
      if (zone === "slot") {
        const row = Number(target.dataset.row), slot = Number(target.dataset.slot);
        if (row === drag.row && slot === drag.slot) return;
        ui.shortcuts[drag.row - 1][drag.slot - 1] = undefined;
        ui.shortcuts[row - 1][slot - 1] = drag.item;
        action("shortcut_move", { from: { row: drag.row, slot: drag.slot }, to: { row, slot }, item: pack(drag.item) });
      } else {
        ui.shortcuts[drag.row - 1][drag.slot - 1] = undefined;
        action("shortcut_remove", { row: drag.row, slot: drag.slot });
      }
      return;
    }

    if (ui.secondary && isBlocked(ui.block, drag.item)) return;

    if (zone === "slot" && drag.from === "primary") {
      if (!actionAllowed(ui.config, "shortcut", drag.item)) return;
      const row = Number(target.dataset.row), slot = Number(target.dataset.slot);
      ui.shortcuts[row - 1][slot - 1] = pack(drag.item);
      action("shortcut", { row, slot, item: pack(drag.item) });
    } else if (zone === "primary" && drag.from === "second") {
      ui.dialog = { mode: "take", item: drag.item };
    } else if (zone === "second" && drag.from === "primary") {
      ui.dialog = { mode: "put", item: drag.item };
    }
  }

  function openMenu(e, item) {
    ui.menu = { x: e.clientX, y: e.clientY, item };
  }

  async function toggleFavorite(item) {
    const key = keyOf(item);
    ui.favorites = ui.favorites.includes(key) ? ui.favorites.filter((k) => k !== key) : [...ui.favorites, key];
    const res = await fetchNui("favorite", { key });
    if (res && Array.isArray(res.favorites)) ui.favorites = res.favorites;
  }

  function menuAction(id, item) {
    ui.menu = null;
    if (id === "favorite") return toggleFavorite(item);
    if (id === "use") return action("use", item);
    ui.dialog = { mode: id, item };
  }

  function cancelCountdown(key) {
    clearInterval(timers[key]);
    delete timers[key];
    delete ui.countdowns[key];
  }

  function startCountdown(item, amount, seconds) {
    const key = keyOf(item);
    if (timers[key]) return;
    ui.countdowns[key] = seconds;
    timers[key] = setInterval(() => {
      const left = (ui.countdowns[key] ?? 0) - 1;
      if (left <= 0) {
        cancelCountdown(key);
        action("drop", { ...pack(item), amount });
      } else {
        ui.countdowns[key] = left;
      }
    }, 1000);
  }

  function confirmDialog(mode, item, amount, id) {
    ui.dialog = null;
    const wait = mode === "drop" ? Number(ui.config.dropCountdown?.[item.name]) : 0;
    if (wait > 0) return startCountdown(item, amount, wait);
    action(mode, { ...pack(item), amount, id });
  }

  function switchRow() {
    ui.row = ui.row === 1 ? 2 : 1;
    fetchNui("shortcutRow", { row: ui.row });
  }

  function keydown(e) {
    if (e.key !== "Escape" || !ui.shown) return;
    if (ui.menu) return (ui.menu = null);
    if (ui.keyMenu) return (ui.keyMenu = null);
    if (ui.dialog) return (ui.dialog = null);
    if (ui.keyDialog) return (ui.keyDialog = null);
    close();
  }

  function outside(e) {
    if (ui.menu && !e.target.closest(".context-menu")) ui.menu = null;
    if (ui.keyMenu && !e.target.closest(".context-menu") && !e.target.closest(".key-card")) ui.keyMenu = null;
  }

  onMount(() => {
    const off = onNuiMessage((d) => handlers[d.action]?.(d));
    if (!inGame) mockMessages().forEach((m) => handlers[m.action]?.(m));
    const clock = setInterval(() => (ui.now = Math.floor(Date.now() / 1000)), 15000);
    return () => {
      off();
      clearInterval(clock);
    };
  });
</script>

<svelte:window onpointermove={move} onpointerup={drop} onkeydown={keydown} onpointerdown={outside} />

<Hotbar fake onpick={pick} onswitch={switchRow} />

{#if ui.shown}
  <div id="raven-wrapper" class:active={ui.secondary} style="opacity:{ui.visible ? 1 : 0};transition-duration:{ui.visible ? 'var(--dur)' : 'var(--dur-fast)'}">
    {#if ui.config.slots > 0}
      <Hotbar onpick={pick} onswitch={switchRow} />
    {/if}
    <div id="raven-inventory-frame">
      <div id="raven-inventory-body">
        <div id="raven-title">
          <div id="raven-templar">
            <div class="box"><div class="icon"><iconify-icon id="icon-inventory" icon={ui.icon}></iconify-icon></div></div>
            <div class="name">
              <span class="inventory_span">{ui.config.locale.title}</span>
              <span class="carstorage_span">{ui.label}</span>
            </div>
            <div class="des"><span id="des-inventory">{ui.title}</span></div>
          </div>
          <div id="raven-filter" class="middle">
            {#each filters as f (f.name)}
              <div class="filter" class:active={ui.filter === f.name} role="button" tabindex="-1" onclick={() => (ui.filter = f.name)}>
                {#if f.icon}<iconify-icon icon={f.icon}></iconify-icon>{/if}
                <div class="fonted">{f.label}</div>
              </div>
            {/each}
          </div>
          <div id="raven-search-frame">
            <div id="raven-search-content">
              <input id="raven-search-text" type="text" placeholder={ui.config.locale.search} bind:value={ui.search} />
              <div id="raven-icon"><iconify-icon icon="f7:search"></iconify-icon></div>
            </div>
          </div>
        </div>
        <div id="raven-inventory-content">
          {#if onKeys}
            <div class="raven-primary">
              {#each keyList as k (k.plate)}
                <KeyCard {k} onmenu={openKeyMenu} />
              {:else}
                <div class="keys-empty">{ui.config.locale.keys_empty}</div>
              {/each}
            </div>
          {:else}
            <div class="raven-primary" data-drop="primary">
              {#each primary as item (keyOf(item))}
                <ItemCard {item} from="primary" onpick={pick} onmenu={openMenu} oncancel={cancelCountdown} />
              {/each}
            </div>
          {/if}
          {#if ui.secondary}
            <div class="raven-second" data-drop="second">
              {#each second as item (keyOf(item))}
                <ItemCard {item} from="second" onpick={pick} onmenu={openMenu} oncancel={cancelCountdown} />
              {/each}
            </div>
          {/if}
        </div>
      </div>
    </div>
  </div>
{/if}

<ContextMenu onaction={menuAction} />
<AmountDialog onconfirm={confirmDialog} />
<KeyMenu onaction={keyAction} />
<KeyDialog onsend={sendKey} onretry={(k) => keyAction("info", k)} onclose={() => (ui.keyDialog = null)} />

{#if ui.drag}
  <div class="drag-ghost" style="left:{ui.drag.x}px;top:{ui.drag.y}px">
    <img src={imageOf(ui.config, ui.images, ui.drag.item)} alt="" onerror={(e) => (e.currentTarget.src = FALLBACK_IMAGE)} />
  </div>
{/if}

<style>
  .drag-ghost {
    position: fixed;
    z-index: 10000;
    pointer-events: none;
    width: calc(72 * var(--px-to-vh));
    height: calc(72 * var(--px-to-vh));
    transform: translate(-50%, -50%);
    border-radius: calc(9 * var(--px-to-vh));
    background: rgba(11, 12, 26, 0.75);
    outline: calc(1 * var(--px-to-vh)) solid rgba(10, 175, 251, 0.45);
    display: flex;
    align-items: center;
    justify-content: center;
  }
  .keys-empty {
    width: 100%;
    padding-top: calc(40 * var(--px-to-vh));
    text-align: center;
    font-family: "Noto Sans Thai";
    font-size: calc(11 * var(--px-to-vh));
    color: rgba(255, 255, 255, 0.4);
  }
  .drag-ghost img {
    width: 80%;
    height: 80%;
    object-fit: contain;
  }
</style>
