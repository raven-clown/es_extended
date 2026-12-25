<script>
  import Choice from "./Choice.svelte";
  import Icon from "./Icon.svelte";
  import Stepper from "./Stepper.svelte";
  import SubtleNumber from "./SubtleNumber.svelte";
  import Thing from "./Thing.svelte";
  import { dissolve } from "../lib/motion.js";
  import { more } from "../lib/scroll.js";
  import { weight } from "../lib/format.js";
  import { affordable, bill, fits, loaded, missing, room, worth } from "../lib/rules.js";
  import { amountText, money, say, send, t, ui } from "../lib/ui.svelte.js";

  // note is what the page has to say about the last click on a card
  let { cart, change, clear, note = "" } = $props();

  let way = $state(ui.pay.cash ? "cash" : "bank");
  let trouble = $state("");
  let done = $state(false);
  let doneTimer = 0;
  let scroller = $state();

  const amount = $derived(ui.rules.amount !== false);
  const ways = $derived(["cash", "bank"].filter((name) => ui.pay[name]).map((name) => ({ name, label: t(name), hint: money(Math.floor(ui[name])) })));
  const have = $derived(way === "bank" ? ui.bank : ui.cash);
  const sum = $derived(bill(worth(cart), way, ui.tax));
  const short = $derived(missing(have, sum.total));
  const heavy = $derived(loaded(cart, ui.bag));
  const full = $derived(!fits(cart, ui.bag, amount));
  const said = $derived(full ? t("over") : trouble || note);
  const stop = $derived(!cart.length ? t("cart_none") : full ? t("no_room") : short ? say("short", money(short)) : "");
  const part = (n) => Math.min(1, Math.max(0, n / (ui.bag.max || 1)));

  $effect.pre(() => {
    for (const line of cart) void line.times;
    void way;
    trouble = "";
  });
  $effect(() => {
    if (cart.length) done = false;
  });
  $effect(() => () => clearTimeout(doneTimer));

  // A line that came in or was changed on its card is looked at
  export function show(n) {
    const at = cart.findIndex((line) => line.good.n === n);
    const node = scroller?.querySelector("li");
    if (!node) return;
    const high = node.offsetHeight;
    if (at * high < scroller.scrollTop || (at + 1) * high > scroller.scrollTop + scroller.clientHeight) scroller.scrollTo({ top: (at + 1) * high - scroller.clientHeight, behavior: "smooth" });
  }

  async function buy() {
    if (stop || ui.busy) return;
    const answer = await send("buy", { lines: cart.map((line) => ({ n: line.good.n, times: line.times })), way });
    if (!answer.ok) {
      trouble = answer.text ?? "";
      return;
    }
    clear();
    done = true;
    clearTimeout(doneTimer);
    doneTimer = setTimeout(() => (done = false), 1400);
  }
</script>

