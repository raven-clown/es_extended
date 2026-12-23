<script>
  import Art from "./Art.svelte";
  import { isBig } from "../lib/state.svelte.js";
  import { got } from "../lib/game.svelte.js";

  let { row, size = 150 } = $props();

  const g = $derived(got(row));
  const rare = $derived(!g.blank && (row.prize.rarity ?? 1) > 1);
</script>

<div class="loot air" class:rare class:big={isBig(row.prize)} class:points={g.points} style="--t:{size};--rarity:{g.tone}">
  <span class="aura"></span>
  <span class="art"><Art prize={row.prize} size={size * 0.62} /></span>
  <b>{g.title}</b>
  {#if g.amount}<span class="amount" class:money={row.prize.kind === "account" && !g.points}>{g.amount}</span>{/if}
  {#if g.rank}<small>{g.rank}</small>{/if}
</div>

<style>
  .loot {
    --e: calc(var(--t) * var(--u) / 150);
    position: relative;
    width: calc(var(--t) * var(--u));
    display: flex;
    flex-direction: column;
    align-items: center;
    line-height: 1.3;
    text-align: center;
    text-shadow: 0 0 calc(3 * var(--u)) rgba(5, 7, 12, 0.95), 0 0 calc(9 * var(--u)) rgba(5, 7, 12, 0.9), 0 0 calc(18 * var(--u)) rgba(5, 7, 12, 0.7);
  }
  .art {
    position: relative;
    margin-bottom: calc(6 * var(--e));
  }
  .aura {
    position: absolute;
    left: 50%;
    top: calc(-14 * var(--e));
    width: calc(130 * var(--e));
    height: calc(130 * var(--e));
    margin-left: calc(-65 * var(--e));
    background: radial-gradient(closest-side, var(--rarity), transparent);
    opacity: 0.16;
  }
  .rare .aura {
    opacity: 0.42;
  }
  .big .aura {
    opacity: 0.75;
  }
  b,
  .amount,
  small {
    position: relative;
    max-width: calc(100% + 44 * var(--u));
    margin: calc(-22 * var(--u));
    padding: calc(22 * var(--u));
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
  }
  b {
    font-family: var(--font-head);
    font-size: calc(16 * var(--e));
    font-weight: 600;
  }
  .amount {
    font-family: var(--font-head);
    font-size: calc(15 * var(--e));
    font-weight: 600;
  }
  .money {
    color: #8fe6bb;
  }
  small {
    font-size: calc(12.5 * var(--e));
    color: #dfe4ee;
  }
  .points .art {
    opacity: 0.45;
  }
  .points .amount {
    color: var(--accent);
  }
</style>
