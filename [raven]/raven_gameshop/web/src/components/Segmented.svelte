<script>
  import Mark from "./Mark.svelte";
  import SubtleNumber from "./SubtleNumber.svelte";

  let { items = [], value, onchange } = $props();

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
    const ro = new ResizeObserver(() => moveTo(painted));
    ro.observe(bar);
    document.fonts?.ready.then(() => moveTo(false));
    return () => ro.disconnect();
  });
</script>

<div class="t-tabs seg" role="tablist" bind:this={bar}>
  <span class="t-tabs-pill" bind:this={pill}></span>
  {#each items as f (f.name)}
    <button type="button" class="t-tab" role="tab" aria-selected={value === f.name ? "true" : "false"} onclick={() => value !== f.name && onchange(f.name)}>
      {#if f.icon}<Mark icon={f.icon} size={14} />{/if}
      {#if f.dot}<span class="dot {f.dot}"></span>{/if}
      <span>{f.label}</span>
      {#if f.count != null}<span class="count"><SubtleNumber value={f.count} format={(n) => String(n)} /></span>{/if}
    </button>
  {/each}
</div>

<style>
  .seg {
    flex-shrink: 0;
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
  .t-tab :global(.icon) {
    opacity: 0.75;
    transition: opacity var(--tabs-dur) var(--tabs-ease), color var(--tabs-dur) var(--tabs-ease);
  }
  .t-tab[aria-selected="true"] :global(.icon) {
    opacity: 1;
    color: var(--accent);
  }
  .dot {
    width: calc(6 * var(--u));
    height: calc(6 * var(--u));
    border-radius: 50%;
    background: var(--faint);
    transition: background-color var(--dur) var(--ease);
  }
  .dot.ready {
    background: var(--ok);
  }
  .count {
    min-width: calc(18 * var(--u));
    height: calc(18 * var(--u));
    padding: 0 calc(5 * var(--u));
    display: inline-grid;
    place-items: center;
    border-radius: 999px;
    background: rgba(255, 255, 255, 0.06);
    font-size: calc(10.5 * var(--u));
    font-variant-numeric: tabular-nums;
    color: var(--muted);
    transition: color var(--tabs-dur) var(--tabs-ease), background-color var(--tabs-dur) var(--tabs-ease);
  }
  .t-tab[aria-selected="true"] .count {
    background: var(--accent-soft);
    color: var(--accent);
  }
  .seg :global(.t-tabs-pill) {
    box-shadow:
      var(--hi),
      0 0 0 calc(1 * var(--u)) var(--line-strong),
      0 0 calc(14 * var(--u)) calc(-6 * var(--u)) rgba(var(--accent-rgb), 0.45);
  }
</style>
