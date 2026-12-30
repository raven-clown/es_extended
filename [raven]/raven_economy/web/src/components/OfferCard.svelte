<script>
  import Icon from "./Icon.svelte";
  import Art from "./Art.svelte";
  import { ui, t } from "../lib/state.svelte.js";
  import { primary, held, stateOf, maxTimes, toneOf } from "../lib/offers.js";
  import { num, short, money, moneyFull } from "../lib/format.js";
  import { fadeBlur } from "../lib/motion.js";
  import Fill from "./Fill.svelte";
  import TextSwap from "./TextSwap.svelte";

  let { offer, selected = false, onpick } = $props();

  const view = $derived(ui.view);
  const main = $derived(primary(offer));
  const state = $derived(stateOf(offer, view));
  const simple = $derived((offer.trade === "sell" || offer.trade === "buy") && offer.give.length === 1 && offer.get.length === 1);
  const price = $derived(offer.trade === "sell" ? offer.get[0] : offer.give[0]);
  const reward = $derived(offer.get[0]);
  const have = $derived(main && main.t === "item" ? held(view, main) : null);
  const ready = $derived(maxTimes(offer, view));

  const badge = $derived.by(() => {
    if (state === "locked") return { icon: "lock", text: t("locked"), tone: "mute" };
    if (state === "done") return { icon: "check", text: t("done"), tone: "mute" };
    if (state === "sold_out") return { icon: "stack", text: t("sold_out"), tone: "red" };
    if (offer.left != null) return { icon: "user", tpl: t("left"), value: offer.left, format: num, tone: "warn" };
    if (offer.stock != null) return { icon: "stack", tpl: "%s", value: offer.stock, format: short, tone: "warn" };
    return null;
  });

  const sub = $derived.by(() => {
    if (simple) return have != null ? { kind: "have", tpl: t("have"), value: have, dim: have === 0 } : null;
    if (state === "ok") return { kind: "ready", tpl: t("ready"), value: ready, dim: false };
    if (state === "missing") return { kind: "missing", text: t("not_ready"), dim: true };
    return null;
  });

  function amount(e) {
    return e.t === "item" ? `x${short(e.count)}` : money(e.count);
  }
</script>

