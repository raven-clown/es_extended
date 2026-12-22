<script>
  import { ui } from "../lib/state.svelte.js";
  import { keyOf, imageOf, showsCount, formatShort } from "../lib/items.js";
  import { glyphOf } from "../lib/icons.js";
  import { tooltip } from "../lib/tip.svelte.js";
  import { ready, over, accepts } from "../lib/drag.js";
  import Icon from "./Icon.svelte";
  import Picture from "./Picture.svelte";
  import SubtleNumber from "./SubtleNumber.svelte";

  let { fake = false, onpick, onswitch } = $props();

  const counts = $derived.by(() => {
    const map = new Map();
    for (const it of ui.items) map.set(keyOf(it), it.count);
    return map;
  });

  const plates = $derived(ui.keys ? new Set(ui.keys.list.map((k) => k.plate)) : null);
  const size = $derived(Math.max(0, Math.min(7, ui.config.slots || 0)));
  const rows = $derived([1, 2].map((r) => Array.from({ length: size }, (_, i) => ui.shortcuts[r - 1]?.[i] || null)));
  const slotReady = $derived(!fake && ready("slot"));
  const refused = $derived(!fake && ui.drag?.phase === "drag" && ui.drag.from === "primary" && !accepts(ui.drag, "slot"));

  function has(item) {
    if (item.type === "key") return !plates || plates.has(item.name);
    return (counts.get(keyOf(item)) || 0) > 0;
  }

  function grab(e, item, row, slot) {
    if (fake || !item) return;
    onpick(e, { item, from: "slot", row, slot });
  }
</script>

