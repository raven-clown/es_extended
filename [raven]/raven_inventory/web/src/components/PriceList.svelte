<script>
  import { ui } from "../lib/state.svelte.js";
  import { formatAmount, imagesOf } from "../lib/items.js";
  import { haveOf } from "../lib/vaults.js";
  import Picture from "./Picture.svelte";

  let { price = [] } = $props();

  const t = $derived(ui.config.locale);
  const rows = $derived(price.map((p) => ({ ...p, type: p.kind, now: haveOf(ui.items, p) })));
</script>

{#if rows.length}
  <div class="price">
    {#each rows as p, i (i)}
      <div class="need" class:short={p.now < p.count}>
        <span class="pic"><Picture srcs={imagesOf(ui.config, ui.images, ui.pieces, p)} label={p.label} glyph={p.kind === "accounts" ? "cash" : p.kind === "weapon" ? "pistol" : "box"} /></span>
        <span class="label">{p.label}{#if p.keep}<i>{t.price_keep}</i>{/if}</span>
        <span class="num"><b>{formatAmount(p, p.now)}</b> / {formatAmount(p, p.count)}</span>
      </div>
    {/each}
  </div>
{:else}
  <div class="free">{t.price_free}</div>
{/if}

<style>
  .price {
    display: flex;
    flex-direction: column;
    gap: calc(6 * var(--u));
  }
  .need {
    display: flex;
    align-items: center;
    gap: calc(9 * var(--u));
    font-family: var(--font-head);
    font-size: calc(12 * var(--u));
  }
  .pic {
    width: calc(26 * var(--u));
    height: calc(26 * var(--u));
    flex-shrink: 0;
    font-size: calc(18 * var(--u));
  }
  .label {
    flex: 1;
    min-width: 0;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    color: var(--text-2);
  }
  .label i {
    margin-left: calc(7 * var(--u));
    font-style: normal;
    font-size: calc(10.5 * var(--u));
    color: var(--muted);
  }
  .num {
    flex-shrink: 0;
    color: var(--muted);
    font-variant-numeric: tabular-nums;
  }
  .num b {
    font-weight: 600;
    color: var(--text);
  }
  .short .num b {
    color: var(--red);
  }
  .free {
    font-family: var(--font-head);
    font-size: calc(12 * var(--u));
    color: var(--text-2);
  }
</style>
