<script>
  import { tick as paint, untrack } from "svelte";
  import Board from "./components/worlds/Board.svelte";
  import Box from "./components/worlds/Box.svelte";
  import Capsule from "./components/worlds/Capsule.svelte";
  import Cards from "./components/worlds/Cards.svelte";
  import Choose from "./components/worlds/Choose.svelte";
  import Coin from "./components/worlds/Coin.svelte";
  import Gate from "./components/worlds/Gate.svelte";
  import Lootbox from "./components/worlds/Lootbox.svelte";
  import Market from "./components/worlds/Market.svelte";
  import Panel from "./components/worlds/Panel.svelte";
  import Reel from "./components/worlds/Reel.svelte";
  import Scratch from "./components/worlds/Scratch.svelte";
  import Shop from "./components/worlds/Shop.svelte";
  import Slot from "./components/worlds/Slot.svelte";
  import Sticks from "./components/worlds/Sticks.svelte";
  import Wheel from "./components/worlds/Wheel.svelte";
  import { hasDepth } from "./lib/depth.js";
  import { applyLook } from "./lib/look.js";
  import Store from "./components/store/Store.svelte";
  import { enter, leave, setNumbers, setOrder, shop, shopSay } from "./lib/shop.svelte.js";
  import { mockDraw, mockHistory, mockNames, mockOpen, mockStore } from "./lib/mock.js";
  import { dissolve } from "./lib/motion.js";
  import { fetchNui, inGame, onNuiMessage } from "./lib/nui.js";
  import { director } from "./lib/play.js";
  import { act, busy, fixWay, game, got, runsOut, way } from "./lib/game.svelte.js";
  import { bestOf, list, summaryOf } from "./lib/rules.js";
  import { calm, isBig, load, numbers, say, t, tick, ui, warn } from "./lib/state.svelte.js";

  const WORLDS = { reel: Reel, slot: Slot, capsule: Capsule, wheel: Wheel, cards: Cards, scratch: Scratch, sticks: Sticks, board: Board, box: Box, choose: Choose, lootbox: Lootbox, gate: Gate, coin: Coin, panel: Panel, shop: Shop, market: Market };
  const COUNTERS = ["shop", "market"];
  const DEEP = ["lootbox", "gate", "coin", "capsule"];

  let world = $state();
  let frame = $state();
  let session = $state(0);
  let run = null;
  let turn = 0;
  let closeTimer = 0;
  let mocked = null;
  let owed = null;

  const set = $derived(ui.set);
  const World = $derived((!DEEP.includes(set?.style) || hasDepth()) && WORLDS[set?.style] || Panel);

  const sound = (name) => fetchNui("sound", { name });

  $effect(() => {
    if (!ui.shown && !shop.shown) return;
    tick();
    const id = setInterval(tick, 1000);
    return () => clearInterval(id);
  });

  $effect(() => {
    void [ui.set, ui.picks.join()];
    if (ui.set) untrack(fixWay);
  });

  async function show() {
    clearTimeout(closeTimer);
    ui.closing = false;
    ui.shown = true;
    await paint();
    void frame?.offsetWidth;
    ui.visible = true;
  }

  function close(tell = true, why = "") {
    if (!ui.shown || ui.closing) return;
    if (tell) fetchNui("close", { why });
    turn += 1;
    run?.skip();
    clearTimeout(closeTimer);
    ui.closing = true;
    ui.visible = false;
    closeTimer = setTimeout(() => {
      ui.closing = false;
      ui.shown = false;
    }, 150);
  }

  let touched = 0;
  let opened = 0;
  let paused = 0;
  let soon = false;

  function touch() {
    touched = performance.now();
    if (!soon) calm();
  }

  $effect(() => {
    const seconds = Number(ui.idle) || Infinity;
    const whole = Number(ui.time) || Infinity;
    if (Math.min(seconds, whole) === Infinity || !ui.visible) return;
    if (busy() && !ui.holding) {
      const from = performance.now();
      return () => (paused += performance.now() - from);
    }
    touched = performance.now();
    const id = setInterval(() => {
      const now = performance.now();
      const idle = Math.ceil(seconds - (now - touched) / 1000);
      const over = Math.ceil(whole - (now - opened - paused) / 1000);
      const least = Math.min(idle, over);
      soon = over <= Math.min(10, whole / 2);
      if (least <= 0) close(true, over <= 0 ? "time" : "idle");
      else if (soon || idle <= Math.min(10, seconds / 2)) warn(least);
    }, 500);
    return () => clearInterval(id);
  });

  function open(msg) {
    const fresh = !ui.shown || ui.closing;
    turn += 1;
    run?.skip();
    applyLook(msg.look);
    load(msg);
    game.count = 1;
    game.way = 0;
    game.own = false;
    session += 1;
    soon = false;
    if (fresh) {
      opened = performance.now();
      paused = 0;
      sound("open");
    }
    show();
  }

  async function buy() {
    if (busy()) return;
    ui.phase = "asking";
    ui.message = null;
    const order = { count: game.count, picks: [...ui.picks], way: way() };
    if (!inGame) return setTimeout(() => receive(mockDraw(mocked, order.count, order.picks, mocked.rank)), 80);
    const answer = await fetchNui("open", order);
    if (!answer?.ok && ui.phase === "asking") ui.phase = "rest";
  }

  async function drawn(msg) {
    const results = list(msg.results);
    const best = bestOf(results);
    owed = null;
    if (!ui.shown) return fetchNui("seen");
    if (!best) {
      numbers(msg.state);
      ui.phase = "rest";
      say(t("nothing_title"));
      return fetchNui("seen");
    }
    await paint();
    const mine = ++turn;
    run?.skip();
    run = director(ui.options.speed);
    ui.results = results;
    ui.phase = "playing";
    ui.message = null;
    const single = ["reel", "slot", "capsule", "wheel", "scratch", "sticks", "coin"].includes(set.style);
    const drawn = results.filter((row) => set.prizes.some((p) => p.id === row.top));
    const shown = single && drawn.length ? drawn : results;
    for (const row of single && ui.options.each ? shown : [bestOf(shown)]) {
      try {
        await world?.play({ row, results, run, sound });
      } catch (e) {
        console.error(e);
      }
      if (mine !== turn) return;
    }
    ui.holding = false;
    if (mocked) mocked.state = msg.state;
    numbers(msg.state);
    if (owed !== null) ui.state.waiting = owed;
    ui.phase = "won";
    sound(best.prize.kind === "nothing" ? "nothing" : isBig(best.prize) ? "rare" : "won");
    fetchNui("seen");
    if (!COUNTERS.includes(set.style) || ui.options.showOnly) return;
    const names = summaryOf(results).map(got).map((now) => [now.title, now.amount].filter(Boolean).join(" "));
    done();
    say(`${t("you_got")} ${names.join(", ")}`, "success");
  }

  let renewed = null;

  $effect(() => {
    if (!ui.visible || ui.phase !== "rest" || !runsOut() || renewed === ui.state) return;
    renewed = ui.state;
    fetchNui("again");
  });

  function done() {
    if (ui.options.showOnly) return close();
    ui.phase = "rest";
    ui.results = [];
    ui.picks = [];
    ui.message = null;
    world?.reset?.();
  }

  function lock(id) {
    if (busy()) return;
    ui.state.lock = id;
    fetchNui("lock", { id });
  }

  function openTab(index) {
    if (busy()) return;
    if (inGame) fetchNui("tab", { index });
    else mock(index === 2 ? "crown" : "capsule");
  }

  Object.assign(act, { buy, skip: () => run?.skip(), release: () => run?.release(), done, take: () => fetchNui("take"), lock, tab: openTab, close: () => close() });

  function receive(msg) {
    switch (msg.action) {
      case "store": return enter(msg);
      case "leave": return leave(false);
      case "stocked": return void (setNumbers(msg.numbers), (shop.held = msg.held ?? {}));
      case "order":
        shop.asking = false;
        return setOrder(msg.order);
      case "paid":
        shop.paid = { points: msg.points };
        shop.page = "topup";
        shop.pack = null;
        return sound("rare");
      case "history": return void (shop.history[msg.kind] = msg.rows);
      case "open": return open(msg);
      case "close": return close(false);
      case "drawn": return drawn(msg);
      case "held": return void (ui.held = msg.held);
      case "waiting": return void (ui.state.waiting = owed = msg.count);
      case "refused":
        shop.asking = false;
        return void (ui.phase === "asking" && (ui.phase = "rest"));
      case "text": return ui.shown && !ui.closing ? say(msg.text, msg.kind) : shopSay(msg.text, msg.kind);
    }
  }

  $effect(() => onNuiMessage(receive));

  function onkey(e) {
    if (e.key !== "Escape") return;
    if (ui.shown && !ui.closing) close();
    else leave();
  }

  const asked = new URLSearchParams(location.search);

  function mock(name) {
    mocked = mockOpen(name, Number(asked.get("many")) || 0);
    mocked.rank = Number(asked.get("rank")) || 0;
    if (asked.get("speed")) mocked.options.speed = Number(asked.get("speed"));
    if (asked.has("pics")) mocked.images = mocked.vehicles = asked.get("pics");
    if (asked.has("hide")) mocked.set.hidePrizes = true;
    if (asked.has("only")) mocked.options.showOnly = true;
    if (asked.has("each")) mocked.options.each = true;
    open(mocked);
  }

  function mockShop() {
    const msg = mockStore(Number(asked.get("order")));
    if (asked.has("pics")) msg.images = msg.vehicles = asked.get("pics");
    enter(msg);
    if (asked.get("page")) shop.page = asked.get("page");
    if (asked.has("pack")) shop.pack = Number(asked.get("pack"));
    if (asked.has("paid")) receive({ action: "paid", points: 264 });
    for (const kind of [1, 2]) receive(mockHistory(kind));
  }

  if (!inGame && asked.has("store")) {
    mockShop();
    window.addEventListener("mock", (e) => mock(e.detail));
  } else if (!inGame) {
    mock(asked.get("set") || "reel");
    if (asked.has("play")) {
      setTimeout(() => {
        game.count = Math.max(1, Number(asked.get("play")));
        if (set.kind === "pick") ui.picks = [3];
        buy();
      }, 500);
    }
  }
</script>

<svelte:window onkeydown={onkey} onkeydowncapture={touch} onpointermove={touch} onpointerdown={touch} onwheel={touch} />

{#if shop.shown}<Store />{/if}

{#if ui.shown && set}
  {#key session}
    <div class="world w-{set.style} {set.theme ? `theme-${set.theme}` : ''}" class:is-open={ui.visible} class:is-closing={ui.closing} bind:this={frame} in:dissolve>
      <World bind:this={world} {set} />
    </div>
  {/key}
{/if}

{#if !inGame && !asked.has("bare")}
  <div class="devbar">
    <button type="button" onclick={mockShop}>store</button>
    {#each mockNames as name (name)}
      <button type="button" onclick={() => mock(name)}>{name}</button>
    {/each}
    <button type="button" onclick={() => receive({ action: "text", text: "You need $200 more in Cash", kind: "error" })}>text</button>
  </div>
{/if}
