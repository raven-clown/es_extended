<script>
  import Art from "./Art.svelte";
  import { t } from "../lib/state.svelte.js";
  import { busy, costs, game, paidFor, ways } from "../lib/game.svelte.js";
  import { fill } from "../lib/format.js";

  let { size = 48, column = false } = $props();

  const all = $derived(ways());
  const one = $derived(costs());
</script>

{#if all.length > 1}
  <div class="ways" class:column role="radiogroup" aria-label={t("pay")}>
    {#each all as way (way.id)}
      <button type="button" role="radio" aria-checked={way.on} class:on={way.on} class:lacking={way.lacking} disabled={busy()} onclick={() => Object.assign(game, { way: way.id, own: true })}>
        <span class="arts">{#each way.prices as price (price.id)}<Art prize={price.thing} size={all.length > 2 ? 26 : 34} price />{/each}</span>
        <span class="text"><b class:money={way.prices.length === 1 && way.prices[0].thing.kind === "account"}>{way.prices.map((p) => p.text).join(" + ")}</b><small>{fill(t("have"), way.prices.map((p) => p.held).join(" / "))}</small></span>
      </button>
    {/each}
  </div>
{:else if !paidFor()}
  <div class="cost">
    {#each one as price (price.id)}
      <span class="one" class:lacking={price.lacking}>
        <Art prize={price.thing} {size} price />
        <span class="text"><b class:money={price.thing.kind === "account"}>{price.text}</b><small>{fill(t("have"), price.held)}</small></span>
      </span>
    {:else}
      <b>{t("free")}</b>
    {/each}
  </div>
{/if}

<style>
  .cost {
    display: flex;
    flex-wrap: wrap;
    align-items: center;
    gap: calc(8 * var(--u)) calc(18 * var(--u));
    line-height: 1.3;
  }
  .one {
    display: flex;
    align-items: center;
    gap: calc(9 * var(--u));
    text-align: left;
  }
  .text {
    display: flex;
    flex-direction: column;
    white-space: nowrap;
  }
  b {
    font-family: var(--font-head);
    font-size: calc(18 * var(--u));
    font-weight: 600;
  }
  .money {
    color: #8fe6bb;
  }
  small {
    font-size: calc(14 * var(--u));
    color: var(--text-2);
  }
  .lacking small {
    color: var(--red);
  }
  .ways {
    display: flex;
    flex-wrap: wrap;
    gap: calc(7 * var(--u));
  }
  .column {
    flex-direction: column;
    align-items: stretch;
  }
  button {
    display: flex;
    align-items: center;
    gap: calc(8 * var(--u));
    min-height: calc(54 * var(--u));
    padding: calc(6 * var(--u)) calc(10 * var(--u)) calc(6 * var(--u)) calc(6 * var(--u));
    border: 0;
    border-radius: calc(14 * var(--u));
    background: var(--glass-card), rgba(12, 15, 23, 0.7);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.07), inset 0 calc(1 * var(--u)) 0 rgba(255, 255, 255, 0.1);
    color: var(--text);
    line-height: 1.25;
    text-align: left;
    text-shadow: none;
    cursor: pointer;
    transition:
      background-color var(--dur) var(--ease),
      box-shadow var(--dur) var(--ease);
  }
  button b {
    font-size: calc(16 * var(--u));
  }
  button small {
    font-size: calc(13 * var(--u));
  }
  button:hover:not(:disabled) {
    background-color: rgba(30, 36, 52, 0.8);
  }
  .on,
  .on:hover:not(:disabled) {
    background-color: rgba(var(--accent-rgb), 0.3);
    box-shadow:
      inset 0 0 0 calc(1.5 * var(--u)) var(--accent),
      0 0 calc(14 * var(--u)) rgba(var(--accent-rgb), 0.3);
  }
  button:disabled {
    cursor: default;
  }
  .arts {
    display: flex;
  }
</style>
