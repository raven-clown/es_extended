<script>
  import Choice from "./Choice.svelte";
  import Icon from "./Icon.svelte";
  import Stepper from "./Stepper.svelte";
  import SubtleNumber from "./SubtleNumber.svelte";
  import Thing from "./Thing.svelte";
  import { dissolve } from "../lib/motion.js";
  import { affordable, bill, missing, most } from "../lib/rules.js";
  import { amountText, money, say, send, t, ui } from "../lib/ui.svelte.js";

  let { good } = $props();

  let times = $state(1);
  let way = $state(ui.pay.cash ? "cash" : "bank");
  let trouble = $state("");
  let done = $state(false);
  let doneTimer = 0;

  $effect.pre(() => {
    good?.n;
    times = 1;
    done = false;
  });
  $effect.pre(() => {
    good?.n;
    times;
    way;
    trouble = "";
  });
  $effect(() => () => clearTimeout(doneTimer));

  const ways = $derived(["cash", "bank"].filter((name) => ui.pay[name]).map((name) => ({ name, label: t(name), hint: money(Math.floor(ui[name])) })));
  const have = $derived(way === "bank" ? ui.bank : ui.cash);
  const limit = $derived(most(good, ui.rules.amount !== false));
  const sum = $derived(bill(good, times, way, ui.tax));
  const short = $derived(missing(have, sum.total));
  const stop = $derived(!good ? t("nothing_here") : good.shut ? t("closed_job") : short ? say("short", money(short)) : "");

  async function buy() {
    if (stop || ui.busy) return;
    trouble = "";
    const n = good.n;
    const answer = await send("buy", { n, times, way });
    if (n !== good?.n) return;
    if (!answer.ok) {
      trouble = answer.text ?? "";
      return;
    }
    times = 1;
    done = true;
    clearTimeout(doneTimer);
    doneTimer = setTimeout(() => (done = false), 1200);
  }
</script>

<aside class="well">
  {#if good}
    <div class="top">
      {#key good.n}
        <div class="one" in:dissolve={{ duration: 250 }} out:dissolve={{ duration: 150 }}>
          <span class="picture"><Thing thing={good} /></span>
          <h2>{good.label ?? good.name}</h2>
          <p class="cut">{amountText(good) ? say("pack_price", money(good.price), amountText(good)) : say("each", money(good.price))}</p>
        </div>
      {/key}
    </div>
    {#if limit > 1}
      <Stepper bind:value={times} max={limit} reach={affordable(good, limit, have, way, ui.tax)} />
    {:else}
      <p class="once">{t("once")}</p>
    {/if}
    <Choice items={ways} value={way} onchange={(name) => (way = name)} label={t("pay_from")} />
    <dl>
      <dt>{t("sum")}</dt>
      <dd><SubtleNumber value={sum.sum} format={money} /></dd>
      {#if ui.pay.bank && ui.tax > 0}
        <dt class:no={way !== "bank"}>{say("tax", ui.tax)}</dt>
        <dd class:no={way !== "bank"}><SubtleNumber value={sum.tax} format={money} /></dd>
      {/if}
    </dl>
    <div class="total"><span>{t("total")}</span><b class:poor={short > 0 && !done}><SubtleNumber value={sum.total} format={money} /></b></div>
    <p class="trouble" role="status">{trouble}</p>
    <button type="button" class="act go" class:done disabled={!!stop || done} onclick={buy}>
      {#if done}<Icon name="check" />{t("paid")}{:else}{stop || say("buy", money(sum.total))}{/if}
    </button>
  {/if}
</aside>

<style>
  aside {
    display: grid;
    grid-template-rows: minmax(0, 1fr) auto auto auto auto calc(40 * var(--u)) auto;
    gap: calc(10 * var(--u));
    padding: calc(16 * var(--u));
  }
  h2,
  p,
  dl,
  dd {
    margin: 0;
  }
  .top {
    position: relative;
    min-height: 0;
  }
  .one {
    position: absolute;
    inset: 0;
    display: grid;
    grid-template-rows: minmax(0, 1fr) auto auto;
    justify-items: center;
    text-align: center;
  }
  .picture {
    align-self: center;
    width: calc(112 * var(--u));
    height: calc(112 * var(--u));
  }
  h2 {
    display: -webkit-box;
    -webkit-box-orient: vertical;
    -webkit-line-clamp: 2;
    overflow: hidden;
    font-family: var(--font-head);
    font-size: calc(18 * var(--u));
    font-weight: 600;
    line-height: 1.4;
  }
  .one p {
    max-width: 100%;
    font-size: calc(13.5 * var(--u));
    line-height: 1.6;
    color: var(--muted);
  }
  .once {
    display: grid;
    place-items: center;
    height: calc(48 * var(--u));
    font-size: calc(13.5 * var(--u));
    color: var(--muted);
  }
  dl {
    display: grid;
    grid-template-columns: 1fr auto;
    row-gap: calc(3 * var(--u));
    padding: calc(4 * var(--u)) calc(2 * var(--u)) 0;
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
    font-size: calc(13.5 * var(--u));
    line-height: 1.45;
    text-align: center;
    color: #ff8f8f;
  }
</style>
