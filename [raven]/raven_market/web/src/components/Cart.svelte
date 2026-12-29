<script>
  import Choice from "./Choice.svelte";
  import Icon from "./Icon.svelte";
  import Stepper from "./Stepper.svelte";
  import SubtleNumber from "./SubtleNumber.svelte";
  import Thing from "./Thing.svelte";
  import { dissolve } from "../lib/motion.js";
  import { more } from "../lib/scroll.js";
  import { affordable, bill, fits, missing, room, worth } from "../lib/rules.js";
  import { amountText, money, say, second, send, t, things, ui } from "../lib/ui.svelte.js";

  // note is what the page has to say about the last click on a card
  let { cart, change, clear, note = "" } = $props();

  let way = $state(ui.pay.cash ? "cash" : "bank");
  let trouble = $state("");
  let done = $state(false);
  let doneTimer = 0;
  let scroller = $state();

  const amount = $derived(ui.rules.amount !== false);
  const ways = $derived(["cash", "bank"].filter((name) => ui.pay[name]).map((name) => ({ name, icon: name, label: t(name), hint: money(Math.floor(ui[name])) })));
  const have = $derived(way === "bank" ? ui.bank : ui.cash);
  const sum = $derived(bill(worth(cart), way, ui.tax));
  const short = $derived(missing(have, sum.total));
  const full = $derived(!fits(cart, ui.bag, amount));
  const said = $derived(full ? t("over") : trouble || note);
  const stop = $derived(!cart.length ? t("cart_none") : full ? t("no_room") : short ? say("short", money(short)) : "");
  const other = $derived(second("cart"));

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

