<script module>
  // Which address had the picture, so one that was seen once is there at once
  const found = new Map();
</script>

<script>
  import { ART, drawingOf } from "../lib/art.js";
  import { drawnAs, toneAs } from "../lib/drawings.js";
  import UsesBar from "./UsesBar.svelte";
  import { held } from "../lib/pieces.svelte.js";
  import { picturesOf } from "../lib/ui.svelte.js";
  import { pieceOf } from "../lib/uses.js";

  let { thing } = $props();

  const car = $derived(thing.kind === "vehicle");
  const piece = $derived(thing.kind === "item" ? pieceOf(held.pieces, thing.name) : null);
  const parts = $derived(car ? ART[drawingOf(thing)] : drawnAs(thing));
  const pictures = $derived(picturesOf(thing));
  const key = $derived(pictures.join());
  let at = $state(0);
  let shown = $state(false);

  $effect.pre(() => {
    at = found.get(key) ?? 0;
    shown = found.has(key) && at < pictures.length;
  });

  function there() {
    shown = true;
    found.set(key, at);
  }

  function next() {
    shown = false;
    at += 1;
    if (at >= pictures.length) found.set(key, at);
  }
</script>

<span class="thing" style="--own:{toneAs(thing)}">
  <svg viewBox={car ? "0 0 160 80" : "0 0 100 100"} class:gone={shown} aria-hidden="true">
    {#each parts as part, i (i)}
      {#if part[0] === "w"}
        <circle class="w" cx={part[1]} cy={part[2]} r={part[3]} />
        <circle class="h" cx={part[1]} cy={part[2]} r={Math.max(1.6, part[3] * 0.32)} />
      {:else}
        <path class={part[0]} d={part[1]} />
      {/if}
    {/each}
  </svg>
  {#if pictures[at]}
    {#key pictures[at]}
      <img src={pictures[at]} alt="" decoding="async" class:shown onload={there} onerror={next} />
    {/key}
  {/if}
  {#if piece}<UsesBar {piece} over />{/if}
</span>

<style>
  .thing {
    position: relative;
    display: block;
    width: 100%;
    height: 100%;
  }
  svg,
  img {
    position: absolute;
    inset: 0;
    width: 100%;
    height: 100%;
    object-fit: contain;
    transition: opacity var(--dur-fast) var(--ease);
  }
  img:not(.shown),
  .gone {
    opacity: 0;
  }
  .b {
    fill: var(--art-fill);
    stroke: var(--art-line);
    stroke-width: var(--art-width, 2);
    stroke-linejoin: round;
  }
  .g {
    fill: var(--art-tone, rgba(var(--own), 0.7));
  }
  .l {
    fill: none;
    stroke: var(--art-line);
    stroke-width: var(--art-width, 2);
    stroke-linecap: round;
    stroke-linejoin: round;
  }
  .d {
    fill: var(--art-dark);
    stroke: var(--art-line);
    stroke-width: 1.5;
    stroke-linejoin: round;
  }
  .a {
    fill: var(--art-tone, rgba(var(--own), 0.7));
  }
  .w {
    fill: #0b0e16;
    stroke: var(--art-line);
    stroke-width: var(--art-width, 2);
  }
  .h {
    fill: rgba(255, 255, 255, 0.55);
  }
</style>
