<script>
  import Boxart from "./Boxart.svelte";
  import Price from "../Price.svelte";
  import { closedOf, shop, visit, w } from "../../lib/shop.svelte.js";
  import { ui } from "../../lib/state.svelte.js";
  import { fill, num, span } from "../../lib/format.js";

  let { set, size = 150, wide = false } = $props();

  const shut = $derived(closedOf(set));
  const own = $derived(set.token ? shop.numbers.customs[set.token] ?? 0 : 0);
  const prices = $derived(
    set.ways.filter((way) => !(set.token && way.length === 1 && way[0].name === set.token)).map((way) => way.map((thing) => ({ id: thing.id, thing, count: thing.count, was: 0 }))),
  );
</script>

<button type="button" class="case" class:wide class:shut={!!shut} disabled={!!shut} onclick={() => visit(set)}>
  <Boxart {set} {size} />
  <span class="body">
    <b>{set.label}</b>
    <small>{set.description ?? ""}</small>
    <span class="foot">
      {#if shut}{shut.seconds > 0 ? fill(w("opens"), span(shut.seconds, ui.locale)) : w("closed")}
      {:else if set.kind === "pick" && set.rotate}{ui.locale.shelf?.[set.rotate] ?? ""}
      {:else if prices.length}<Price {prices} size={25} />{/if}
    </span>
  </span>
  {#if own > 0}<span class="own">{fill(w("owned"), num(own))}</span>{/if}
</button>

<style>
  .case {
    position: relative;
    display: flex;
    flex-direction: column;
    align-items: center;
    min-width: 0;
    min-height: 0;
    padding: calc(26 * var(--u)) calc(18 * var(--u)) calc(20 * var(--u));
    overflow: hidden;
    border: 0;
    border-radius: calc(12 * var(--u));
    background: linear-gradient(180deg, rgba(24, 29, 43, 0.9), rgba(13, 16, 25, 0.94));
    color: var(--text);
    font: inherit;
    text-align: center;
    cursor: pointer;
    transition: background-color var(--dur) var(--ease);
  }
  .body {
    position: relative;
    display: flex;
    flex-direction: column;
    align-items: center;
    gap: calc(3 * var(--u));
    min-width: 0;
    max-width: 100%;
    margin-top: calc(20 * var(--u));
    line-height: 1.35;
  }
  b {
    font-family: var(--font-head);
    font-size: calc(21 * var(--u));
    font-weight: 600;
  }
  small {
    min-height: calc(20 * var(--u));
    font-size: calc(15 * var(--u));
    color: var(--text-2);
  }
  .foot {
    display: flex;
    align-items: center;
    min-height: calc(30 * var(--u));
    margin-top: calc(8 * var(--u));
    font-size: calc(15 * var(--u));
    color: var(--text-2);
  }
  .foot :global(.prices) {
    color: var(--text);
  }
  .wide {
    flex-direction: row;
    gap: calc(14 * var(--u));
    padding: calc(14 * var(--u)) calc(24 * var(--u)) calc(14 * var(--u)) calc(10 * var(--u));
    text-align: left;
  }
  .wide > :global(.art) {
    flex-shrink: 0;
    width: 52%;
  }
  .wide .body {
    align-items: flex-start;
    margin: 0;
  }
  .own {
    position: absolute;
    right: calc(12 * var(--u));
    top: calc(12 * var(--u));
    padding: calc(1 * var(--u)) calc(9 * var(--u));
    border-radius: calc(6 * var(--u));
    background: var(--accent);
    font-family: var(--font-head);
    font-size: calc(14 * var(--u));
    font-weight: 600;
    color: #04121d;
  }
  .shut {
    cursor: default;
  }
  .shut > :global(.art) {
    opacity: 0.35;
  }
</style>
