<script>
  import Icon from "./Icon.svelte";

  // All as wide, so the mark only slides. { name, label, icon }
  let { items, value, onchange, label = "", flat = false } = $props();

  const at = $derived(Math.max(0, items.findIndex((item) => item.name === value)));
</script>

<div class="tabs" class:flat role="tablist" aria-label={label} style="--many:{items.length};--at:{at}">
  <span class="mark"></span>
  {#each items as item (item.name)}
    <button type="button" role="tab" aria-selected={item.name === value} onclick={() => onchange(item.name)}>
      {#if item.icon}<Icon name={item.icon} size={17} />{/if}<span class="cut">{item.label}</span>
    </button>
  {/each}
</div>

<style>
  .tabs {
    --gap: calc(3 * var(--u));
    position: relative;
    display: grid;
    grid-template-columns: repeat(var(--many), minmax(0, 1fr));
    height: calc(40 * var(--u));
    padding: var(--gap);
    border-radius: 999px;
    background: rgba(3, 5, 9, 0.5);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--line-strong);
  }
  .mark {
    position: absolute;
    top: var(--gap);
    bottom: var(--gap);
    left: var(--gap);
    width: calc((100% - 2 * var(--gap)) / var(--many));
    border-radius: 999px;
    background: linear-gradient(180deg, rgba(var(--accent-rgb), 0.5), rgba(var(--accent-rgb), 0.2) 60%, rgba(5, 12, 20, 0.6));
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--accent), 0 0 0 calc(3 * var(--u)) rgba(150, 170, 200, 0.12);
    transform: translateX(calc(var(--at) * 100%));
    transition: transform var(--dur) var(--ease);
  }
  .flat {
    background: none;
    box-shadow: none;
  }
  .flat .mark {
    background: rgba(255, 255, 255, 0.1);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.2);
  }
  button {
    position: relative;
    display: flex;
    align-items: center;
    justify-content: center;
    gap: calc(6 * var(--u));
    min-width: 0;
    padding: 0 calc(6 * var(--u));
    border: 0;
    border-radius: 999px;
    background: none;
    color: var(--muted);
    font-family: var(--font-head);
    font-size: calc(14 * var(--u));
    font-weight: 600;
    cursor: pointer;
    transition: color var(--dur) var(--ease);
  }
  button:hover,
  button[aria-selected="true"] {
    color: var(--text);
  }
  button :global(svg) {
    transition: color var(--dur) var(--ease);
  }
  button[aria-selected="true"] :global(svg) {
    color: var(--accent);
  }
</style>
