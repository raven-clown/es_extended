<script>
  import { tick } from "svelte";
  import Add from "./Add.svelte";
  import Cart from "./Cart.svelte";
  import Close from "./Close.svelte";
  import Icon from "./Icon.svelte";
  import SubtleNumber from "./SubtleNumber.svelte";
  import Tabs from "./Tabs.svelte";
  import Thing from "./Thing.svelte";
  import { dissolve } from "../lib/motion.js";
  import { more } from "../lib/scroll.js";
  import { filled, loaded, most, onShelf, room } from "../lib/rules.js";
  import { num, weight } from "../lib/format.js";
  import { money, say, second, t, things, ui } from "../lib/ui.svelte.js";

  const WIDE = 6;

  let { close } = $props();

  const other = $derived(second("shop"));

  let category = $state(null);
  let query = $state("");
  let shelf = $state();
  let lines = $state([]);
  let note = $state("");
  let view = $state();

  const amount = $derived(ui.rules.amount !== false);
  const kinds = $derived(filled(ui.categories, ui.goods));
  const tabs = $derived(kinds.length > 1 ? [{ name: null, label: t("all"), icon: "all" }, ...kinds] : []);
  const now = $derived(tabs.find((tab) => tab.name === category) ?? { name: null, label: t("all"), icon: "shop" });
  const shown = $derived(onShelf(ui.goods, category, query));
  const cart = $derived(lines.map((line) => ({ good: ui.goods.find((good) => good.n === line.n), times: line.times })).filter((line) => line.good));
  const inCart = $derived(new Map(lines.map((line) => [line.n, line.times])));
  const heavy = $derived(loaded(cart, ui.bag));
  const part = (n) => Math.min(1, Math.max(0, n / (ui.bag.max || 1)));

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

