<script>
  import Tabs from "./Tabs.svelte";
  import { rowName, ui, value } from "../lib/ui.svelte.js";

  // One palette for both colours of a hair or a make-up, with a switch between them
  let { rows, onpick } = $props();

  let which = $state(rows[0].key);
  const row = $derived(rows.find((one) => one.key === which) ?? rows[0]);
  const palette = $derived(ui.palettes[row.palette] ?? []);
</script>

<section>
  {#if rows.length > 1}
    <Tabs items={rows.map((one) => ({ name: one.key, label: rowName(one.key) }))} value={which} onchange={(name) => (which = name)} />
  {:else}
    <h4>{rowName(row.key)}</h4>
  {/if}
  <div class="tints">
    {#each palette as [r, g, b], n (n)}
      <button type="button" class:on={value(row.key) === n} style="background:rgb({r},{g},{b})" aria-label="{rowName(row.key)} {n + 1}" onclick={() => onpick({ [row.key]: n })}></button>
    {/each}
  </div>
</section>

<style>
  section {
    display: grid;
    gap: calc(10 * var(--u));
  }
  h4 {
    margin: 0;
    font-size: calc(14 * var(--u));
    font-weight: 500;
    color: var(--text-2);
  }
  .tints {
    display: grid;
    grid-template-columns: repeat(16, minmax(0, 1fr));
    gap: calc(4 * var(--u));
  }
  button {
    position: relative;
    aspect-ratio: 1;
    padding: 0;
    border: 0;
    border-radius: calc(5 * var(--u));
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.14);
    cursor: pointer;
    transition: transform var(--dur-fast) var(--ease);
  }
  button:hover {
    transform: scale(1.12);
  }
  .on {
    z-index: 1;
    box-shadow:
      0 0 0 calc(2 * var(--u)) var(--surface-1),
      0 0 0 calc(4 * var(--u)) var(--accent);
  }
</style>
