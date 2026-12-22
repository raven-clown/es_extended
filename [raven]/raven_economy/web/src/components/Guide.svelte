<script>
  import Icon from "./Icon.svelte";
  import Art from "./Art.svelte";
  import { ui, t } from "../lib/state.svelte.js";
  import { toneOf } from "../lib/offers.js";
  import { money, moneyFull, sc } from "../lib/format.js";
  import { fadeBlur, shuffle, tileIn, tileOut, remember } from "../lib/motion.js";

  let { query = "", onwaypoint } = $props();
  let openId = $state(null);

  const searching = $derived(query.trim().length > 0);
  const shops = $derived.by(() => {
    const list = ui.guide?.shops ?? [];
    const q = query.trim().toLowerCase();
    if (!q) return list;
    return list
      .map((s) => ({ ...s, offers: s.offers.filter((o) => o.label.toLowerCase().includes(q) || o.item.toLowerCase().includes(q)) }))
      .filter((s) => s.label.toLowerCase().includes(q) || s.offers.length > 0);
  });

  let list;
  const rowLists = {};

  $effect.pre(() => {
    shops.length;
    for (const s of shops) {
      s.id;
      s.offers.length;
      for (const o of s.offers) o.id;
    }
    remember(list);
    for (const el of Object.values(rowLists)) remember(el);
  });

  $effect(() => {
    if (openId == null && shops.length > 0) openId = shops[0].id;
  });
</script>

