<script>
  import Thing from "./Thing.svelte";
  import { hms, played, reach, stateOf } from "../lib/rules.js";
  import { amountOf, say, t, ui } from "../lib/ui.svelte.js";

  let { over } = $props();

  const MOST = 6;
  let node = $state();
  let shown = $state(null);
  let place = $state({ x: 0, y: 0, up: true });

  // What is said stays while the slip fades out
  $effect.pre(() => {
    if (over) shown = over;
  });

  $effect(() => {
    if (!over || !node) return;
    const at = over.node.getBoundingClientRect();
    const w = node.offsetWidth;
    const h = node.offsetHeight;
    const up = at.top - h - 12 > 0;
    place = { x: Math.round(Math.min(innerWidth - w - 8, Math.max(8, at.left + at.width / 2 - w / 2))), y: Math.round(up ? at.top - h - 10 : at.bottom + 10), up };
  });

  const state = $derived(shown ? stateOf(shown.kind, shown.entry, shown.premium, ui.page, ui.time) : "open");

  function wordsOf({ kind, entry }) {
    if (state === "locked") return t("need_premium");
    if (state !== "open") return t(state);
    const [have, need] = reach(kind, entry, ui.page, ui.time);
    if (kind === "today") return ui.page.still ? say("so_far", hms(have), hms(need)) : say("left", hms(need - have));
    if (entry.hours) return say("so_far", played(have), say(entry.hours === 1 ? "cell_hour" : "cell_hours", entry.hours));
    return say("so_far", have, say(need === 1 ? "streak_day" : "streak_days", need));
  }
</script>

<!-- Outside the window, which is moved while it opens -->
<div class="tip" class:is-on={!!over} bind:this={node} style="left:{place.x}px;top:{place.y}px" role="tooltip">
  {#if shown}
    {#if shown.entry.label}<h3>{shown.entry.label}</h3>{/if}
    {#each shown.entry.things.slice(0, MOST) as thing, i (i)}
      <p><i><Thing {thing} /></i><b class="cut">{thing.label ?? thing.name}</b><span>{amountOf(thing)}</span></p>
    {/each}
    {#if shown.entry.things.length > MOST}<p class="more">+{shown.entry.things.length - MOST}</p>{/if}
    <small class={state}>{wordsOf(shown)}</small>
  {/if}
</div>

<style>
  .tip {
    position: fixed;
    z-index: 5;
    display: grid;
    gap: calc(5 * var(--u));
    min-width: calc(180 * var(--u));
    max-width: calc(300 * var(--u));
    padding: calc(11 * var(--u)) calc(14 * var(--u));
    border-radius: calc(14 * var(--u));
    background: linear-gradient(180deg, #1b2130, #0c0f18);
    box-shadow:
      inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.16),
      0 0 0 calc(3 * var(--u)) rgba(5, 7, 12, 0.6);
    font-size: calc(14 * var(--u));
    line-height: 1.4;
    opacity: 0;
    pointer-events: none;
    transition: opacity var(--dur-fast) var(--ease);
  }
  .is-on {
    opacity: 1;
  }
  h3,
  p {
    margin: 0;
  }
  h3 {
    font-family: var(--font-head);
    font-size: calc(15 * var(--u));
    font-weight: 600;
  }
  p {
    display: flex;
    align-items: center;
    gap: calc(9 * var(--u));
    min-width: 0;
  }
  p i {
    flex: none;
    width: calc(24 * var(--u));
    height: calc(24 * var(--u));
  }
  b {
    flex: 1;
    font-weight: 500;
    color: var(--text);
  }
  p span {
    flex: none;
    font-family: var(--font-head);
    font-weight: 600;
    color: var(--text);
  }
  .more {
    color: var(--muted);
  }
  small {
    font-size: calc(13 * var(--u));
    color: var(--text-2);
  }
  .ready {
    color: var(--lit);
  }
  .waits,
  .locked {
    color: var(--warn);
  }
</style>
