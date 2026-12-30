<script>
  import Art from "./Art.svelte";
  import { t } from "../lib/state.svelte.js";
  import { short } from "../lib/format.js";

  let { prices, size = 24, all = true } = $props();

  const shown = $derived(all ? prices : prices.slice(0, 1));
  const text = (one, count) => (one.thing.kind === "account" ? `$${short(count)}` : one.thing.kind === "item" && count < 2 ? one.thing.label : short(count));
</script>

<span class="prices" style="--s:{size}">
  {#each shown as way, i (i)}
    <span class="way">
      {#each way as one (one.id)}
        <Art prize={one.thing} {size} tone="var(--accent)" price />{#if one.was}<s>{text(one, one.was)}</s>{/if}<b>{text(one, one.count)}</b>
      {:else}
        <b>{t("free")}</b>
      {/each}
    </span>
  {/each}
</span>

<style>
  .prices {
    display: inline-flex;
    flex-wrap: wrap;
    align-items: center;
    justify-content: center;
    gap: calc(2 * var(--u)) calc(12 * var(--u));
    font-family: var(--font-head);
    font-size: calc(var(--s) * 0.68 * var(--u));
    line-height: 1.2;
  }
  .way {
    display: inline-flex;
    align-items: center;
    gap: calc(5 * var(--u));
    white-space: nowrap;
  }
  .way + .way {
    padding-left: calc(12 * var(--u));
    box-shadow: calc(-1 * var(--u)) 0 0 var(--line-strong);
  }
  b {
    font-weight: 600;
  }
  s {
    font-weight: 500;
    color: var(--muted);
  }
</style>
