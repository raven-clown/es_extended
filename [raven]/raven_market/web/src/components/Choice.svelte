<script>
  import Icon from "./Icon.svelte";

  // Two or more ways next to each other: { name, label, hint, icon }. The light glides to the one that is picked, all are as wide
  let { items, value, onchange, label = "" } = $props();

  const at = $derived(items.findIndex((item) => item.name === value));
</script>

<div class="choice" role="radiogroup" aria-label={label} style="--many:{items.length};--at:{Math.max(0, at)}">
  <span class="mark r-on" class:off={at < 0}></span>
  {#each items as item (item.name)}
    <button type="button" role="radio" aria-checked={value === item.name} onclick={() => onchange(item.name)}>
      {#if item.icon}
        <span class="discs">
          <i class="r-disc off" style="--size:32"><Icon name={item.icon} /></i>
          <i class="r-disc lit" style="--size:32"><Icon name={item.icon} /></i>
        </span>
      {/if}
      <span class="words"><b class="cut">{item.label}</b>{#if item.hint}<small class="cut">{item.hint}</small>{/if}</span>
    </button>
  {/each}
</div>

<style>
  .choice {
    --gap: calc(10 * var(--u));
    position: relative;
    isolation: isolate;
    display: grid;
    grid-template-columns: repeat(var(--many), minmax(0, 1fr));
    gap: var(--gap);
  }
  .mark {
    position: absolute;
    top: 0;
    bottom: 0;
    left: 0;
    z-index: -1;
    width: calc((100% - (var(--many) - 1) * var(--gap)) / var(--many));
    border-radius: 999px;
    transform: translateX(calc(var(--at) * (100% + var(--gap))));
    transition:
      transform var(--dur) var(--ease),
      opacity var(--dur) var(--ease);
  }
  .mark.off {
    opacity: 0;
  }
  button {
    position: relative;
    display: flex;
    align-items: center;
    justify-content: center;
    gap: calc(12 * var(--u));
    min-width: 0;
    height: calc(48 * var(--u));
    padding: 0 calc(12 * var(--u)) 0 calc(8 * var(--u));
    border: 0;
    border-radius: 999px;
    background: none;
    color: var(--text-2);
    cursor: pointer;
    transition: color var(--dur-fast) var(--ease);
  }
  button::before {
    content: "";
    position: absolute;
    inset: 0;
    z-index: -2;
    border-radius: inherit;
    background: linear-gradient(180deg, #0a0c13, #12151e);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.14);
  }
  button:hover,
  button[aria-checked="true"] {
    color: var(--text);
  }
  .discs {
    position: relative;
    flex: none;
  }
  .lit {
    position: absolute;
    inset: 0;
    opacity: 0;
    transition: opacity var(--dur) var(--ease);
  }
  button[aria-checked="true"] .lit {
    opacity: 1;
  }
  .words {
    display: grid;
    min-width: 0;
    text-align: left;
  }
  .discs + .words {
    flex: 1;
  }
  b {
    font-family: var(--font-head);
    font-size: calc(14 * var(--u));
    font-weight: 600;
    line-height: 1.35;
  }
  small {
    font-family: var(--font-head);
    font-size: calc(14 * var(--u));
    font-weight: 600;
    line-height: 1.35;
    color: var(--money);
  }
</style>
