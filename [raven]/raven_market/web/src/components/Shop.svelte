<script>
  import { tick } from "svelte";
  import Add from "./Add.svelte";
  import Cart from "./Cart.svelte";
  import Close from "./Close.svelte";
  import Icon from "./Icon.svelte";
  import Tabs from "./Tabs.svelte";
  import Thing from "./Thing.svelte";
  import { dissolve } from "../lib/motion.js";
  import { more } from "../lib/scroll.js";
  import { filled, most, onShelf, room } from "../lib/rules.js";
  import { num } from "../lib/format.js";
  import { money, say, t, ui } from "../lib/ui.svelte.js";

  const WIDE = 6;

  let { close } = $props();

  let category = $state(null);
  let query = $state("");
  let shelf = $state();
  let lines = $state([]);
  let note = $state("");
  let view = $state();

  const amount = $derived(ui.rules.amount !== false);
  const kinds = $derived(filled(ui.categories, ui.goods));
  const tabs = $derived(kinds.length > 1 ? [{ name: null, label: t("all"), icon: "all" }, ...kinds] : []);
  const shown = $derived(onShelf(ui.goods, category, query));
  const cart = $derived(lines.map((line) => ({ good: ui.goods.find((good) => good.n === line.n), times: line.times })).filter((line) => line.good));
  const inCart = $derived(new Map(lines.map((line) => [line.n, line.times])));

  function look(name) {
    category = name;
    if (shelf) shelf.scrollTop = 0;
  }

  function search(e) {
    query = e.target.value;
    if (shelf) shelf.scrollTop = 0;
  }

  function change(good, times) {
    if (ui.busy) return;
    note = "";
    const line = lines.find((one) => one.n === good.n);
    if (times < 1) lines = lines.filter((one) => one.n !== good.n);
    else if (line) line.times = times;
    else if (ui.rules.cart === false) lines = [{ n: good.n, times }];
    else if (lines.length >= ui.lines) note = say("cart_full", ui.lines);
    else lines.push({ n: good.n, times });
  }

  // Why a card has no amount to choose
  function shutBy(good, top) {
    if (good.shut) return t("closed_job");
    if (good.kind === "weapon" && ui.bag.have.has(good.n)) return t("have_it");
    return top < 1 && !inCart.has(good.n) ? t("no_room") : "";
  }

  async function fromCard(good, times) {
    change(good, times);
    await tick();
    view?.show(good.n);
  }

  function press(good, top) {
    const times = inCart.get(good.n) ?? 0;
    if (shutBy(good, top)) return;
    if (times < top) fromCard(good, times + 1);
    else note = top < most(good, amount) ? t("no_more_room") : say("at_most", num(top));
  }

  export function back() {
    if (!query) return false;
    query = "";
    return true;
  }
</script>

