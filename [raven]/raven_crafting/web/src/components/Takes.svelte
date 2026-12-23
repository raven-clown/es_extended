<script>
  import Part from "./Part.svelte";
  import Slot from "./Slot.svelte";
  import Swap from "./Swap.svelte";
  import VaultPicker from "./VaultPicker.svelte";
  import { t } from "../lib/state.svelte.js";

  let { v, rows = false } = $props();
</script>

{#if v.takes.length > 0}
  <section class:plate={!rows}>
    <div class="line">
      <h3>{t("takes")}</h3>
      {#if v.vaults.length > 0}<VaultPicker {v} />{/if}
    </div>
    <Swap key={v.key}>
      <div class={rows ? "rows" : "slots"} style="--n:{v.takes.length > 4 ? 5 : 4}">
        {#each v.takes as row (row.key)}
          {#if rows}
            <Part thing={row.thing} have={row.have} need={row.need} tool={row.tool} note={row.tool ? row.note : ""} />
          {:else}
            <Slot thing={row.thing} need={row.need} tool={row.tool} lacking={row.lacking} note={row.note} />
          {/if}
        {/each}
      </div>
    </Swap>
  </section>
{/if}

<style>
  section {
    flex-shrink: 0;
    min-width: 0;
    display: flex;
    flex-direction: column;
    gap: calc(8 * var(--u));
  }
  .plate {
    gap: calc(10 * var(--u));
    padding: calc(9 * var(--u)) calc(10 * var(--u)) calc(10 * var(--u));
  }
  .line {
    min-width: 0;
    height: calc(28 * var(--u));
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: calc(12 * var(--u));
  }
  h3 {
    flex-shrink: 0;
    margin: 0;
    font-family: var(--font-head);
    font-size: calc(12.5 * var(--u));
    font-weight: 600;
    color: var(--text);
  }
  .slots {
    display: flex;
    flex-wrap: wrap;
    justify-content: center;
    gap: calc(8 * var(--u));
  }
  .rows {
    display: flex;
    flex-direction: column;
    gap: calc(6 * var(--u));
  }
</style>