<aside class="hotbar" class:fake class:shown={!fake || ui.flash} style="--slots:{size}">
  {#if !fake}
    <div class="head">
      <div class="switch">
        <button type="button" class="arrow" onclick={onswitch} aria-label="Previous row"><Icon name="chev-up" size={13} /></button>
        <span class="row-num"><SubtleNumber value={ui.row} format={(n) => String(n)} /></span>
        <button type="button" class="arrow" onclick={onswitch} aria-label="Next row"><Icon name="chev-down" size={13} /></button>
      </div>
    </div>
  {/if}
  <div class="rows t-page-slide" class:refused={refused} data-page={ui.row}>
    {#each rows as list, r}
      <div class="t-page page" data-page-id={r + 1}>
        {#each list as item, i}
          {@const count = item ? counts.get(keyOf(item)) || 0 : 0}
          {@const live = item ? has(item) : false}
          {@const dragging = !!ui.drag && ui.drag.from === "slot" && ui.drag.row === r + 1 && ui.drag.slot === i + 1}
          <div
            class="slot"
            class:filled={!!item}
            class:empty={!item}
            class:off={item && !live}
            class:ready={slotReady}
            class:over={!fake && over(`slot:${r + 1}:${i + 1}`)}
            class:dragging
            data-drop={fake ? undefined : "slot"}
            data-row={r + 1}
            data-slot={i + 1}
            use:tooltip={{ title: !fake && item ? item.label || item.name : "" }}
            role="button"
            tabindex="-1"
            onpointerdown={(e) => grab(e, item, r + 1, i + 1)}
          >
            <span class="num">{i + 1}</span>
            {#if item}
              {#if item.type === "key"}
                <div class="keyart"><Icon name="key" /></div>
                <span class="plate">{item.name}</span>
              {:else}
                {#if showsCount(ui.config, { ...item, count })}
                  <span class="count"><SubtleNumber value={count} format={(n) => formatShort(item, n)} /></span>
                {/if}
                <div class="art"><Picture src={imageOf(ui.config, ui.images, item)} label={item.label || item.name} glyph={glyphOf(item)} /></div>
              {/if}
            {/if}
          </div>
        {/each}
      </div>
    {/each}
  </div>
</aside>

<style>
  .hotbar {
    --gap: calc(8 * var(--u));
    --slot: calc((var(--grid-rows) * var(--tile) + (var(--grid-rows) - var(--slots)) * var(--gap)) / var(--slots));
    flex-shrink: 0;
    display: flex;
    flex-direction: column;
    gap: calc(10 * var(--u));
    padding: calc(10 * var(--u)) calc(10 * var(--u)) calc(14 * var(--u));
    border-radius: calc(12 * var(--u));
    background: var(--glass-panel);
    box-shadow: var(--hi), 0 0 0 calc(1 * var(--u)) var(--line);
  }
  .rows {
    width: var(--slot);
    height: calc(var(--slots) * var(--slot) + (var(--slots) - 1) * var(--gap));
    transition:
      opacity var(--dur) var(--ease),
      filter var(--dur) var(--ease);
  }
  .rows.refused {
    opacity: 0.35;
    filter: grayscale(1);
  }
  .page {
    display: flex;
    flex-direction: column;
    gap: var(--gap);
  }
  .fake {
    --slot: calc(66 * var(--u));
    position: fixed;
    left: 50%;
    bottom: calc(36 * var(--u));
    z-index: 1;
    flex-direction: row;
    transform: translateX(-50%);
    background: var(--frame);
    box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.08), 0 0 0 calc(1 * var(--u)) var(--frame-ring), var(--shadow-panel);
    opacity: 0;
    pointer-events: none;
    transition: opacity var(--duration-quick) var(--ease);
  }
  .fake.shown {
    opacity: 1;
    transition-duration: var(--duration-fast);
  }
  .fake .rows {
    width: calc(var(--slots) * var(--slot) + (var(--slots) - 1) * var(--gap));
    height: var(--slot);
  }
  .fake .page {
    flex-direction: row;
  }
  .slot {
    position: relative;
    width: var(--slot);
    height: var(--slot);
    flex-shrink: 0;
    display: flex;
    flex-direction: column;
    align-items: center;
    padding: calc(4 * var(--u));
    border-radius: calc(10 * var(--u));
    background: var(--glass-card);
    box-shadow: var(--hi), 0 0 0 calc(1 * var(--u)) var(--line);
    transition:
      box-shadow var(--dur-fast) var(--ease),
      background-color var(--dur-fast) var(--ease),
      opacity var(--dur-fast) var(--ease);
  }
  .slot.filled {
    cursor: grab;
  }
  .slot.empty {
    background: transparent;
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--line);
  }
  .slot.filled:hover {
    box-shadow: var(--hi), 0 0 0 calc(1 * var(--u)) var(--line-strong), 0 calc(10 * var(--u)) calc(20 * var(--u)) calc(-12 * var(--u)) rgba(0, 0, 0, 0.7);
  }
  .slot.ready {
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(var(--accent-rgb), 0.22);
  }
  .slot.filled.ready {
    box-shadow: var(--hi), 0 0 0 calc(1 * var(--u)) rgba(var(--accent-rgb), 0.22);
  }
  .slot.over,
  .slot.filled.over {
    background: rgba(var(--accent-rgb), 0.1);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--accent-line), 0 0 0 calc(1 * var(--u)) var(--accent-line);
  }
  .slot.dragging {
    opacity: 0.32;
  }
  .slot.off .art {
    filter: grayscale(1);
    opacity: 0.45;
  }
  .num {
    position: absolute;
    top: calc(4 * var(--u));
    left: calc(6 * var(--u));
    z-index: 1;
    font-family: var(--font-head);
    font-size: calc(9.5 * var(--u));
    font-weight: 600;
    color: var(--faint);
    text-shadow: 0 calc(1 * var(--u)) calc(3 * var(--u)) rgba(0, 0, 0, 0.9);
  }
  .count {
    position: absolute;
    top: calc(4 * var(--u));
    right: calc(5 * var(--u));
    z-index: 1;
    font-family: var(--font-head);
    font-size: calc(9.5 * var(--u));
    font-weight: 600;
    font-variant-numeric: tabular-nums;
    color: var(--text-2);
    text-shadow: 0 calc(1 * var(--u)) calc(3 * var(--u)) rgba(0, 0, 0, 0.9);
  }
  .art {
    width: 100%;
    height: calc(100% - 4 * var(--u));
    margin-top: calc(4 * var(--u));
    pointer-events: none;
  }
  .keyart {
    width: 36%;
    height: 36%;
    margin-top: calc(11 * var(--u));
    display: flex;
    align-items: center;
    justify-content: center;
    color: var(--accent);
    font-size: calc(26 * var(--u));
  }
  .keyart :global(.icon) {
    width: 100%;
    height: 100%;
  }
  .plate {
    max-width: 100%;
    margin-top: auto;
    font-size: calc(8.5 * var(--u));
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
    padding: 0 calc(4 * var(--u));
    border-radius: calc(4 * var(--u));
    background: #e9ecf2;
    color: #11141c;
    font-family: var(--font-head);
    font-weight: 700;
    letter-spacing: 0.05em;
  }
  .head {
    height: calc(40 * var(--u));
    display: flex;
    align-items: center;
  }
  .switch {
    width: 100%;
    display: flex;
    align-items: center;
    justify-content: space-between;
    height: calc(28 * var(--u));
    padding: 0 calc(2 * var(--u));
    border-radius: 999px;
    background: var(--surface-2);
    box-shadow: var(--hi), 0 0 0 calc(1 * var(--u)) var(--line);
  }
  .arrow {
    width: calc(22 * var(--u));
    height: calc(24 * var(--u));
    display: flex;
    align-items: center;
    justify-content: center;
    border: 0;
    border-radius: 999px;
    background: transparent;
    color: var(--muted);
    cursor: pointer;
    transition:
      color var(--dur-fast) var(--ease),
      background-color var(--dur-fast) var(--ease);
  }
  .arrow:hover {
    color: var(--text);
    background: var(--surface-3);
  }
  .row-num {
    font-family: var(--font-head);
    font-size: calc(13 * var(--u));
    font-weight: 600;
    color: var(--text);
  }
  @media (prefers-reduced-motion: reduce) {
    .fake {
      transition: none;
    }
  }
</style>