{#snippet subText()}
  <TextSwap value={sub?.kind ?? ""}>
    {#snippet children(k)}{#if k && sub?.tpl}<Fill tpl={sub.tpl} value={sub.value} format={num} />{:else if k}{sub?.text ?? ""}{/if}{/snippet}
  </TextSwap>
{/snippet}

<button type="button" class="tile r-card {state}" class:on={selected} onclick={() => onpick?.(offer.id)} title={offer.description || undefined}>
  <div class="top">
    <span class="badge-cell">
      {#key badge ? badge.icon + badge.tone : ""}
        {#if badge}
          <span class="chip {badge.tone}" transition:fadeBlur><Icon name={badge.icon} size={10} /><span>{#if badge.tpl != null}<Fill tpl={badge.tpl} value={badge.value} format={badge.format} />{:else}{badge.text}{/if}</span></span>
        {/if}
      {/key}
    </span>
    {#if main.t === "item" && main.count > 1}<span class="count">x{short(main.count)}</span>{/if}
  </div>
  <i class="ground r-floor"></i>
  <div class="art"><Art e={main} price={offer.give.includes(main)} /></div>
  <div class="label">{offer.label}</div>
  {#if simple}
    <div class="sub" class:dim={sub?.dim}>{@render subText()}</div>
    <div class="price tone-{toneOf(price)}" title={price.t === "item" ? undefined : moneyFull(price.count)}>
      {#if price.t === "item"}<span class="mini"><Art e={price} price={offer.trade !== "sell"} /></span>{/if}
      <span class="amt">{amount(price)}</span>
    </div>
  {:else}
    <div class="sub stack" title={sub ? (sub.tpl ? sub.tpl.replace(/%[sd]/, num(sub.value)) : sub.text) : undefined}>
      {#each offer.give.slice(0, 5) as e (e.t + e.name)}
        <span class="mini" class:short={held(view, e) < e.count}><Art {e} price /></span>
      {/each}
      {#if offer.give.length > 5}<span class="more">+{offer.give.length - 5}</span>{/if}
    </div>
    <div class="price tone-{toneOf(reward)}" title={reward.t === "item" ? undefined : moneyFull(reward.count)}>
      <span class="to"><Icon name="arrow" size={11} /></span>
      {#if reward.t === "item"}<span class="mini"><Art e={reward} /></span>{/if}
      <span class="amt">{amount(reward)}</span>
      {#if offer.get.length > 1}<span class="more">+{offer.get.length - 1}</span>{/if}
    </div>
  {/if}
</button>

<style>
  .tile {
    position: relative;
    width: var(--card-w);
    height: var(--card-h);
    display: flex;
    flex-direction: column;
    align-items: center;
    padding: calc(6 * var(--u)) calc(8 * var(--u)) calc(8 * var(--u));
    border: 0;
    color: var(--text);
    text-align: center;
    cursor: pointer;
    transition: opacity var(--dur-fast) var(--ease);
  }
  .tile:hover:not(.on)::before {
    opacity: 0.4;
  }
  .ground {
    top: calc(74 * var(--u));
    width: 66%;
    height: calc(15 * var(--u));
    opacity: 0.6;
    transition: opacity var(--dur) var(--ease);
  }
  .tile:hover .ground,
  .tile.on .ground {
    opacity: 1;
  }
  .tile.locked .ground,
  .tile.done .ground,
  .tile.sold_out .ground {
    opacity: 0;
  }
  .tile.locked,
  .tile.done,
  .tile.sold_out {
    opacity: 0.55;
  }
  .tile.locked .art,
  .tile.done .art,
  .tile.sold_out .art {
    filter: grayscale(1);
  }
  .top {
    position: absolute;
    top: calc(6 * var(--u));
    left: calc(6 * var(--u));
    right: calc(6 * var(--u));
    height: calc(16 * var(--u));
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: calc(4 * var(--u));
    pointer-events: none;
  }
  .badge-cell {
    min-width: 0;
    display: grid;
  }
  .badge-cell > * {
    grid-area: 1 / 1;
  }
  .chip {
    min-width: 0;
    transition:
      background-color var(--dur-fast) var(--ease),
      color var(--dur-fast) var(--ease);
    display: inline-flex;
    align-items: center;
    gap: calc(3 * var(--u));
    height: calc(16 * var(--u));
    padding: 0 calc(5 * var(--u));
    border-radius: 999px;
    background: rgba(255, 255, 255, 0.1);
    color: var(--text-2);
    font-family: var(--font-head);
    font-size: calc(9.5 * var(--u));
    font-weight: 600;
    font-variant-numeric: tabular-nums;
    white-space: nowrap;
    overflow: hidden;
  }
  .chip span {
    overflow: hidden;
    text-overflow: ellipsis;
  }
  .chip.warn {
    background: rgba(var(--warn-rgb), 0.16);
    color: var(--warn);
  }
  .chip.red {
    background: rgba(var(--red-rgb), 0.14);
    color: var(--red);
  }
  .chip.mute {
    color: var(--muted);
  }
  .tile.on .chip {
    background: rgba(5, 7, 12, 0.72);
  }
  .tile.on .chip.mute {
    color: var(--text-2);
  }
  .count {
    flex-shrink: 0;
    height: calc(16 * var(--u));
    display: inline-flex;
    align-items: center;
    padding: 0 calc(5 * var(--u));
    border-radius: 999px;
    background: rgba(5, 7, 12, 0.7);
    color: var(--text);
    font-family: var(--font-head);
    font-size: calc(10.5 * var(--u));
    font-weight: 600;
    font-variant-numeric: tabular-nums;
    white-space: nowrap;
  }
  .art {
    flex-shrink: 0;
    width: calc(58 * var(--u));
    height: calc(58 * var(--u));
    margin-top: calc(22 * var(--u));
    pointer-events: none;
    transition: filter var(--dur-fast) var(--ease);
  }
  .label {
    width: 100%;
    margin-top: calc(6 * var(--u));
    font-family: var(--font-body);
    font-size: calc(11 * var(--u));
    font-weight: 500;
    line-height: 1.3;
    color: var(--text-2);
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
  }
  .tile:hover .label,
  .tile.on .label {
    color: var(--text);
  }
  .sub {
    width: 100%;
    height: calc(13 * var(--u));
    font-family: var(--font-head);
    font-size: calc(10 * var(--u));
    font-weight: 500;
    line-height: calc(13 * var(--u));
    font-variant-numeric: tabular-nums;
    color: var(--muted);
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
    transition: color var(--dur-fast) var(--ease);
  }
  .sub.dim {
    color: var(--faint);
  }
  .price {
    width: 100%;
    height: calc(22 * var(--u));
    margin-top: auto;
    display: flex;
    align-items: center;
    justify-content: center;
    gap: calc(4 * var(--u));
    border-radius: 999px;
    background: rgba(5, 7, 12, 0.62);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--line);
    padding: 0 calc(5 * var(--u));
    min-width: 0;
  }
  .amt {
    min-width: 0;
    font-family: var(--font-head);
    font-size: calc(12 * var(--u));
    font-weight: 600;
    font-variant-numeric: tabular-nums;
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
  }
  .tone-ok,
  .tone-ok .amt {
    color: var(--ok);
  }
  .tone-warn,
  .tone-warn .amt {
    color: var(--warn);
  }
  .tone-text,
  .tone-item {
    color: var(--text);
  }
  .stack {
    height: calc(15 * var(--u));
    margin-bottom: calc(2 * var(--u));
    display: flex;
    align-items: center;
    justify-content: center;
  }
  .mini {
    width: calc(16 * var(--u));
    height: calc(16 * var(--u));
    flex-shrink: 0;
    display: block;
    transition: opacity var(--dur-fast) var(--ease);
  }
  .stack .mini + .mini {
    margin-left: calc(-3 * var(--u));
  }
  .mini.short {
    opacity: 0.45;
  }
  .mini :global(.ph) {
    border-radius: calc(4 * var(--u));
  }
  .mini :global(.ph span) {
    font-size: calc(8 * var(--u));
  }
  .more {
    margin-left: calc(3 * var(--u));
    font-family: var(--font-head);
    font-size: calc(9.5 * var(--u));
    font-weight: 600;
    color: var(--muted);
  }
  .to {
    display: flex;
    color: var(--faint);
  }
  @media (prefers-reduced-motion: reduce) {
    .tile,
    .ground,
    .chip,
    .art,
    .sub,
    .mini {
      transition: none;
    }
  }
</style>