<section>
  <div class="shop" class:alone={!ui.goods.length}>
    <div class="r-win r-lit counter">
      <header>
        <div class="r-head">
          <i class="r-disc" style="--size:42">
            {#key now.name}<span in:dissolve={{ duration: 250 }} out:dissolve={{ duration: 150 }}><Icon name={now.icon ?? "box"} size={21} /></span>{/key}
          </i>
          <div>
            <h2><span class="r-blue">{ui.title}</span>{#if other}&nbsp;<span>{other}</span>{/if}</h2>
            <p>{things(shown.length)}</p>
          </div>
        </div>
        <div class="tools">
        {#if ui.rules.search !== false && ui.goods.length > 0}
          <label class="r-pill search">
            <input type="text" value={query} oninput={search} placeholder={t("search")} aria-label={t("search")} maxlength="40" spellcheck="false" />
            <i class="r-knob"><Icon name="find" size={15} /></i>
          </label>
        {/if}
        <Close {close} />
        </div>
      </header>
      {#if tabs.length}<Tabs items={tabs} value={category} onchange={look} />{/if}

      <div class="r-well goods">
        <div class="scroll fade" bind:this={shelf} use:more>
          <div class="room" style="--rows:{Math.ceil(shown.length / WIDE)}">
            {#each shown as one, i (one.n)}
              {@const top = room(one, cart, ui.bag, amount)}
              {@const no = shutBy(one, top)}
              <div class="r-card card" class:shut={no} class:on={inCart.has(one.n)} style="--c:{i % WIDE};--r:{Math.floor(i / WIDE)}" in:dissolve={{ duration: 250 }} out:dissolve={{ duration: 150 }}>
                <button type="button" class="face" disabled={!!no} title={`${one.label ?? one.name}, ${money(one.price)}`} onclick={() => press(one, top)}>
                  <span class="cut name">{one.label ?? one.name}</span>
                  <span class="picture"><i class="r-floor"></i><Thing thing={one} /></span>
                  <span class="cost cut">{money(one.price)}</span>
                  {#if one.shut}<span class="lock"><Icon name="lock" size={15} /></span>{/if}
                  {#if one.count > 1}<span class="pack">x{num(one.count)}</span>{/if}
                </button>
                <div class="foot">
                  {#if no}
                    <span class="r-pill no" in:dissolve={{ duration: 250 }}><span class="cut">{no}</span></span>
                  {:else}
                    <Add value={inCart.get(one.n) ?? 0} max={top} onchange={(times) => fromCard(one, times)} name={one.label ?? one.name} price={money(one.price)} />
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

      {#if ui.bag.max != null}
        <div class="bag" class:over={heavy > ui.bag.max}>
          <span>{t("bag")}</span>
          <div class="r-bar"><i class="new" style="transform:translateX({part(heavy) * 100 - 100}%)"></i><i class="old" style="transform:translateX({part(ui.bag.weight) * 100 - 100}%)"></i></div>
          <b><SubtleNumber value={heavy} format={(n) => say("bag_room", weight(n), weight(ui.bag.max))} /></b>
        </div>
      {/if}
    </div>

    {#if ui.goods.length}<Cart bind:this={view} {cart} {change} {note} clear={() => (lines = [])} />{/if}
  </div>
</section>

<style>
  .shop {
    --card-w: calc(128 * var(--u));
    --card-h: calc(154 * var(--u));
    --gap: calc(9 * var(--u));
    display: grid;
    grid-template: min(780 * var(--u), 100vh - 28 * var(--u)) / calc(6 * var(--card-w) + 5 * var(--gap) + 60 * var(--u)) calc(336 * var(--u));
    gap: calc(18 * var(--u));
  }
  .shop.alone {
    grid-template-columns: auto;
  }
  .counter {
    display: flex;
    flex-direction: column;
    gap: calc(12 * var(--u));
    min-width: calc(6 * var(--card-w) + 5 * var(--gap) + 60 * var(--u));
    padding: calc(18 * var(--u));
  }
  header {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: calc(20 * var(--u));
    min-width: 0;
    padding: calc(2 * var(--u)) calc(6 * var(--u)) calc(2 * var(--u)) calc(8 * var(--u));
  }
  .r-disc span {
    grid-area: 1 / 1;
  }
  .tools {
    display: flex;
    flex: none;
    align-items: center;
    gap: calc(10 * var(--u));
  }
  .search {
    flex: 0 0 calc(230 * var(--u));
    height: calc(36 * var(--u));
    padding: 0 calc(5 * var(--u)) 0 calc(16 * var(--u));
    cursor: text;
    transition: box-shadow var(--dur-fast) var(--ease);
  }
  .search:focus-within {
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--accent-line);
  }
  .search .r-knob {
    pointer-events: none;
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
    flex: 1 1 0;
    min-height: 0;
    padding: calc(12 * var(--u)) calc(12 * var(--u)) 0;
    overflow: hidden;
  }
  /* A little wider than its cards, so the light around one is not cut off */
  .scroll {
    height: 100%;
    margin: calc(-6 * var(--u)) calc(-6 * var(--u)) 0;
    padding: calc(6 * var(--u)) calc(6 * var(--u)) 0;
    overflow-y: auto;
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
    transform: translate(calc(var(--c) * (100% + var(--gap))), calc(var(--r) * (100% + var(--gap))));
    transition: transform var(--dur) var(--ease);
  }
  .face {
    display: grid;
    grid-template-rows: auto minmax(0, 1fr);
    justify-items: center;
    width: 100%;
    height: 100%;
    padding: calc(9 * var(--u)) calc(9 * var(--u)) calc(44 * var(--u));
    border: 0;
    border-radius: inherit;
    background: none;
    color: var(--text);
    cursor: pointer;
  }
  .face:disabled {
    cursor: default;
  }
  .face::after {
    content: "";
    position: absolute;
    inset: 0;
    z-index: -1;
    border-radius: inherit;
    background: linear-gradient(180deg, rgba(255, 255, 255, 0.1), rgba(255, 255, 255, 0.02));
    opacity: 0;
    transition: opacity var(--dur-fast) var(--ease);
  }
  .face:hover:not(:disabled)::after {
    opacity: 1;
  }
  .name {
    max-width: 100%;
    font-family: var(--font-head);
    font-size: calc(14 * var(--u));
    font-weight: 600;
    line-height: 1.5;
    color: var(--text-2);
    transition: color var(--dur-fast) var(--ease);
  }
  .face:hover:not(:disabled) .name,
  .on .name {
    color: var(--text);
  }
  .picture {
    position: relative;
    align-self: center;
    width: calc(68 * var(--u));
    height: calc(68 * var(--u));
    transition:
      opacity var(--dur) var(--ease),
      transform var(--dur) var(--ease);
  }
  /* The foot has no room for the price while it says something else */
  .cost {
    position: absolute;
    left: calc(8 * var(--u));
    right: calc(8 * var(--u));
    bottom: calc(43 * var(--u));
    font-family: var(--font-head);
    font-size: calc(13 * var(--u));
    font-weight: 600;
    line-height: calc(18 * var(--u));
    text-align: center;
    color: var(--money);
    opacity: 0;
    transition: opacity var(--dur) var(--ease);
  }
  .shut .cost,
  .on .cost {
    opacity: 1;
  }
  .shut .picture,
  .on .picture {
    transform: translateY(calc(-9 * var(--u))) scale(0.78);
  }
  .r-floor {
    --own: 130, 155, 195;
    bottom: calc(-9 * var(--u));
    width: calc(104 * var(--u));
    height: calc(24 * var(--u));
    opacity: 0.5;
  }
  .on .r-floor {
    --own: var(--accent-rgb);
    opacity: 1;
  }
  .pack {
    position: absolute;
    top: calc(35 * var(--u));
    right: calc(10 * var(--u));
    font-family: var(--font-head);
    font-size: calc(13.5 * var(--u));
    font-weight: 600;
    line-height: 1.4;
    color: var(--lit);
  }
  .lock {
    position: absolute;
    top: calc(36 * var(--u));
    left: calc(11 * var(--u));
    color: var(--muted);
  }
  .foot {
    position: absolute;
    left: calc(8 * var(--u));
    right: calc(8 * var(--u));
    bottom: calc(8 * var(--u));
    height: calc(32 * var(--u));
    pointer-events: none;
  }
  .no {
    display: flex;
    width: 100%;
    height: 100%;
    padding: 0 calc(6 * var(--u));
    font-size: calc(13 * var(--u));
    color: var(--text-2);
  }
  .shut .name,
  .shut .picture {
    opacity: 0.38;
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

  .bag {
    display: flex;
    align-items: center;
    gap: calc(14 * var(--u));
    height: calc(24 * var(--u));
    padding: 0 calc(8 * var(--u));
    font-size: calc(13.5 * var(--u));
    color: var(--text-2);
  }
  .r-bar {
    flex: 1;
  }
  .bag b {
    font-family: var(--font-head);
    font-size: calc(14.5 * var(--u));
    font-weight: 600;
    color: var(--text);
    transition: color var(--dur) var(--ease);
  }
  .over b {
    color: var(--red);
  }
  .over .new {
    background: linear-gradient(180deg, #ff9b9b, var(--red));
  }
</style>