<aside class="well">
  <header>
    <h2>{t("cart")}</h2>
    <button type="button" class="empty" class:off={!cart.length} disabled={!cart.length || ui.busy} onclick={clear}>{t("cart_clear")}</button>
  </header>

  <div class="lines fade" bind:this={scroller} use:more>
    <ul style="--many:{cart.length}">
      {#each cart as line, i (line.good.n)}
        {@const top = room(line.good, cart, ui.bag, amount)}
        <li style="--i:{i}" in:dissolve={{ duration: 250 }} out:dissolve={{ duration: 80 }}>
          <span class="picture"><Thing thing={line.good} /></span>
          <span class="name"><b class="cut" title={line.good.label}>{line.good.label ?? line.good.name}</b>{#if amountText(line.good)}<i>{amountText(line.good)}</i>{/if}</span>
          <span class="price"><SubtleNumber value={line.good.price * line.times} format={money} /></span>
          <span class="amount">
            <Stepper small value={line.times} max={top} reach={affordable(line.good, cart, top, have, way, ui.tax)} onchange={(times) => change(line.good, times)} label={`${t("amount")} ${line.good.label ?? line.good.name}`} />
          </span>
          <button type="button" class="out" onclick={() => change(line.good, 0)} aria-label={`${t("remove")} ${line.good.label ?? line.good.name}`}><Icon name="x" size={15} /></button>
        </li>
      {/each}
    </ul>
  </div>
  {#if !cart.length}
    <p class="hint" in:dissolve={{ duration: 250, delay: 100 }} out:dissolve={{ duration: 100 }}><Icon name="shop" size={30} />{t("cart_hint")}</p>
  {/if}

  <div class="pay">
    {#if ui.bag.max != null}
      <div class="bag" class:over={heavy > ui.bag.max}>
        <span>{t("bag")}</span><b><SubtleNumber value={heavy} format={(n) => say("bag_room", weight(n), weight(ui.bag.max))} /></b>
        <div class="bar"><i class="new" style="transform:scaleX({part(heavy)})"></i><i style="transform:scaleX({part(ui.bag.weight)})"></i></div>
      </div>
    {/if}
    <Choice items={ways} value={way} onchange={(name) => (way = name)} label={t("pay_from")} />
    {#if ui.pay.bank && ui.tax > 0}
      <dl>
        <dt>{t("sum")}</dt>
        <dd><SubtleNumber value={sum.sum} format={money} /></dd>
        <dt class:no={way !== "bank"}>{say("tax", ui.tax)}</dt>
        <dd class:no={way !== "bank"}><SubtleNumber value={sum.tax} format={money} /></dd>
      </dl>
    {/if}
    <div class="total"><span>{t("total")}</span><b class:poor={short > 0}><SubtleNumber value={sum.total} format={money} /></b></div>
    <p class="trouble" class:soft={!trouble && !full} role="status">{said}</p>
    <button type="button" class="act go" class:done disabled={!!stop || done} onclick={buy}>
      {#if done}<Icon name="check" />{t("paid")}{:else}{stop || say("buy", money(sum.total))}{/if}
    </button>
  </div>
</aside>

<style>
  aside {
    --line: calc(66 * var(--u));
    position: relative;
    display: grid;
    grid-template-rows: auto minmax(0, 1fr) auto;
    padding: calc(14 * var(--u)) calc(16 * var(--u)) calc(16 * var(--u));
  }
  h2,
  p,
  dl,
  dd,
  ul {
    margin: 0;
    padding: 0;
  }
  header {
    display: flex;
    align-items: center;
    justify-content: space-between;
    height: calc(30 * var(--u));
    margin-bottom: calc(6 * var(--u));
  }
  h2 {
    font-family: var(--font-head);
    font-size: calc(16 * var(--u));
    font-weight: 600;
  }
  .empty,
  .out {
    border: 0;
    border-radius: calc(6 * var(--u));
    background: transparent;
    color: var(--muted);
    cursor: pointer;
    transition:
      background-color var(--dur-fast) var(--ease),
      color var(--dur-fast) var(--ease),
      opacity var(--dur) var(--ease);
  }
  .empty {
    height: calc(30 * var(--u));
    margin-right: calc(-8 * var(--u));
    padding: 0 calc(10 * var(--u));
    font-family: var(--font-head);
    font-size: calc(13.5 * var(--u));
    font-weight: 600;
  }
  .empty:hover,
  .out:hover {
    background-color: var(--control);
    color: var(--text);
  }
  .off {
    opacity: 0;
    pointer-events: none;
  }

  .lines {
    overflow-y: auto;
    margin: 0 calc(-8 * var(--u));
    padding: 0 calc(8 * var(--u));
  }
  ul {
    position: relative;
    height: calc(var(--many) * var(--line));
    list-style: none;
  }
  li {
    position: absolute;
    top: 0;
    left: 0;
    right: 0;
    display: grid;
    grid-template: calc(24 * var(--u)) calc(30 * var(--u)) / calc(44 * var(--u)) minmax(0, 1fr) auto;
    align-content: center;
    align-items: center;
    column-gap: calc(10 * var(--u));
    row-gap: calc(2 * var(--u));
    height: var(--line);
    transform: translateY(calc(var(--i) * 100%));
    transition: transform var(--dur) var(--ease);
  }
  .picture {
    grid-row: 1 / -1;
    width: calc(44 * var(--u));
    height: calc(44 * var(--u));
  }
  .name {
    display: flex;
    align-items: baseline;
    gap: calc(6 * var(--u));
    min-width: 0;
    font-size: calc(13.5 * var(--u));
  }
  .name b {
    font-weight: 500;
  }
  .name i {
    flex-shrink: 0;
    font-size: calc(13 * var(--u));
    font-style: normal;
    color: var(--muted);
  }
  .price {
    font-family: var(--font-head);
    font-size: calc(14 * var(--u));
    font-weight: 600;
    text-align: right;
    color: var(--money);
  }
  .amount {
    width: calc(164 * var(--u));
  }
  .out {
    justify-self: end;
    display: grid;
    place-items: center;
    width: calc(28 * var(--u));
    height: calc(28 * var(--u));
    margin-right: calc(-6 * var(--u));
    padding: 0;
  }
  .hint {
    position: absolute;
    top: calc(50 * var(--u));
    left: calc(40 * var(--u));
    right: calc(40 * var(--u));
    display: grid;
    justify-items: center;
    gap: calc(12 * var(--u));
    padding-top: calc(90 * var(--u));
    font-size: calc(14 * var(--u));
    line-height: 1.6;
    text-align: center;
    color: var(--muted);
  }

  .pay {
    display: grid;
    gap: calc(10 * var(--u));
    padding-top: calc(12 * var(--u));
  }
  .bag {
    display: grid;
    grid-template-columns: 1fr auto;
    row-gap: calc(5 * var(--u));
    padding: 0 calc(2 * var(--u));
    font-size: calc(13.5 * var(--u));
    line-height: 1.5;
    color: var(--muted);
  }
  .bag b {
    font-family: var(--font-head);
    font-weight: 600;
    color: var(--text-2);
    transition: color var(--dur) var(--ease);
  }
  .bar {
    position: relative;
    grid-column: 1 / -1;
    height: calc(5 * var(--u));
    border-radius: 999px;
    overflow: hidden;
    background: var(--control);
  }
  .bar i {
    position: absolute;
    inset: 0;
    background: #7d879c;
    transform-origin: left;
    transition:
      transform var(--dur) var(--ease),
      background-color var(--dur) var(--ease);
  }
  .bar .new {
    background-color: var(--accent);
  }
  .over b {
    color: var(--red);
  }
  .over .new {
    background-color: var(--red);
  }
  dl {
    display: grid;
    grid-template-columns: 1fr auto;
    row-gap: calc(2 * var(--u));
    padding: 0 calc(2 * var(--u));
    font-size: calc(13.5 * var(--u));
    line-height: 1.55;
  }
  dt {
    color: var(--muted);
    transition: opacity var(--dur) var(--ease);
  }
  dd {
    font-family: var(--font-head);
    font-weight: 600;
    text-align: right;
    color: var(--text-2);
    transition: opacity var(--dur) var(--ease);
  }
  .no {
    opacity: 0.5;
  }
  .total {
    display: flex;
    align-items: center;
    justify-content: space-between;
    padding: calc(8 * var(--u)) calc(2 * var(--u)) 0;
    border-top: calc(1 * var(--u)) solid var(--line-strong);
    font-family: var(--font-head);
    font-size: calc(15 * var(--u));
    font-weight: 600;
  }
  .total b {
    font-size: calc(23 * var(--u));
    font-weight: 600;
    line-height: calc(32 * var(--u));
    color: var(--money);
    transition: color var(--dur) var(--ease);
  }
  .total .poor {
    color: var(--red);
  }
  .trouble {
    display: grid;
    align-content: center;
    height: calc(40 * var(--u));
    margin: calc(-6 * var(--u)) 0;
    font-size: calc(13.5 * var(--u));
    line-height: 1.4;
    text-align: center;
    color: #ff8f8f;
  }
  .soft {
    color: var(--text-2);
  }
</style>