<section class="glass shop">
  <header>
    <span class="sign"><Icon name="shop" size={22} /></span>
    <h1 class="cut">{ui.title}</h1>
    {#if tabs.length}<Tabs items={tabs} value={category} onchange={look} />{/if}
    {#if ui.rules.search !== false && ui.goods.length > 0}
      <label class="search">
        <Icon name="find" size={16} />
        <input type="text" value={query} oninput={search} placeholder={t("search")} aria-label={t("search")} maxlength="40" spellcheck="false" />
      </label>
    {/if}
    <Close {close} />
  </header>

  <div class="well goods" class:alone={!ui.goods.length}>
    <div class="scroll fade" bind:this={shelf} use:more>
      <div class="room" style="--rows:{Math.ceil(shown.length / WIDE)}">
        {#each shown as one, i (one.n)}
          {@const top = room(one, cart, ui.bag, amount)}
          {@const no = shutBy(one, top)}
          <div class="card" class:shut={no} class:in={inCart.has(one.n)} style="--c:{i % WIDE};--r:{Math.floor(i / WIDE)}" in:dissolve={{ duration: 250 }} out:dissolve={{ duration: 150 }}>
            <button type="button" class="face" disabled={!!no} onclick={() => press(one, top)}>
              <span class="top">{#if one.shut}<Icon name="lock" size={15} />{/if}{#if one.count > 1}<i>x{num(one.count)}</i>{/if}</span>
              <span class="picture"><Thing thing={one} /></span>
              <span class="cut name" title={one.label}>{one.label ?? one.name}</span>
              <span class="price">{money(one.price)}</span>
            </button>
            <div class="foot">
              {#if no}
                <span class="no cut" in:dissolve={{ duration: 250 }}>{no}</span>
              {:else}
                <Add value={inCart.get(one.n) ?? 0} max={top} onchange={(times) => fromCard(one, times)} name={one.label ?? one.name} />
              {/if}
            </div>
          </div>
        {/each}
      </div>
    </div>
    {#if !shown.length}
      <p class="none" in:dissolve={{ duration: 250 }}>{t(ui.goods.length ? "nothing_found" : "nothing_here")}</p>
    {/if}
  </div>

  {#if ui.goods.length}<Cart bind:this={view} {cart} {change} {note} clear={() => (lines = [])} />{/if}
</section>

<style>
  .shop {
    --card-w: calc(122 * var(--u));
    --card-h: calc(172 * var(--u));
    --wide: calc(108 * var(--u));
    --gap: calc(8 * var(--u));
    display: grid;
    grid-template: calc(42 * var(--u)) calc(3.6 * var(--card-h) + 3 * var(--gap) + 14 * var(--u)) / calc(6 * var(--card-w) + 5 * var(--gap) + 28 * var(--u)) calc(340 * var(--u));
    gap: calc(14 * var(--u)) calc(12 * var(--u));
  }
  header {
    grid-column: 1 / -1;
    display: flex;
    align-items: center;
    gap: calc(12 * var(--u));
    min-width: 0;
  }
  .sign {
    flex-shrink: 0;
    display: grid;
    place-items: center;
    width: calc(42 * var(--u));
    height: calc(42 * var(--u));
    border-radius: calc(10 * var(--u));
    background: var(--accent-soft);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(var(--accent-rgb), 0.2);
    color: var(--accent);
  }
  h1 {
    flex: 1 0 calc(150 * var(--u));
    min-width: 0;
    margin: 0;
    font-family: var(--font-head);
    font-size: calc(19 * var(--u));
    font-weight: 600;
    line-height: 1.5;
  }
  .search {
    flex: 0 0 calc(190 * var(--u));
    display: flex;
    align-items: center;
    gap: calc(8 * var(--u));
    height: calc(36 * var(--u));
    padding: 0 calc(12 * var(--u));
    border-radius: 999px;
    background: var(--surface-2);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--line);
    color: var(--muted);
    cursor: text;
    transition:
      box-shadow var(--dur-fast) var(--ease),
      color var(--dur-fast) var(--ease);
  }
  .search:focus-within {
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--accent-line);
    color: var(--accent);
  }
  .search input {
    flex: 1 1 0;
    min-width: 0;
    border: 0;
    background: none;
    color: var(--text);
    font-family: var(--font-body);
    font-size: calc(13.5 * var(--u));
    user-select: text;
  }
  .search input::placeholder {
    color: var(--muted);
  }

  .goods {
    position: relative;
    padding: calc(14 * var(--u)) calc(14 * var(--u)) 0;
    overflow: hidden;
  }
  .alone {
    grid-column: 1 / -1;
  }
  .scroll {
    height: 100%;
    overflow-y: auto;
    border-radius: calc(10 * var(--u)) calc(10 * var(--u)) 0 0;
  }
  .room {
    position: relative;
    height: calc(var(--rows) * (var(--card-h) + var(--gap)) - var(--gap) + 14 * var(--u));
  }
  .card {
    position: absolute;
    top: 0;
    left: 0;
    width: var(--card-w);
    height: var(--card-h);
    border-radius: calc(10 * var(--u));
    background: rgba(255, 255, 255, 0.035);
    transform: translate(calc(var(--c) * (100% + var(--gap))), calc(var(--r) * (100% + var(--gap))));
    transition:
      transform var(--dur) var(--ease),
      background-color var(--dur-fast) var(--ease);
  }
  .card:hover:not(.shut) {
    background-color: rgba(255, 255, 255, 0.06);
  }
  .card::before {
    content: "";
    position: absolute;
    inset: 0;
    z-index: -1;
    border-radius: inherit;
    background: rgba(var(--accent-rgb), 0.09);
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--accent-line);
    opacity: 0;
    pointer-events: none;
    transition: opacity var(--dur) var(--ease);
  }
  .in::before {
    opacity: 1;
  }
  .face {
    display: grid;
    grid-template-rows: calc(16 * var(--u)) minmax(0, 1fr) auto auto;
    justify-items: center;
    width: 100%;
    height: calc(100% - 37 * var(--u));
    padding: calc(8 * var(--u)) calc(9 * var(--u)) calc(5 * var(--u));
    border: 0;
    border-radius: inherit;
    background: none;
    color: var(--text);
    cursor: pointer;
  }
  .face:disabled {
    cursor: default;
  }
  .foot {
    position: absolute;
    left: calc(7 * var(--u));
    right: calc(7 * var(--u));
    bottom: calc(7 * var(--u));
    height: calc(30 * var(--u));
  }
  .no {
    display: block;
    font-size: calc(13 * var(--u));
    line-height: calc(30 * var(--u));
    text-align: center;
    color: var(--muted);
  }
  .top {
    display: flex;
    justify-content: space-between;
    width: 100%;
    color: var(--muted);
  }
  i {
    margin-left: auto;
    font-family: var(--font-head);
    font-size: calc(13 * var(--u));
    font-style: normal;
    font-weight: 600;
    line-height: calc(16 * var(--u));
    color: var(--text-2);
  }
  .picture {
    align-self: center;
    width: calc(58 * var(--u));
    height: calc(58 * var(--u));
    transition: opacity var(--dur) var(--ease);
  }
  .name {
    max-width: 100%;
    font-size: calc(13 * var(--u));
    line-height: 1.5;
    color: var(--text-2);
    transition: color var(--dur-fast) var(--ease);
  }
  .face:hover:not(:disabled) .name,
  .in .name {
    color: var(--text);
  }
  .price {
    font-family: var(--font-head);
    font-size: calc(14.5 * var(--u));
    font-weight: 600;
    line-height: 1.45;
    color: var(--money);
    transition: opacity var(--dur) var(--ease);
  }
  .shut .picture,
  .shut .price {
    opacity: 0.4;
  }
  .none {
    position: absolute;
    inset: 0;
    display: grid;
    place-items: center;
    margin: 0;
    font-size: calc(14.5 * var(--u));
    color: var(--text-2);
  }
</style>
