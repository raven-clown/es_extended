<script>
  import Art from "./Art.svelte";
  import { t } from "../lib/state.svelte.js";
  import { costs, paidFor } from "../lib/game.svelte.js";
  import { fill } from "../lib/format.js";

  let { size = 48 } = $props();

  const all = $derived(costs());
</script>

{#if !paidFor()}
  <div class="cost">
    {#each all as cost (cost.id)}
      <span class="one" class:lacking={cost.lacking}>
        <Art prize={cost.thing} {size} />
        <span><b class:money={!cost.label}>{cost.label ? `${cost.label} ` : ""}{cost.amount}</b><small>{fill(t("have"), cost.held)}</small></span>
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
  .one > span:last-child {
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
</style>
