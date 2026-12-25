<script>
  import Icon from "./Icon.svelte";
  import { sideways } from "../lib/scroll.js";

  let { items, value, onchange, label = "" } = $props();

  let bar = $state();
  let mark = $state({ x: 0, w: 0 });
  let still = $state(true);

  $effect(() => {
    void items.length;
    const tab = bar?.querySelectorAll(".t-tab")[items.findIndex((item) => item.name === value)];
    if (!tab) return;
    const place = () => (mark = { x: tab.offsetLeft, w: tab.offsetWidth });
    place();
    const sizes = new ResizeObserver(place);
    sizes.observe(tab);
    const id = requestAnimationFrame(() => (still = false));
    return () => {
      sizes.disconnect();
      cancelAnimationFrame(id);
    };
  });

  function pick(name, node) {
    if (name === value) return;
    onchange(name);
    node.scrollIntoView({ behavior: "smooth", inline: "nearest", block: "nearest" });
  }
</script>

<div class="scroll" use:sideways>
  <div class="t-tabs" role="tablist" aria-label={label} bind:this={bar}>
    <span class="t-tabs-pill" class:still style="transform:translateX({mark.x}px);width:{mark.w}px"></span>
    {#each items as item (item.name)}
      <button type="button" class="t-tab" role="tab" aria-selected={value === item.name} onclick={(e) => pick(item.name, e.currentTarget)}>
        <Icon name={item.icon ?? "box"} size={16} />{item.label ?? item.name}
      </button>
    {/each}
  </div>
</div>

<style>
  .scroll {
    min-width: 0;
    overflow-x: auto;
    border-radius: 999px;
  }
  .t-tabs {
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--line);
  }
  .t-tab {
    display: inline-flex;
    flex-shrink: 0;
    align-items: center;
    gap: calc(7 * var(--u));
    font-family: var(--font-head);
    font-size: calc(13.5 * var(--u));
    font-weight: 600;
    white-space: nowrap;
  }
  .t-tab :global(svg) {
    opacity: 0.75;
    transition:
      opacity var(--dur) var(--ease),
      color var(--dur) var(--ease);
  }
  .t-tab[aria-selected="true"] :global(svg) {
    opacity: 1;
    color: var(--accent);
  }
  .t-tabs-pill {
    box-shadow:
      var(--hi),
      inset 0 0 0 calc(1 * var(--u)) var(--line-strong);
  }
  .still {
    transition: none;
  }
</style>
