<script>
  import Icon from "./Icon.svelte";
  import { iconName } from "../lib/icons.js";
  import { tooltip } from "../lib/tip.svelte.js";

  // compact shows only the icons, key on an item shows the key that picks it
  let { items = [], value, onchange, compact = false } = $props();

  let bar;
  let pill;
  let painted = false;

  function moveTo(animate) {
    if (!bar || !pill) return;
    const tab = bar.querySelector('.t-tab[aria-selected="true"]') || bar.querySelector(".t-tab");
    if (!tab) return;
    if (!animate) {
      const prev = pill.style.transition;
      pill.style.transition = "none";
      pill.style.transform = `translateX(${tab.offsetLeft}px)`;
      pill.style.width = `${tab.offsetWidth}px`;
      void pill.offsetWidth;
      pill.style.transition = prev;
    } else {
      pill.style.transform = `translateX(${tab.offsetLeft}px)`;
      pill.style.width = `${tab.offsetWidth}px`;
    }
  }

  $effect(() => {
    value;
    items.length;
    moveTo(painted);
    painted = true;
  });

  $effect(() => {
    if (!bar) return;
    const ro = new ResizeObserver(() => moveTo(false));
    ro.observe(bar);
    document.fonts?.ready.then(() => moveTo(false));
    return () => ro.disconnect();
  });
</script>

<div class="t-tabs seg" class:compact role="tablist" bind:this={bar}>
  <span class="t-tabs-pill" bind:this={pill}></span>
  {#each items as f (f.name)}
    <button
      type="button"
      class="t-tab"
      role="tab"
      aria-selected={value === f.name ? "true" : "false"}
      aria-label={compact ? f.label : undefined}
      use:tooltip={compact || f.key ? { title: f.label } : null}
      onclick={() => value !== f.name && onchange(f.name)}
    >
      {#if f.key}<span class="kcap">{f.key}</span>{/if}
      {#if !f.key || compact}
        <Icon name={iconName(f.icon, iconName(f.name, "grid"))} size={compact ? 15 : 14} />
      {/if}
      {#if !compact}<span class="word">{f.label}</span>{/if}
    </button>
  {/each}
</div>

<style>
  .seg {
    flex-shrink: 0;
    max-width: 100%;
    box-shadow: var(--hi), 0 0 0 calc(1 * var(--u)) var(--line);
  }
  .t-tab {
    display: inline-flex;
    align-items: center;
    gap: calc(6 * var(--u));
    font-family: var(--font-head);
    font-size: calc(12 * var(--u));
    font-weight: 600;
    white-space: nowrap;
  }
  .compact .t-tab {
    padding: 0 calc(9 * var(--u));
  }
  .word {
    max-width: var(--word, none);
    overflow: hidden;
    text-overflow: ellipsis;
  }
  .t-tab :global(.icon) {
    opacity: 0.75;
    transition: opacity var(--tabs-dur) var(--tabs-ease), color var(--tabs-dur) var(--tabs-ease);
  }
  .t-tab[aria-selected="true"] :global(.icon) {
    opacity: 1;
    color: var(--accent);
  }
  .seg :global(.t-tabs-pill) {
    box-shadow:
      var(--hi),
      0 0 0 calc(1 * var(--u)) var(--line-strong),
      0 0 calc(14 * var(--u)) calc(-6 * var(--u)) rgba(var(--accent-rgb), 0.45);
  }
</style>
