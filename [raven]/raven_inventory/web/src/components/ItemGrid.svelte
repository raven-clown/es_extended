<script>
  import { keyOf } from "../lib/items.js";
  import { shuffle, tileIn, tileOut, fadeBlur, remember } from "../lib/motion.js";
  import { ready, over, accepts } from "../lib/drag.js";
  import { ui } from "../lib/state.svelte.js";
  import ItemCard from "./ItemCard.svelte";
  import Icon from "./Icon.svelte";

  let { list = [], from, zone = null, empty, hint = "", onpick, onmenu, oncancel, onquick, onmove } = $props();

  const isReady = $derived(!!zone && ready(zone));
  const isOver = $derived(!!zone && over(zone));
  const refused = $derived(!!zone && ui.secondary && ui.drag?.phase === "drag" && ui.drag.from !== from && ui.drag.from !== "slot" && !accepts(ui.drag, zone));

  let grid;
  $effect.pre(() => {
    list.length;
    for (const it of list) keyOf(it);
    remember(grid);
  });
</script>

<div class="scroll" class:ready={isReady} class:over={isOver} class:refused class:blank={!list.length} data-drop={zone || undefined}>
  <div class="grid" bind:this={grid}>
    {#each list as item (keyOf(item))}
      <div class="cell" animate:shuffle out:tileOut>
        <div class="enter" in:tileIn>
          <ItemCard {item} {from} {onpick} {onmenu} {oncancel} {onquick} {onmove} />
        </div>
      </div>
    {/each}
  </div>
  {#if !list.length}
    <div class="empty" class:zone={!!zone} transition:fadeBlur>
      <span class="ic"><Icon name={zone ? "tray" : "search"} size={22} /></span>
      <b>{empty}</b>
      {#if hint}<span>{hint}</span>{/if}
    </div>
  {/if}
</div>

<style>
  .scroll {
    --bleed: calc(6 * var(--u));
    position: relative;
    height: calc(100% + 2 * var(--bleed));
    margin: calc(var(--bleed) * -1);
    padding: var(--bleed);
    overflow-x: hidden;
    overflow-y: auto;
    border-radius: calc(10 * var(--u));
    transition:
      box-shadow var(--dur-fast) var(--ease),
      background-color var(--dur-fast) var(--ease),
      opacity var(--dur) var(--ease),
      filter var(--dur) var(--ease);
  }
  .scroll.refused {
    opacity: 0.4;
    filter: grayscale(1);
  }
  .scroll.ready {
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(var(--accent-rgb), 0.18);
  }
  .scroll.over {
    background: rgba(var(--accent-rgb), 0.05);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--accent-line);
  }
  .grid {
    position: relative;
    display: grid;
    grid-template-columns: repeat(var(--cols), var(--tile));
    grid-auto-rows: var(--tile);
    gap: var(--gap);
    align-content: start;
  }
  .cell,
  .enter {
    width: var(--tile);
    height: var(--tile);
  }
  .empty {
    position: absolute;
    inset: var(--bleed);
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    gap: calc(6 * var(--u));
    border-radius: calc(12 * var(--u));
    text-align: center;
    color: var(--muted);
    pointer-events: none;
  }
  .empty.zone {
    border: calc(1.5 * var(--u)) dashed rgba(255, 255, 255, 0.1);
    background: rgba(255, 255, 255, 0.012);
    transition:
      border-color var(--dur-fast) var(--ease),
      background-color var(--dur-fast) var(--ease),
      color var(--dur-fast) var(--ease);
  }
  .ready .empty.zone {
    border-color: rgba(var(--accent-rgb), 0.3);
  }
  .over .empty.zone {
    border-color: var(--accent);
    background: rgba(var(--accent-rgb), 0.06);
    color: var(--text-2);
  }
  .ready.blank,
  .over.blank {
    box-shadow: none;
    background: transparent;
  }
  .ic {
    width: calc(46 * var(--u));
    height: calc(46 * var(--u));
    display: flex;
    align-items: center;
    justify-content: center;
    margin-bottom: calc(4 * var(--u));
    border-radius: calc(12 * var(--u));
    background: var(--surface-2);
    box-shadow: var(--hi), 0 0 0 calc(1 * var(--u)) var(--line);
    color: var(--muted);
    transition: color var(--dur-fast) var(--ease);
  }
  .over .ic {
    color: var(--accent);
  }
  b {
    font-family: var(--font-head);
    font-size: calc(13 * var(--u));
    font-weight: 600;
    color: var(--text-2);
  }
  span {
    font-family: var(--font-body);
    font-size: calc(11 * var(--u));
    color: var(--muted);
  }
</style>
