<script>
  import Icon from "./Icon.svelte";
  import Art from "./Art.svelte";
  import { ui, t } from "../lib/state.svelte.js";
  import { primary, held, stateOf, maxTimes, rewards, toneOf } from "../lib/offers.js";
  import { num, short, money, fullOf } from "../lib/format.js";
  import { fadeBlur } from "../lib/motion.js";
  import Fill from "./Fill.svelte";
  import TextSwap from "./TextSwap.svelte";

  let { offer, selected = false, onpick } = $props();

  const view = $derived(ui.view);
  const main = $derived(primary(offer));
  const state = $derived(stateOf(offer, view));
  const simple = $derived((offer.trade === "sell" || offer.trade === "buy") && offer.give.length === 1 && offer.get.length === 1);
  const price = $derived(offer.trade === "sell" ? offer.get[0] : offer.give[0]);
  const gets = $derived(rewards(offer));
  const reward = $derived(gets.first);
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
    if (e.t === "tickets") return short(e.count);
    return e.t === "item" ? `x${short(e.count)}` : money(e.count);
  }
</script>

{#snippet ticketCount(e)}
  <span class="tickets" title="{t('tickets')}: {num(e.count)}"><Icon name="ticket" size={14} /><span class="amt">{amount(e)}</span></span>
{/snippet}

{#snippet subText()}
  <TextSwap value={sub?.kind ?? ""}>
    {#snippet children(k)}{#if k && sub?.tpl}<Fill tpl={sub.tpl} value={sub.value} format={num} />{:else if k}{sub?.text ?? ""}{/if}{/snippet}
  </TextSwap>
{/snippet}

<button type="button" class="tile {state}" class:selected onclick={() => onpick?.(offer.id)} title={offer.description || undefined}>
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
  <div class="art"><Art e={main} /></div>
  <div class="label">{offer.label}</div>
  {#if simple}
    <div class="sub" class:dim={sub?.dim}>{@render subText()}</div>
    <div class="price tone-{toneOf(price)}" title={fullOf(price, price.count)}>
      {#if price.t === "item"}<span class="mini"><Art e={price} /></span>{/if}
      <span class="amt">{amount(price)}</span>
    </div>
  {:else}
    <div class="sub stack" title={sub ? (sub.tpl ? sub.tpl.replace(/%[sd]/, num(sub.value)) : sub.text) : undefined}>
      {#each offer.give.slice(0, 5) as e (e.t + e.name)}
        <span class="mini" class:short={held(view, e) < e.count}><Art {e} /></span>
      {/each}
      {#if offer.give.length > 5}<span class="more">+{offer.give.length - 5}</span>{/if}
    </div>
    <div class="price tone-{toneOf(reward)}" title={fullOf(reward, reward.count)}>
      {#if !gets.tickets}<span class="to"><Icon name="arrow" size={11} /></span>{/if}
      {#if reward.t === "tickets"}
        {@render ticketCount(reward)}
      {:else}
        {#if reward.t === "item"}<span class="mini"><Art e={reward} /></span>{/if}
        <span class="amt">{amount(reward)}</span>
      {/if}
      {#if gets.tickets}{@render ticketCount(gets.tickets)}{/if}
      {#if gets.more > 0}<span class="more">+{gets.more}</span>{/if}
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
    border-radius: calc(10 * var(--u));
    background: var(--glass-card);
    box-shadow:
      var(--hi),
      0 0 0 calc(1 * var(--u)) var(--line),
      0 calc(6 * var(--u)) calc(14 * var(--u)) calc(-10 * var(--u)) rgba(0, 0, 0, 0.55);
    color: var(--text);
    text-align: center;
    cursor: pointer;
    transition:
      box-shadow var(--dur-fast) var(--ease),
      background-color var(--dur-fast) var(--ease),
      opacity var(--dur-fast) var(--ease);
  }
  .tile:hover {
    box-shadow:
      var(--hi),
      0 0 0 calc(1 * var(--u)) var(--line-strong),
      0 calc(12 * var(--u)) calc(24 * var(--u)) calc(-12 * var(--u)) rgba(0, 0, 0, 0.75);
  }
  .tile.selected {
    background-color: var(--accent-soft);
    box-shadow:
      var(--hi),
      0 0 0 calc(1 * var(--u)) var(--accent-line),
      0 calc(12 * var(--u)) calc(24 * var(--u)) calc(-12 * var(--u)) rgba(0, 0, 0, 0.75);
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
    border-radius: calc(5 * var(--u));
    background: rgba(255, 255, 255, 0.07);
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
    background: rgba(245, 181, 69, 0.12);
    color: var(--warn);
  }
  .chip.red {
    background: rgba(var(--red-rgb), 0.14);
    color: var(--red);
  }
  .chip.mute {
    color: var(--muted);
  }
  .count {
    flex-shrink: 0;
    height: calc(16 * var(--u));
    display: inline-flex;
    align-items: center;
    padding: 0 calc(5 * var(--u));
    border-radius: calc(5 * var(--u));
    background: #0f1219;
    box-shadow: 0 0 0 calc(1 * var(--u)) var(--line);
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
  .tile.selected .label {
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
    border-radius: calc(6 * var(--u));
    background: rgba(255, 255, 255, 0.04);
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
  .tickets {
    flex-shrink: 0;
    display: inline-flex;
    align-items: center;
    gap: calc(4 * var(--u));
    color: var(--text);
  }
  .tickets + .more {
    margin-left: 0;
  }
  .tone-ok,
  .tone-ok > .amt {
    color: var(--ok);
  }
  .tone-warn,
  .tone-warn > .amt {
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
    .chip,
    .art,
    .sub,
    .mini {
      transition: none;
    }
  }
</style>
