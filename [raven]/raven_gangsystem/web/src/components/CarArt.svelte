<script module>
  // Which address had the picture, so one that was seen once is there at once
  const found = new Map();
</script>

<script>
  import { app } from "../lib/store.svelte.js";
  import { ART, drawingOf } from "../lib/art.js";
  import { carPictures } from "../lib/logic.js";

  // The picture of a vehicle. Its drawing while there is none
  let { car } = $props();

  const pictures = $derived(carPictures(app.config, car));
  const key = $derived(pictures.join());
  let missing = $state(0);
  let shown = $state(false);

  $effect.pre(() => {
    missing = found.get(key) || 0;
    shown = found.has(key) && missing < pictures.length;
  });

  function there() {
    shown = true;
    found.set(key, missing);
  }

  function next() {
    shown = false;
    missing++;
    if (missing >= pictures.length) found.set(key, missing);
  }
</script>

<span class="car-art">
  <svg viewBox="0 0 160 80" class:gone={shown} aria-hidden="true">
    {#each ART[drawingOf(car)] as part, i (i)}
      {#if part[0] === "w"}
        <circle class="w" cx={part[1]} cy={part[2]} r={part[3]} />
        <circle class="h" cx={part[1]} cy={part[2]} r={Math.max(1.6, part[3] * 0.32)} />
      {:else}
        <path class={part[0]} d={part[1]} />
      {/if}
    {/each}
  </svg>
  {#if pictures[missing]}
    {#key pictures[missing]}
      <img src={pictures[missing]} alt="" class:shown onload={there} onerror={next} />
    {/key}
  {/if}
</span>

<style>
  .car-art {
    position: relative;
    display: block;
    height: 100%;
  }

  svg,
  img {
    position: absolute;
    inset: 0;
    width: 100%;
    height: 100%;
    object-fit: contain;
    transition: opacity var(--fast) var(--ease);
  }

  img:not(.shown),
  .gone {
    opacity: 0;
  }

  .b {
    fill: rgba(255, 255, 255, 0.1);
    stroke: rgba(255, 255, 255, 0.5);
    stroke-width: 2;
    stroke-linejoin: round;
  }

  .g {
    fill: rgba(var(--tone), 0.7);
  }

  .l {
    fill: none;
    stroke: rgba(255, 255, 255, 0.5);
    stroke-width: 2;
    stroke-linecap: round;
    stroke-linejoin: round;
  }

  .d {
    fill: rgba(6, 8, 16, 0.7);
    stroke: rgba(255, 255, 255, 0.3);
    stroke-width: 1.5;
    stroke-linejoin: round;
  }

  .a {
    fill: rgb(var(--tone));
  }

  .w {
    fill: #0b0e16;
    stroke: rgba(255, 255, 255, 0.55);
    stroke-width: 2;
  }

  .h {
    fill: rgba(255, 255, 255, 0.5);
  }
</style>
