<script>
  // Two or more ways next to each other: { name, label, hint }. The mark slides to the one that is picked, all are as wide
  let { items, value, onchange, label = "" } = $props();

  const at = $derived(items.findIndex((item) => item.name === value));
</script>

<div class="choice" role="radiogroup" aria-label={label} style="--many:{items.length};--at:{Math.max(0, at)}">
  <span class="mark" class:off={at < 0}></span>
  {#each items as item (item.name)}
    <button type="button" role="radio" aria-checked={value === item.name} onclick={() => onchange(item.name)}>
      <b class="cut">{item.label}</b>
      {#if item.hint}<small class="cut">{item.hint}</small>{/if}
    </button>
  {/each}
</div>

<style>
  .choice {
    --gap: calc(4 * var(--u));
    position: relative;
    display: grid;
    grid-template-columns: repeat(var(--many), minmax(0, 1fr));
    padding: var(--gap);
    border-radius: calc(16 * var(--u));
    background: rgba(3, 5, 9, 0.5);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--line-strong);
  }
  .mark {
    position: absolute;
    top: var(--gap);
    bottom: var(--gap);
    left: var(--gap);
    width: calc((100% - 2 * var(--gap)) / var(--many));
    border-radius: calc(12 * var(--u));
    background: linear-gradient(180deg, rgba(var(--accent-rgb), 0.5), rgba(var(--accent-rgb), 0.2) 60%, rgba(5, 12, 20, 0.6));
    transform: translateX(calc(var(--at) * 100%));
    transition:
      transform var(--dur) var(--ease),
      opacity var(--dur) var(--ease);
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--accent);
  }
  .off {
    opacity: 0;
  }
  button {
    position: relative;
    display: grid;
    align-content: center;
    min-width: 0;
    min-height: calc(46 * var(--u));
    padding: calc(4 * var(--u)) calc(10 * var(--u));
    border: 0;
    background: none;
    color: var(--muted);
    text-align: center;
    cursor: pointer;
    transition: color var(--dur-fast) var(--ease);
  }
  button:hover,
  button[aria-checked="true"] {
    color: var(--text);
  }
  b {
    font-family: var(--font-head);
    font-size: calc(14 * var(--u));
    font-weight: 600;
    line-height: 1.4;
  }
  small {
    font-size: calc(13 * var(--u));
    line-height: 1.4;
  }
</style>
