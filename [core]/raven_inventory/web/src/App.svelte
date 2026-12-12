<script>
  import { onMount } from "svelte";
  import { ui, defaultFilter, DEFAULT_LOCALE } from "./lib/state.svelte.js";
  import { fetchNui, onNuiMessage, inGame } from "./lib/nui.js";
  import { keyOf, sortItems, matchesFilter, actionAllowed, isBlocked, imageOf, FALLBACK_IMAGE } from "./lib/items.js";
  import { mockMessages } from "./lib/mock.js";
  import ItemCard from "./components/ItemCard.svelte";
  import Hotbar from "./components/Hotbar.svelte";
  import ContextMenu from "./components/ContextMenu.svelte";
  import AmountDialog from "./components/AmountDialog.svelte";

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
    }, 260);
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
      if (d.items) ui.items = d.items;
    },
    open(d) {
      ui.items = d.items || [];
      if (d.favorites) ui.favorites = d.favorites;
      ui.secondary = false;
      ui.block = null;
      ui.title = "";
      show();
    },
    secondary(d) {
      ui.items = d.items || [];
      ui.sec = d.sec || [];
      ui.block = d.block || null;
      ui.title = d.title || "";
      ui.label = d.label || ui.config.locale.player;
      ui.icon = d.icon || "material-symbols:personal-bag";
      if (d.favorites) ui.favorites = d.favorites;
      ui.secondary = true;
      show();
    },
    update(d) {
      ui.items = d.items || [];
    },
    updateSecondary(d) {
      ui.sec = d.sec || [];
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
    if (ui.dialog) return (ui.dialog = null);
    close();
  }

  function outside(e) {
    if (ui.menu && !e.target.closest(".context-menu")) ui.menu = null;
  }

  onMount(() => {
    const off = onNuiMessage((d) => handlers[d.action]?.(d));
    if (!inGame) mockMessages().forEach((m) => handlers[m.action]?.(m));
    return off;
  });
</script>

<svelte:window onpointermove={move} onpointerup={drop} onkeydown={keydown} onpointerdown={outside} />

<Hotbar fake onpick={pick} onswitch={switchRow} />

{#if ui.shown}
  <div id="raven-wrapper" class:active={ui.secondary} style="opacity:{ui.visible ? 1 : 0};transition:opacity 260ms cubic-bezier(.2,.8,.2,1)">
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
            {#each ui.config.filters as f (f.name)}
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
          <div class="raven-primary" data-drop="primary">
            {#each primary as item (keyOf(item))}
              <ItemCard {item} from="primary" onpick={pick} onmenu={openMenu} oncancel={cancelCountdown} />
            {/each}
          </div>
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
    border-radius: calc(12 * var(--px-to-vh));
    background: rgba(11, 12, 26, 0.75);
    outline: calc(1 * var(--px-to-vh)) solid #fb0a0a60;
    display: flex;
    align-items: center;
    justify-content: center;
  }
  .drag-ghost img {
    width: 80%;
    height: 80%;
    object-fit: contain;
  }
</style>