<div class="guide" bind:this={list}>
  {#each shops as s (s.id)}
    {@const open = openId === s.id || searching}
    <div class="shop-cell" animate:shuffle out:tileOut>
    <div class="shop t-acc" class:open data-open={open ? "true" : "false"} in:tileIn>
      <div class="bar">
        <button type="button" class="toggle" aria-expanded={open} onclick={() => (openId = openId === s.id ? "" : s.id)}>
          <span class="ic"><Icon name={s.icon ?? "cart"} size={16} /></span>
          <span class="names">
            <span class="title">{sc(s.label)}</span>
            {#if s.description}<span class="desc">{s.description}</span>{/if}
          </span>
          <span class="n">{s.offers.length}</span>
          <span class="chev t-acc-chevron"><Icon name="chev-down" size={14} /></span>
        </button>
        <button type="button" class="go" onclick={() => onwaypoint(s.coords)}><Icon name="pin" size={13} /><span>{t("go")}</span></button>
      </div>
      <div class="drawer t-acc-panel">
        <div class="inner t-acc-panel-inner">
          <div class="rows" bind:this={rowLists[s.id]}>
            {#each s.offers as o (o.id)}
              <div class="row" animate:shuffle in:tileIn out:tileOut>
                <span class="well"><Art e={{ t: "item", name: o.item, count: o.count }} /></span>
                <span class="label">{o.label}{#if o.count > 1}<span class="x"> x{o.count}</span>{/if}</span>
                <span class="cap">{o.trade === "sell" ? t("sells_for") : t("costs")}</span>
                <span class="amt tone-{toneOf({ t: 'account', name: o.account })}" title={moneyFull(o.price)}>{money(o.price)}</span>
                {#if ui.guide?.sources?.[o.item]}
                  <button type="button" class="find" onclick={() => onwaypoint(ui.guide.sources[o.item])}><Icon name="map" size={12} /><span>{t("find")}</span></button>
                {:else}
                  <span class="find-space"></span>
                {/if}
              </div>
            {/each}
            {#if s.exchanges > 0}
              <div class="more"><Icon name="swap" size={12} /><span>+{s.exchanges} {t("trade")}</span></div>
            {/if}
          </div>
        </div>
      </div>
    </div>
    </div>
  {/each}
  {#if shops.length === 0}
    <div class="empty" transition:fadeBlur>
      <span class="eic"><Icon name="map" size={22} /></span>
      <b>{t("empty")}</b>
    </div>
  {/if}
</div>

<style>
  .guide {
    --bleed: calc(4 * var(--u));
    position: relative;
    flex: 1;
    min-height: 0;
    display: flex;
    flex-direction: column;
    gap: calc(8 * var(--u));
    margin: calc(var(--bleed) * -1);
    padding: var(--bleed);
    overflow-y: auto;
  }
  .shop {
    flex-shrink: 0;
    border-radius: calc(10 * var(--u));
    background: var(--glass-card);
    box-shadow: var(--hi), 0 0 0 calc(1 * var(--u)) var(--line);
    transition: box-shadow var(--dur-fast) var(--ease);
  }
  .shop.open {
    box-shadow: var(--hi), 0 0 0 calc(1 * var(--u)) var(--line-strong);
  }
  .bar {
    display: flex;
    align-items: center;
    gap: calc(8 * var(--u));
    padding: calc(8 * var(--u)) calc(10 * var(--u)) calc(8 * var(--u)) calc(8 * var(--u));
  }
  .toggle {
    flex: 1;
    min-width: 0;
    display: flex;
    align-items: center;
    gap: calc(10 * var(--u));
    padding: 0;
    border: 0;
    background: transparent;
    color: inherit;
    text-align: left;
    cursor: pointer;
  }
  .ic {
    width: calc(34 * var(--u));
    height: calc(34 * var(--u));
    flex-shrink: 0;
    display: flex;
    align-items: center;
    justify-content: center;
    border-radius: calc(9 * var(--u));
    background: var(--accent-soft);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(var(--accent-rgb), 0.2);
    color: var(--accent);
  }
  .names {
    flex: 1;
    min-width: 0;
    display: flex;
    flex-direction: column;
    gap: calc(1 * var(--u));
  }
  .title {
    font-family: var(--font-head);
    font-size: calc(13.5 * var(--u));
    font-weight: 600;
    color: var(--text);
  }
  .desc {
    font-family: var(--font-body);
    font-size: calc(11 * var(--u));
    color: var(--muted);
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
  }
  .n {
    min-width: calc(20 * var(--u));
    height: calc(20 * var(--u));
    padding: 0 calc(6 * var(--u));
    display: inline-grid;
    place-items: center;
    border-radius: 999px;
    background: rgba(255, 255, 255, 0.06);
    color: var(--muted);
    font-family: var(--font-head);
    font-size: calc(10.5 * var(--u));
    font-weight: 600;
    font-variant-numeric: tabular-nums;
  }
  .chev {
    display: flex;
    color: var(--muted);
  }
  .go,
  .find {
    height: calc(28 * var(--u));
    display: inline-flex;
    align-items: center;
    gap: calc(5 * var(--u));
    padding: 0 calc(10 * var(--u));
    border: 0;
    border-radius: 999px;
    background: var(--surface-2);
    box-shadow: var(--hi), inset 0 0 0 calc(1 * var(--u)) var(--line);
    color: var(--text-2);
    font-family: var(--font-head);
    font-size: calc(11.5 * var(--u));
    font-weight: 600;
    cursor: pointer;
    transition:
      color var(--dur-fast) var(--ease),
      box-shadow var(--dur-fast) var(--ease);
  }
  .go:hover,
  .find:hover {
    color: var(--text);
    box-shadow: var(--hi), inset 0 0 0 calc(1 * var(--u)) var(--line-strong);
  }
  .find {
    height: calc(24 * var(--u));
    padding: 0 calc(8 * var(--u));
    font-size: calc(10.5 * var(--u));
  }
  .find-space {
    width: calc(58 * var(--u));
  }
  .shop-cell {
    flex-shrink: 0;
  }
  .rows {
    position: relative;
    display: flex;
    flex-direction: column;
    gap: calc(4 * var(--u));
    padding: 0 calc(10 * var(--u)) calc(10 * var(--u));
  }
  .row {
    display: flex;
    align-items: center;
    gap: calc(10 * var(--u));
    height: calc(38 * var(--u));
    padding: 0 calc(4 * var(--u)) 0 calc(4 * var(--u));
    border-radius: calc(8 * var(--u));
    background: rgba(255, 255, 255, 0.025);
  }
  .well {
    width: calc(28 * var(--u));
    height: calc(28 * var(--u));
    flex-shrink: 0;
    padding: calc(3 * var(--u));
    border-radius: calc(7 * var(--u));
    background: var(--surface-2);
  }
  .well :global(.ph) {
    border-radius: calc(5 * var(--u));
  }
  .well :global(.ph span) {
    font-size: calc(10 * var(--u));
  }
  .label {
    flex: 1;
    min-width: 0;
    font-family: var(--font-body);
    font-size: calc(12 * var(--u));
    font-weight: 500;
    color: var(--text);
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
  }
  .x {
    color: var(--muted);
  }
  .cap {
    font-family: var(--font-head);
    font-size: calc(10.5 * var(--u));
    color: var(--muted);
  }
  .amt {
    min-width: calc(64 * var(--u));
    text-align: right;
    font-family: var(--font-head);
    font-size: calc(12.5 * var(--u));
    font-weight: 600;
    font-variant-numeric: tabular-nums;
    white-space: nowrap;
  }
  .tone-ok {
    color: var(--ok);
  }
  .tone-warn {
    color: var(--warn);
  }
  .tone-text {
    color: var(--text);
  }
  .more {
    display: flex;
    align-items: center;
    gap: calc(6 * var(--u));
    height: calc(26 * var(--u));
    padding: 0 calc(8 * var(--u));
    font-family: var(--font-head);
    font-size: calc(11 * var(--u));
    color: var(--muted);
  }
  .empty {
    position: absolute;
    inset: 0;
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    gap: calc(10 * var(--u));
    color: var(--muted);
  }
  .eic {
    width: calc(46 * var(--u));
    height: calc(46 * var(--u));
    display: flex;
    align-items: center;
    justify-content: center;
    border-radius: calc(12 * var(--u));
    background: var(--surface-2);
    box-shadow: var(--hi), 0 0 0 calc(1 * var(--u)) var(--line);
  }
  .empty b {
    font-family: var(--font-head);
    font-size: calc(13 * var(--u));
    font-weight: 600;
    color: var(--text-2);
  }
  @media (prefers-reduced-motion: reduce) {
    .shop {
      transition: none;
    }
  }
</style>