<aside class="r-win r-cap">
  <header>
    <div class="r-head">
      <i class="r-disc" style="--size:42"><Icon name="cart" size={21} /></i>
      <div>
        <h2><span class="r-blue">{t("cart")}</span>{#if other}&nbsp;<span>{other}</span>{/if}</h2>
        <p>{things(cart.length)}</p>
      </div>
    </div>
    <button type="button" class="empty" class:off={!cart.length} disabled={!cart.length || ui.busy} onclick={clear}>{t("cart_clear")}</button>
  </header>

  <div class="lines fade" bind:this={scroller} use:more>
    <ul style="--many:{cart.length}">
      {#each cart as line, i (line.good.n)}
        {@const top = room(line.good, cart, ui.bag, amount)}
        <li style="--i:{i}" in:dissolve={{ duration: 250 }} out:dissolve={{ duration: 80 }}>
          <span class="picture"><i class="r-floor"></i><Thing thing={line.good} /></span>
          <span class="name"><b class="cut" title={line.good.label}>{line.good.label ?? line.good.name}</b>{#if amountText(line.good)}<i>{amountText(line.good)}</i>{/if}</span>
          <span class="price"><SubtleNumber value={line.good.price * line.times} format={money} /></span>
          <span class="amount">
            <Stepper small value={line.times} max={top} reach={affordable(line.good, cart, top, have, way, ui.tax)} onchange={(times) => change(line.good, times)} label={`${t("amount")} ${line.good.label ?? line.good.name}`} />
          </span>
          <button type="button" class="r-disc hole out" onclick={() => change(line.good, 0)} aria-label={`${t("remove")} ${line.good.label ?? line.good.name}`}><Icon name="bin" size={14} /></button>
        </li>
      {/each}
    </ul>
  </div>
  {#if !cart.length}
    <p class="hint" in:dissolve={{ duration: 250, delay: 100 }} out:dissolve={{ duration: 100 }}><i class="r-disc off" style="--size:62"><Icon name="cart" size={30} /></i>{t("cart_hint")}</p>
  {/if}

  <div class="r-tear"></div>

  <div class="pay">
    <div class="total"><span>{t("total")}</span><b class:poor={short > 0}><SubtleNumber value={sum.total} format={money} /></b></div>
    {#if ui.pay.bank && ui.tax > 0}
      <dl>
        <dt>{t("sum")}</dt>
        <dd><SubtleNumber value={sum.sum} format={money} /></dd>
        <dt class:no={way !== "bank"}>{say("tax", ui.tax)}</dt>
        <dd class:no={way !== "bank"}><SubtleNumber value={sum.tax} format={money} /></dd>
      </dl>
    {/if}
    <Choice items={ways} value={way} onchange={(name) => (way = name)} label={t("pay_from")} />
    <p class="trouble" class:soft={!trouble && !full} role="status">{said}</p>
    <button type="button" class="r-go" class:done disabled={!!stop || done} onclick={buy}>
      {#if done}<Icon name="check" />{t("paid")}{:else}{stop || say("buy", money(sum.total))}{/if}
    </button>
  </div>
</aside>

<style>
  aside {
    --line: calc(70 * var(--u));
    display: grid;
    grid-template-rows: auto minmax(0, 1fr) auto auto;
    min-width: 0;
    padding: calc(20 * var(--u)) 0 calc(20 * var(--u));
  }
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
    gap: calc(8 * var(--u));
    min-width: 0;
    margin-bottom: calc(12 * var(--u));
    padding: 0 calc(12 * var(--u)) 0 calc(24 * var(--u));
  }
  .r-head > div {
    min-width: 0;
  }
  .empty {
    flex-shrink: 0;
    height: calc(30 * var(--u));
    padding: 0 calc(10 * var(--u));
    border: 0;
    background: none;
    color: var(--muted);
    font-family: var(--font-head);
    font-size: calc(13.5 * var(--u));
    font-weight: 600;
    cursor: pointer;
    transition:
      color var(--dur-fast) var(--ease),
      opacity var(--dur) var(--ease);
  }
  .empty:hover {
    color: var(--text);
  }
  .empty.off {
    opacity: 0;
    pointer-events: none;
  }

  .lines {
    overflow-y: auto;
    padding: 0 calc(20 * var(--u));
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
    grid-template: calc(26 * var(--u)) calc(30 * var(--u)) / calc(50 * var(--u)) minmax(0, 1fr) auto;
    align-content: center;
    align-items: center;
    column-gap: calc(12 * var(--u));
    row-gap: calc(3 * var(--u));
    height: var(--line);
    transform: translateY(calc(var(--i) * 100%));
    transition: transform var(--dur) var(--ease);
  }
  .picture {
    position: relative;
    grid-row: 1 / -1;
    width: calc(50 * var(--u));
    height: calc(50 * var(--u));
  }
  .r-floor {
    bottom: calc(-6 * var(--u));
    width: calc(58 * var(--u));
    height: calc(16 * var(--u));
  }
  .name {
    display: flex;
    align-items: baseline;
    gap: calc(6 * var(--u));
    min-width: 0;
    font-size: calc(14 * var(--u));
  }
  .name b {
    font-family: var(--font-head);
    font-size: calc(14.5 * var(--u));
    font-weight: 600;
    color: var(--text);
  }
  .name i {
    flex-shrink: 0;
    font-size: calc(13 * var(--u));
    font-style: normal;
    color: var(--muted);
  }
  .price {
    font-family: var(--font-head);
    font-size: calc(15 * var(--u));
    font-weight: 600;
    text-align: right;
    color: var(--money);
  }
  .amount {
    max-width: calc(158 * var(--u));
  }
  .out {
    --size: 26;
    --c: 104, 114, 136;
    justify-self: end;
    margin-right: calc(3 * var(--u));
    padding: 0;
    border: 0;
    color: var(--text-2);
    cursor: pointer;
    transition: color var(--dur-fast) var(--ease);
  }
  .out:hover {
    color: var(--red);
  }
  .hint {
    position: absolute;
    top: calc(170 * var(--u));
    left: calc(44 * var(--u));
    right: calc(44 * var(--u));
    display: grid;
    justify-items: center;
    gap: calc(20 * var(--u));
    font-size: calc(14 * var(--u));
    line-height: 1.6;
    text-align: center;
    color: var(--text-2);
  }

  .pay {
    display: grid;
    gap: calc(10 * var(--u));
    padding: calc(4 * var(--u)) calc(20 * var(--u)) 0;
  }
  dl {
    display: grid;
    grid-template-columns: 1fr auto;
    row-gap: calc(2 * var(--u));
    margin-bottom: calc(6 * var(--u));
    padding: 0 calc(4 * var(--u));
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
    align-items: baseline;
    justify-content: space-between;
    padding: 0 calc(4 * var(--u));
    font-family: var(--font-head);
    font-size: calc(15 * var(--u));
    font-weight: 600;
    color: var(--text-2);
  }
  .total b {
    font-size: calc(33 * var(--u));
    font-weight: 700;
    line-height: calc(42 * var(--u));
    color: var(--money);
    text-shadow: 0 0 calc(14 * var(--u)) rgba(190, 225, 255, 0.4);
    transition: color var(--dur) var(--ease);
  }
  .total .poor {
    color: var(--red);
    text-shadow: none;
  }
  .trouble {
    display: grid;
    align-content: center;
    height: calc(40 * var(--u));
    margin: calc(-4 * var(--u)) 0;
    font-size: calc(13.5 * var(--u));
    line-height: 1.4;
    text-align: center;
    color: #ff8f8f;
  }
  .soft {
    color: var(--text-2);
  }
  .r-go {
    height: calc(52 * var(--u));
    font-size: calc(17 * var(--u));
  }
</style>
