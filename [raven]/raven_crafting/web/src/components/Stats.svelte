<script>
  import Swap from "./Swap.svelte";
  import SubtleNumber from "./SubtleNumber.svelte";
  import TextSwap from "./TextSwap.svelte";
  import { t } from "../lib/state.svelte.js";
  import { percent } from "../lib/format.js";

  let { v, left = false } = $props();
</script>

<Swap key={v.key} class="stats">
  <dl class:left>
    {#each v.stats as stat (stat.name)}
      <div class={stat.tone}>
        <dt>{stat.label}</dt>
        <dd>
          {#if stat.name === "chance"}
            <TextSwap value={v.guarantee?.due ? "sure" : v.chance == null ? "unknown" : "number"}>
              {#snippet children(k)}
                {#if k === "number"}<SubtleNumber value={v.chance ?? 0} format={percent} />%{:else}{t(k)}{/if}
              {/snippet}
            </TextSwap>
          {:else}
            {stat.text}
          {/if}
        </dd>
      </div>
    {/each}
  </dl>
</Swap>

<style>
  :global(.stats) {
    flex-shrink: 0;
    max-width: 100%;
    align-self: stretch;
  }
  dl {
    max-width: 100%;
    height: calc(37 * var(--u));
    display: flex;
    justify-content: center;
    margin: 0;
  }
  dl.left {
    justify-content: flex-start;
  }
  dl > div {
    min-width: 0;
    padding: 0 calc(12 * var(--u));
    box-shadow: calc(-1 * var(--u)) 0 0 var(--line-strong);
  }
  dl > div:first-child {
    box-shadow: none;
  }
  .left > div:first-child {
    padding-left: 0;
  }
  dt {
    font-family: var(--font-body);
    font-size: calc(10.5 * var(--u));
    line-height: 1.3;
    color: var(--muted);
    white-space: nowrap;
  }
  dd {
    margin: calc(1 * var(--u)) 0 0;
    font-family: var(--font-head);
    font-size: calc(16 * var(--u));
    font-weight: 600;
    line-height: 1.3;
    white-space: nowrap;
  }
  dt,
  dd {
    overflow: hidden;
    text-overflow: ellipsis;
  }
  dd :global(.t-text-swap) {
    display: inline-block;
  }
  .sure dd {
    color: var(--ok);
  }
  .warn dd {
    color: var(--warn);
  }
</style>
