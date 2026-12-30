<script>
  import { applyLook } from "./lib/look.js";
  import { onMount, tick } from "svelte";
  import { ui, defaultFilter, DEFAULT_LOCALE } from "./lib/state.svelte.js";
  import { fetchNui, onNuiMessage, inGame } from "./lib/nui.js";
  import { keyOf, favOf, nameOf, patchList, replaceList, sortItems, matchesFilter, imagesOf, sc, carried, actionAllowed } from "./lib/items.js";
  import { pieceOf, watchPieces } from "./lib/uses.js";
  import { accepts, zoneKey } from "./lib/drag.js";
  import { actionOf, allOf, amountFor, boxOf, clickOf, destination, keyIs, moveRefusal, paneOf, sendToAfter } from "./lib/moves.js";
  import { pageOf } from "./lib/vaults.js";
  import { shuffle, tileIn, tileOut, fadeBlur, fly } from "./lib/motion.js";
  import { glyphOf, iconName } from "./lib/icons.js";
  import { cssMs } from "./lib/presence.svelte.js";
  import { mockMessages, mockPieces } from "./lib/mock.js";
  import ItemGrid from "./components/ItemGrid.svelte";
  import Hotbar from "./components/Hotbar.svelte";
  import PaneHead from "./components/PaneHead.svelte";
  import Segmented from "./components/Segmented.svelte";
  import { sideways } from "./lib/scroll.js";
  import ContextMenu from "./components/ContextMenu.svelte";
  import AmountDialog from "./components/AmountDialog.svelte";
  import KeyCard from "./components/KeyCard.svelte";
  import KeyMenu from "./components/KeyMenu.svelte";
  import KeyDialog from "./components/KeyDialog.svelte";
  import Picture from "./components/Picture.svelte";
  import Icon from "./components/Icon.svelte";
  import Tooltip from "./components/Tooltip.svelte";
  import BoxPane from "./components/BoxPane.svelte";
  import { tip, tooltip } from "./lib/tip.svelte.js";

  const KEYS = "keys";
  const timers = {};
  const waits = {};
  let uid = 0;
  let dropped = 0;
  let pending = null;
  let flashTimer = null;
  let frame = $state();
  let ghostCard = $state();
  let itemFilter = $state("all");

  const t = $derived(ui.config.locale);

  $effect.pre(() => {
    if (ui.filter !== KEYS) itemFilter = ui.filter;
  });

  function view(list, filter) {
    const q = ui.search.trim().toLowerCase();
    const favs = new Set(ui.favorites);
    return sortItems(
      list.filter((it) => matchesFilter(it, filter) && (!q || String(it.label || it.name).toLowerCase().includes(q))),
      ui.config,
      favs,
      ui.pieces,
    );
  }

  const primary = $derived(view(ui.items, itemFilter));

  const panes = $derived(
    ui.secondary
      ? [1, 2]
          .map((slot) => ({ slot, pane: paneOf(slot), box: ui.boxes[slot - 1] || null, picker: ui.picker?.slot === slot ? ui.picker : null }))
          .filter((p) => p.box || p.picker)
      : [],
  );
  // Trunks and searches have nothing to show below the items
  const foot = $derived(ui.secondary && (!!ui.picker || ui.boxes.length > 1 || ui.boxes.some((b) => b.all || (b.info && help.length))));
  const storeTo = $derived(destination("primary", ui.sendTo, ui.boxes));
  const storeBox = $derived(storeTo ? boxOf(ui.boxes, storeTo) : null);
  const storable = $derived(storeBox?.all ? allFrom("primary") : []);
  const places = $derived(
    ["primary", "second", "third"].map((pane, i) => ({
      name: pane,
      label: nameOfPane(pane),
      key: ui.config.moveKeys?.[["bag", "first", "second"][i]] || undefined,
      icon: i ? iconName(ui.boxes[i - 1]?.icon, "vault") : "bag",
    })),
  );
  const help = $derived(
    [["shift", "Shift"], ["ctrl", "Ctrl"], ["alt", "Alt"]]
      .filter(([k]) => ["all", "half", "one"].includes(ui.config.clicks?.[k]))
      .map(([k, key]) => ({ key, text: t[`click_${ui.config.clicks[k]}`] })),
  );

  function nameOfPane(pane) {
    if (pane === "primary") return sc(t.title);
    const box = boxOf(ui.boxes, pane);
    return box ? box.info?.name || sc(box.label || t.storage) : "";
  }

  const showKeys = $derived(ui.keys !== null && !ui.secondary);
  const filters = $derived(
    (showKeys ? [...ui.config.filters, { name: KEYS, label: t.keys, icon: "key" }] : ui.config.filters).map((f) => ({
      ...f,
      label: sc(f.label),
    })),
  );
  const onKeys = $derived(showKeys && ui.filter === KEYS);
  const keyList = $derived.by(() => {
    if (!ui.keys) return [];
    const q = ui.search.trim().toLowerCase();
    return ui.keys.list.filter((k) => !q || [k.plate, k.label, k.display].some((s) => String(s || "").toLowerCase().includes(q)));
  });
  const carriedWeight = $derived(carried(ui.items));
  const searching = $derived(ui.search.trim().length > 0);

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

  async function show() {
    ui.closing = false;
    ui.visible = false;
    ui.shown = true;
    await tick();
    void frame?.offsetWidth;
    ui.visible = true;
  }

  function close() {
    if (ui.closing || !ui.shown) return;
    ui.closing = true;
    ui.menu = null;
    ui.dialog = null;
    ui.keyMenu = null;
    ui.keyDialog = null;
    ui.drag = null;
    ui.over = null;
    pending = null;
    tip.open = false;
    ui.visible = false;
    setTimeout(() => {
      ui.shown = false;
      ui.secondary = false;
      ui.boxes = [];
      ui.picker = null;
      ui.search = "";
      if (ui.config.resetFilter) ui.filter = defaultFilter();
      ui.closing = false;
      fetchNui("close");
    }, cssMs("--modal-close-dur", 150));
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

  function makeBox(b) {
    uid += 1;
    const items = [];
    patchList(items, b.items);
    return {
      ...b,
      uid,
      items,
      page: "items",
      people: null,
      history: { rows: [], names: [], person: null, act: null, more: false, loading: false, failed: false, asked: null, queued: null },
    };
  }

  const handlers = {
    init(d) {
      ui.config = { ...ui.config, ...d.config, locale: { ...DEFAULT_LOCALE, ...(d.config?.locale || {}) } };
      applyLook(d.config?.look);
      ui.filter = defaultFilter();
      if (d.favorites) ui.favorites = d.favorites;
      if (d.items) replaceList(ui.items, d.items);
    },
    me(d) {
      if (d.me) ui.me = d.me;
    },
    open(d) {
      replaceList(ui.items, d.items);
      if (d.me) ui.me = d.me;
      if (d.favorites) ui.favorites = d.favorites;
      ui.secondary = false;
      ui.boxes = [];
      ui.picker = null;
      show();
    },
    secondary(d) {
      replaceList(ui.items, d.items);
      if (d.me) ui.me = d.me;
      ui.boxes = (d.boxes || []).map(makeBox);
      ui.picker = d.picker ? { ...d.picker, slot: 1 } : null;
      ui.sendTo = "primary";
      ui.hovered = null;
      if (d.favorites) ui.favorites = d.favorites;
      ui.secondary = true;
      show();
    },
    box(d) {
      ui.boxes[Math.min(d.slot - 1, ui.boxes.length)] = makeBox(d.box);
      if (ui.picker?.slot === d.slot) ui.picker = null;
    },
    unbox(d) {
      ui.boxes.splice(d.slot - 1, 1);
      ui.sendTo = sendToAfter(ui.sendTo, d.slot);
      ui.hovered = null;
      if (ui.picker?.slot === 2) ui.picker = null;
      if (ui.dialog?.from) ui.dialog = null;
      ui.drag = null;
    },
    picker(d) {
      // Went back before the list was there
      if (!ui.picker && ui.boxes.length) return;
      ui.picker = { ...d.picker, slot: ui.picker?.slot || 1 };
    },
    info(d) {
      const box = ui.boxes[d.slot - 1];
      if (!box) return;
      box.info = d.info || null;
      if (d.label) box.label = d.label;
      if (d.slots !== undefined) box.slots = d.slots || null;
    },
    page(d) {
      const box = ui.boxes[d.slot - 1];
      if (!box) return;
      if (d.page === "people") box.people = d.data;
      else if (d.page === "history") gotHistory(box, d.data);
    },
    patch(d) {
      const list = d.list === "items" ? ui.items : ui.boxes[d.list === "sec2" ? 1 : 0]?.items;
      if (list) patchList(list, d.set, d.del);
    },
    title(d) {
      const box = ui.boxes[(d.slot || 1) - 1];
      if (box && d.title) box.title = d.title;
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

  function pack(item) {
    return { name: item.name, type: item.type || "items", label: item.label || item.name, category: item.category || "items" };
  }

  // A shortcut is for the item, whichever piece of it is next
  function shortcutOf(item) {
    return { ...pack(item), name: nameOf(item) };
  }

  function pick(e, payload) {
    if (e.button !== 0 || ui.drag) return;
    ui.menu = null;
    pending = { payload, x: e.clientX, y: e.clientY };
  }

  function zoneAt(e) {
    return document.elementFromPoint(e.clientX, e.clientY)?.closest("[data-drop]") || null;
  }

  function move(e) {
    const drag = ui.drag;
    if (drag) {
      if (drag.phase !== "drag") return;
      drag.x = e.clientX;
      drag.y = e.clientY;
      const k = zoneKey(zoneAt(e));
      if (k !== ui.over) ui.over = k;
      return;
    }
    if (pending && Math.hypot(e.clientX - pending.x, e.clientY - pending.y) > 4) {
      ui.drag = { ...pending.payload, x: e.clientX, y: e.clientY, phase: "drag" };
      pending = null;
    }
  }

  function sourceOf(drag) {
    if (drag.from === "slot") return document.querySelector(`.hotbar:not(.fake) [data-drop="slot"][data-row="${drag.row}"][data-slot="${drag.slot}"]`);
    if (drag.from === "key") return document.querySelector(`.key-card[data-plate="${CSS.escape(drag.item.name)}"]`);
    return document.querySelector(`.tile[data-from="${drag.from}"][data-key="${CSS.escape(keyOf(drag.item))}"]`);
  }

  async function settle(drag, el) {
    drag.phase = "land";
    const from = ghostCard?.getBoundingClientRect();
    const to = el?.getBoundingClientRect();
    if (from && to && to.width && from.width) {
      const dx = to.left + to.width / 2 - (from.left + from.width / 2);
      const dy = to.top + to.height / 2 - (from.top + from.height / 2);
      const s = 1.04 * Math.min(to.width / from.width, to.height / from.height);
      const end = `translate(${dx}px, ${dy}px) scale(${s})`;
      await fly(
        ghostCard,
        [
          { transform: "scale(1.04)", opacity: 1 },
          { transform: end, opacity: 1, offset: 0.75 },
          { transform: end, opacity: 0 },
        ],
        250,
      );
    } else {
      await fly(
        ghostCard,
        [
          { transform: "scale(1.04)", opacity: 1, filter: "blur(0px)" },
          { transform: "scale(0.96)", opacity: 0, filter: "blur(2px)" },
        ],
        150,
      );
    }
    if (ui.drag === drag) ui.drag = null;
  }

  function drop(e) {
    pending = null;
    const drag = ui.drag;
    if (!drag || drag.phase !== "drag") return;
    ui.over = null;
    dropped = Date.now();

    const target = zoneAt(e);
    const zone = target?.dataset.drop;

    if (drag.from === "slot") {
      if (zone === "slot") {
        const row = Number(target.dataset.row), slot = Number(target.dataset.slot);
        if (row !== drag.row || slot !== drag.slot) {
          ui.shortcuts[drag.row - 1][drag.slot - 1] = undefined;
          ui.shortcuts[row - 1][slot - 1] = drag.item;
          action("shortcut_move", { from: { row: drag.row, slot: drag.slot }, to: { row, slot }, item: pack(drag.item) });
        }
        return settle(drag, target);
      }
      ui.shortcuts[drag.row - 1][drag.slot - 1] = undefined;
      action("shortcut_remove", { row: drag.row, slot: drag.slot });
      return settle(drag, null);
    }

    if (!accepts(drag, zone)) return settle(drag, sourceOf(drag));

    if (zone === "slot") {
      const row = Number(target.dataset.row), slot = Number(target.dataset.slot);
      ui.shortcuts[row - 1][slot - 1] = shortcutOf(drag.item);
      action("shortcut", { row, slot, item: shortcutOf(drag.item) });
      return settle(drag, target);
    }
    // The keys that move a part on a click do the same on a drop
    const how = clickOf(e, ui.config.clicks);
    if (how) sendMove(drag.item, amountFor(drag.item, how), drag.from, zone);
    else ui.dialog = { mode: actionOf(drag.from, zone), item: drag.item, from: drag.from, to: zone };
    settle(drag, null);
  }

  function sendMove(item, amount, from, to) {
    const act = actionOf(from, to);
    if (!act || amount < 1) return;
    const box = boxOf(ui.boxes, act === "put" ? to : from);
    const target = act === "pass" ? boxOf(ui.boxes, to) : null;
    if (!box || (act === "pass" && !target)) return;
    action(act, { ...pack(item), amount, slot: item.slot, count: item.count, box: box.id, to: target?.id, part: box.part });
  }

  function quickMove(item, from, how) {
    pending = null;
    if (ui.drag || ui.dialog || Date.now() - dropped < 60) return;
    const to = destination(from, ui.sendTo, ui.boxes);
    if (!to || moveRefusal(ui.boxes, ui.bound, item, from, to)) return;
    sendMove(item, amountFor(item, how), from, to);
  }

  function allFrom(from) {
    const to = destination(from, ui.sendTo, ui.boxes);
    if (!to) return [];
    const list = from === "primary" ? ui.items : boxOf(ui.boxes, from)?.items || [];
    return allOf(view(list, itemFilter), { boxes: ui.boxes, bound: ui.bound, from, to, favorites: ui.favorites, rules: ui.config.storeAll });
  }

  // Nothing leaves a vault while a page or the list covers what is in it
  function showsItems(pane) {
    return paneOf(ui.picker?.slot) !== pane && pageOf(boxOf(ui.boxes, pane)) === "items";
  }

  function moveAll(from) {
    const to = destination(from, ui.sendTo, ui.boxes);
    const act = actionOf(from, to);
    const box = act && boxOf(ui.boxes, act === "put" ? to : from);
    if (!box?.all || ui.dialog || ui.drag || (from !== "primary" && !showsItems(from))) return;
    const list = allFrom(from);
    if (list.length) fetchNui("moveAll", { action: act, box: box.id, to: act === "pass" ? boxOf(ui.boxes, to).id : undefined, items: list });
  }

  function askPanel(id, act, data) {
    fetchNui("panel", { id, act, data });
  }

  function openList(slot) {
    ui.picker = { slot, loading: true, rows: [], new: [] };
    askPanel(ui.boxes[0].id, "list");
    clearTimeout(waits.list);
    waits.list = setTimeout(() => {
      if (ui.picker?.loading) ui.picker = null;
    }, 5000);
  }

  function askList(act, data) {
    const id = ui.picker?.id ?? ui.boxes[0]?.id;
    if (id != null) askPanel(id, act, data);
  }

  function ask(box, act, data) {
    if (act !== "history") return askPanel(box.id, act, data);
    // An answer does not say what it answers, so a new question waits for the last answer
    if (box.history.loading) box.history.queued = data;
    else askHistory(box, data);
    if (data.before === 0) {
      box.history.person = data.person;
      box.history.act = data.act;
    }
  }

  function askHistory(box, question) {
    const h = box.history;
    h.asked = question;
    h.queued = null;
    h.loading = true;
    h.failed = false;
    if (question.before === 0) {
      h.rows = [];
      h.more = false;
    }
    clearTimeout(waits[box.uid]);
    waits[box.uid] = setTimeout(() => {
      h.loading = false;
      h.failed = true;
    }, 5000);
    askPanel(box.id, "history", question);
  }

  function gotHistory(box, d) {
    const h = box.history;
    if (d.first) h.names = [];
    h.names = [...h.names, ...(d.names || [])];
    if (!h.loading && !h.failed) return;
    clearTimeout(waits[box.uid]);
    if (h.queued) return askHistory(box, h.queued);
    h.rows = h.asked.before === 0 ? d.rows || [] : [...h.rows, ...(d.rows || [])];
    h.more = !!d.more;
    h.loading = false;
    h.failed = false;
  }

  function quick(item, from) {
    const how = ui.config.doubleClick || {};
    pending = null;
    if (ui.drag || ui.dialog) return;
    ui.menu = null;
    if (ui.secondary) {
      const to = how.move ? destination(from, ui.sendTo, ui.boxes) : null;
      if (to && !moveRefusal(ui.boxes, ui.bound, item, from, to)) ui.dialog = { mode: actionOf(from, to), item, from, to };
      return;
    }
    if (how.use && item.type !== "accounts" && actionAllowed(ui.config, "use", item)) action("use", item);
  }

  let asked = 0;

  // The menu waits for what can be done with a piece, so it opens with all its rows
  async function openMenu(e, item) {
    const at = { x: e.clientX, y: e.clientY };
    asked += 1;
    const ticket = asked;
    ui.keyMenu = null;
    ui.menu = null;
    let works = [];
    if (pieceOf(ui.pieces, item.name)) {
      const late = new Promise((done) => setTimeout(done, 200, []));
      const answer = await Promise.race([fetchNui("itemWorks", { name: item.name }), late]);
      if (ticket !== asked || !ui.shown || ui.closing || ui.drag) return;
      works = Array.isArray(answer) ? answer : [];
    }
    ui.menu = { ...at, item, works };
  }

  async function toggleFavorite(item) {
    const key = favOf(item);
    const before = ui.favorites;
    ui.favorites = before.includes(key) ? before.filter((k) => k !== key) : [...before, key];
    const res = await fetchNui("favorite", { key });
    if (res && Array.isArray(res.favorites)) ui.favorites = res.favorites;
    else if (res && res.ok === false) ui.favorites = before;
  }

  function menuAction(id, item, value) {
    ui.menu = null;
    if (id === "favorite") return toggleFavorite(item);
    if (id === "use") return action("use", item);
    if (["refill", "repair", "upgrade"].includes(id)) return action(id, pack(item));
    if (value === undefined || value === "custom") {
      ui.dialog = { mode: id, item };
      return;
    }
    if (id === "drop") return confirmDialog("drop", item, Number(value));
    ui.dialog = { mode: id, item, amount: Number(value) };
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

  function confirmDialog(mode, item, amount, id, from, to) {
    ui.dialog = null;
    if (from) return sendMove(item, amount, from, to);
    const wait = mode === "drop" ? Number(ui.config.dropCountdown?.[nameOf(item)]) : 0;
    if (wait > 0) return startCountdown(item, amount, wait);
    action(mode, { ...pack(item), amount, id });
  }

  function switchRow() {
    ui.row = ui.row === 1 ? 2 : 1;
    fetchNui("shortcutRow", { row: ui.row });
  }

  function keydown(e) {
    if (e.key === "Tab" && ui.shown && !ui.closing) {
      if (ui.dialog || ui.keyDialog || e.target.closest?.("input")) return;
      e.preventDefault();
      if (ui.config.slots > 0 && !ui.secondary && !ui.drag) switchRow();
      return;
    }
    if (moveKey(e)) return e.preventDefault();
    if (e.key !== "Escape" || !ui.shown || ui.drag) return;
    if (ui.menu) return (ui.menu = null);
    if (ui.keyMenu) return (ui.keyMenu = null);
    if (ui.dialog) return (ui.dialog = null);
    if (ui.keyDialog) return (ui.keyDialog = null);
    if (ui.picker && ui.boxes.length) return (ui.picker = null);
    close();
  }

  function moveKey(e) {
    if (!ui.shown || ui.closing || !ui.boxes.length || ui.dialog || ui.drag || e.repeat || e.ctrlKey || e.altKey || e.metaKey || e.target.closest?.("input")) return false;
    const keys = ui.config.moveKeys || {};
    if (ui.boxes.length > 1) {
      const place = keyIs(e, keys.bag) ? "primary" : keyIs(e, keys.first) ? "second" : keyIs(e, keys.second) ? "third" : null;
      if (place) {
        ui.sendTo = place;
        return true;
      }
    }
    if (keyIs(e, keys.storeAll)) {
      moveAll("primary");
      return true;
    }
    if (keyIs(e, keys.takeAll)) {
      moveAll(boxOf(ui.boxes, ui.hovered) ? ui.hovered : "second");
      return true;
    }
    return false;
  }

  function outside(e) {
    if (ui.menu && !e.target.closest(".context-menu")) ui.menu = null;
    if (ui.keyMenu && !e.target.closest(".context-menu") && !e.target.closest(".key-card")) ui.keyMenu = null;
  }

  onMount(() => {
    const off = onNuiMessage((d) => handlers[d.action]?.(d));
    watchPieces((pieces) => (ui.pieces = pieces));
    if (!inGame) {
      ui.pieces = mockPieces();
      mockMessages().forEach((m) => handlers[m.action]?.(m));
    }
    const clock = setInterval(() => (ui.now = Math.floor(Date.now() / 1000)), 15000);
    return () => {
      off();
      clearInterval(clock);
    };
  });
</script>

<svelte:window onpointermove={move} onpointerup={drop} onkeydown={keydown} onpointerdown={outside} />

{#if ui.config.slots > 0}
  <Hotbar fake onpick={pick} onswitch={switchRow} />
{/if}

{#if ui.shown}
  <div class="scrim t-scrim" class:is-open={ui.visible} class:is-closing={ui.closing}><i class="r-shards"></i></div>
  <div class="stage">
    <div class="frame r-win r-lit t-modal" class:is-open={ui.visible} class:is-closing={ui.closing} class:dual={ui.secondary} class:triple={panes.length > 1} bind:this={frame}>
      <div class="toolbar">
        <div class="tabs-room" use:sideways><Segmented items={filters} value={ui.filter} onchange={(v) => (ui.filter = v)} /></div>
        {#if ui.config.search !== false}
          <label class="search" class:filled={searching}>
            <Icon name="search" size={15} />
            <input type="text" placeholder={sc(t.search)} bind:value={ui.search} spellcheck="false" />
            {#if searching}
              <button type="button" class="clear" transition:fadeBlur onclick={() => (ui.search = "")} aria-label="Clear"><Icon name="x" size={12} /></button>
            {/if}
          </label>
        {/if}
      </div>

      <div class="body">
        {#if ui.config.slots > 0 && !ui.secondary}
          <Hotbar onpick={pick} onswitch={switchRow} />
        {/if}

        <section class="pane r-well" role="presentation" onpointerenter={() => (ui.hovered = "primary")}>
          <PaneHead
            icon="bag"
            title={sc(t.title)}
            tag={ui.me?.id != null ? `#${ui.me.id}` : ""}
            name={ui.me?.name || ""}
            cap={!onKeys && ui.me?.max ? { used: carriedWeight, max: ui.me.max, decimals: 1, unit: t.weight_unit } : null}
            stat={onKeys
              ? { value: keyList.length, unit: keyList.length === 1 ? "vehicle" : "vehicles" }
              : { value: primary.length, unit: primary.length === 1 ? "item" : "items" }}
          />
          <div class="pages t-page-slide" data-page={onKeys ? 2 : 1}>
            <div class="t-page" data-page-id="1">
              <ItemGrid
                list={primary}
                from="primary"
                zone="primary"
                empty={searching ? "No matches" : t.empty}
                hint={searching ? "Try another name" : ui.secondary ? "Drag items here to take them" : ""}
                onquick={quick}
                onmove={quickMove}
                onpick={pick}
                onmenu={openMenu}
                oncancel={cancelCountdown}
              />
            </div>
            {#if showKeys}
              <div class="t-page" data-page-id="2">
                <div class="keys-scroll">
                  <div class="keys">
                    {#each keyList as k (k.plate)}
                      <div animate:shuffle in:tileIn out:tileOut>
                        <KeyCard {k} onmenu={openKeyMenu} onpick={pick} />
                      </div>
                    {/each}
                  </div>
                  {#if !keyList.length}
                    <div class="keys-empty" transition:fadeBlur>
                      <span class="ic"><Icon name="car" size={22} /></span>
                      <b>{searching ? "No matches" : t.keys_empty}</b>
                    </div>
                  {/if}
                </div>
              </div>
            {/if}
          </div>
          {#if foot}
            <footer class="foot">
              {#if ui.boxes.length > 1}
                <div class="send">
                  <span class="head-line">{t.send_to}</span>
                  <Segmented compact items={places} value={ui.sendTo} onchange={(v) => (ui.sendTo = v)} />
                </div>
              {:else}
                <div class="keys-help">
                  {#each help as h (h.key)}<span><span class="kcap">{h.key}</span>{h.text}</span>{/each}
                </div>
              {/if}
              {#if storeBox?.all}
                <button type="button" class="act" disabled={!storable.length} use:tooltip={ui.boxes.length > 1 ? { title: nameOfPane(storeTo) } : null} onclick={() => moveAll("primary")}>
                  {t.store_all}{#if ui.config.moveKeys?.storeAll}<span class="kcap">{ui.config.moveKeys.storeAll}</span>{/if}
                </button>
              {/if}
            </footer>
          {/if}
        </section>

        {#each panes as p (p.slot)}
          <BoxPane
            box={p.box}
            picker={p.picker}
            slot={p.slot}
            pane={p.pane}
            list={p.box ? view(p.box.items, itemFilter) : []}
            {foot}
            {searching}
            target={nameOfPane(destination(p.pane, ui.sendTo, ui.boxes))}
            onlist={openList}
            onback={() => (ui.picker = null)}
            ontakeall={moveAll}
            onask={ask}
            onpickask={askList}
            onquick={quick}
            onmove={quickMove}
            onpick={pick}
            onmenu={openMenu}
            oncancel={cancelCountdown}
          />
        {/each}
      </div>
    </div>
  </div>
{/if}

<ContextMenu onaction={menuAction} />
<Tooltip />
<AmountDialog onconfirm={confirmDialog} />
<KeyMenu onaction={keyAction} />
<KeyDialog onsend={sendKey} onretry={(k) => keyAction("info", k)} onclose={() => (ui.keyDialog = null)} />

{#if ui.drag}
  {@const item = ui.drag.item}
  <div class="ghost" style="transform:translate3d({ui.drag.x}px,{ui.drag.y}px,0)">
    <div class="ghost-card" class:key={item.type === "key"} bind:this={ghostCard}>
      {#if item.type === "key"}
        <span class="ghost-key"><Icon name="key" /></span>
        <span class="ghost-plate">{item.name}</span>
      {:else}
        <div class="ghost-art"><Picture srcs={imagesOf(ui.config, ui.images, ui.pieces, item)} label={item.label || item.name} glyph={glyphOf(item)} /></div>
        <span class="ghost-label">{item.label || item.name}</span>
      {/if}
    </div>
  </div>
{/if}

<style>
  .scrim {
    position: fixed;
    inset: 0;
    z-index: 10;
    background: var(--scrim);
  }
  .stage {
    position: fixed;
    inset: 0;
    z-index: 11;
    display: flex;
    align-items: center;
    justify-content: center;
    pointer-events: none;
  }
  .frame {
    --cols: 6;
    --gap: calc(8 * var(--u));
    pointer-events: auto;
    display: flex;
    flex-direction: column;
    gap: calc(13 * var(--u));
    padding: calc(16 * var(--u));
  }
  .frame.dual {
    --cols: 5;
  }
  .frame.triple {
    --cols: 4;
  }
  @media (max-aspect-ratio: 7/5) {
    .frame.triple {
      --cols: 3;
    }
  }
  .toolbar {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: calc(12 * var(--u));
    width: 0;
    min-width: 100%;
  }
  /* With many categories they scroll, the room around them is for the glow */
  .tabs-room {
    min-width: 0;
    margin: calc(-6 * var(--u));
    padding: calc(6 * var(--u));
    overflow-x: auto;
    scrollbar-width: none;
  }
  .tabs-room :global(.r-tabs .t-tab) {
    padding: 0 calc(12 * var(--u));
  }
  .tabs-room::-webkit-scrollbar {
    display: none;
  }
  .search {
    flex: 0 1000 calc(220 * var(--u));
    min-width: calc(140 * var(--u));
    height: calc(36 * var(--u));
    display: flex;
    align-items: center;
    gap: calc(8 * var(--u));
    padding: 0 calc(8 * var(--u)) 0 calc(14 * var(--u));
    border-radius: 999px;
    background: var(--surface-2);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.14), inset 0 calc(2 * var(--u)) calc(5 * var(--u)) rgba(0, 0, 0, 0.6);
    color: var(--muted);
    transition:
      box-shadow var(--dur-fast) var(--ease),
      color var(--dur-fast) var(--ease);
  }
  .search:focus-within {
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--accent);
    color: var(--accent);
  }
  .search input {
    flex: 1;
    min-width: 0;
    height: 100%;
    border: 0;
    outline: none;
    background: transparent;
    color: var(--text);
    font-family: var(--font-body);
    font-size: calc(12.5 * var(--u));
  }
  .search input::placeholder {
    color: var(--faint);
  }
  .clear {
    width: calc(22 * var(--u));
    height: calc(22 * var(--u));
    flex-shrink: 0;
    display: flex;
    align-items: center;
    justify-content: center;
    border: 0;
    border-radius: 999px;
    background: var(--surface-3);
    color: var(--text-2);
    cursor: pointer;
    transition: color var(--dur-fast) var(--ease);
  }
  .clear:hover {
    color: var(--text);
  }
  .body {
    display: flex;
    align-items: stretch;
    gap: calc(12 * var(--u));
  }
  .foot {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: calc(8 * var(--u));
    height: calc(36 * var(--u));
    width: 0;
    min-width: 100%;
  }
  .send {
    min-width: 0;
    display: flex;
    align-items: center;
    gap: calc(8 * var(--u));
  }
  @media (max-aspect-ratio: 7/5) {
    .send .head-line {
      display: none;
    }
  }
  .send .head-line {
    white-space: nowrap;
  }
  .keys-help {
    display: flex;
    gap: calc(12 * var(--u));
    font-family: var(--font-body);
    font-size: calc(11 * var(--u));
    color: var(--muted);
    white-space: nowrap;
  }
  .keys-help span {
    display: inline-flex;
    align-items: center;
    gap: calc(6 * var(--u));
  }
  .keys-scroll {
    --bleed: calc(6 * var(--u));
    position: relative;
    height: calc(100% + 2 * var(--bleed));
    margin: calc(var(--bleed) * -1);
    padding: var(--bleed);
    overflow-x: hidden;
    overflow-y: auto;
  }
  .keys {
    position: relative;
    display: grid;
    grid-template-columns: repeat(3, minmax(0, 1fr));
    gap: var(--gap);
    align-content: start;
  }
  .keys-empty {
    position: absolute;
    inset: var(--bleed);
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    gap: calc(10 * var(--u));
    color: var(--muted);
  }
  .keys-empty .ic {
    width: calc(46 * var(--u));
    height: calc(46 * var(--u));
    display: flex;
    align-items: center;
    justify-content: center;
    border-radius: 50%;
    background: var(--surface-2);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--line-strong);
  }
  .keys-empty b {
    font-family: var(--font-head);
    font-size: calc(13 * var(--u));
    font-weight: 600;
    color: var(--text-2);
  }
  .ghost {
    position: fixed;
    left: 0;
    top: 0;
    z-index: 10000;
    pointer-events: none;
  }
  .ghost-card {
    width: var(--tile);
    height: var(--tile);
    margin: calc(var(--tile) / -2) 0 0 calc(var(--tile) / -2);
    display: flex;
    flex-direction: column;
    align-items: center;
    padding: calc(8 * var(--u)) calc(6 * var(--u)) calc(7 * var(--u));
    border-radius: calc(12 * var(--u));
    background: linear-gradient(180deg, rgba(var(--accent-rgb), 0.5), rgba(var(--accent-rgb), 0.18) 55%), #0b1019;
    transform: scale(1.04);
    box-shadow:
      var(--hi),
      inset 0 0 0 calc(1.5 * var(--u)) var(--accent),
      0 calc(22 * var(--u)) calc(40 * var(--u)) calc(-14 * var(--u)) rgba(0, 0, 0, 0.85);
    animation: lift var(--duration-quick) var(--ease) both;
  }
  .ghost-art {
    width: 58%;
    height: 58%;
    margin-top: calc(8 * var(--u));
  }
  .ghost-label {
    width: 100%;
    margin-top: auto;
    text-align: center;
    font-family: var(--font-body);
    font-size: calc(10.5 * var(--u));
    font-weight: 500;
    color: var(--text);
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
  }
  .ghost-key {
    width: 40%;
    height: 40%;
    margin-top: calc(14 * var(--u));
    color: var(--accent);
  }
  .ghost-key :global(.icon) {
    width: 100%;
    height: 100%;
  }
  .ghost-plate {
    margin-top: auto;
    padding: 0 calc(5 * var(--u));
    border-radius: calc(4 * var(--u));
    background: #e9ecf2;
    color: #11141c;
    font-family: var(--font-head);
    font-size: calc(10 * var(--u));
    font-weight: 700;
    letter-spacing: 0.05em;
  }
  @keyframes lift {
    from {
      transform: scale(1);
      box-shadow:
        var(--hi),
        0 0 0 calc(1 * var(--u)) var(--line-strong),
        0 calc(6 * var(--u)) calc(14 * var(--u)) calc(-10 * var(--u)) rgba(0, 0, 0, 0.55);
    }
  }
  @media (prefers-reduced-motion: reduce) {
    .ghost-card {
      animation: none;
    }
  }
</style>
