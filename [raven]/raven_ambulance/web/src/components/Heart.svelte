<script>
  import { onMount } from "svelte";
  import { dissolve, reduced } from "../lib/motion.js";

  // at is the place of the medic, 0 to 1, null without one. still stops the beat while nobody can see it
  let { at = null, still = false } = $props();

  const PERIOD = 92;
  const BEATS = 7;
  const MS = 836;
  const MIDDLE = 32;
  const hump = (x, place, width, height) => -height * Math.exp(-(((x - place) / width) ** 2));
  const beat = (x) => {
    const t = ((x % PERIOD) + PERIOD) % PERIOD;
    return hump(t, 22, 3.4, 3.2) + hump(t, 33.5, 1.3, -4.5) + hump(t, 38, 2, 25) + hump(t, 42.8, 1.9, -13) + hump(t, 60, 5.4, 5.6);
  };
  const trace = Array.from({ length: PERIOD * BEATS + 1 }, (_, x) => `${x ? "L" : "M"}${x} ${(MIDDLE + beat(x)).toFixed(1)}`).join("");

  let lines = [];
  let dot;
  let running = [];
  let last = $state(1);
  $effect(() => {
    if (at !== null) last = at;
  });

  onMount(() => {
    if (reduced()) return undefined;
    const run = { duration: MS, iterations: Infinity };
    running = lines.map((line) => line.animate([{ transform: "translateX(0)" }, { transform: `translateX(calc(${-PERIOD} * var(--u)))` }], run));
    // The same curve as the line, so the dot stays on it
    running.push(dot.animate(Array.from({ length: PERIOD + 1 }, (_, x) => ({ transform: `translateY(calc(${beat(x).toFixed(2)} * var(--u)))` })), run));
    return () => running.forEach((animation) => animation.cancel());
  });

  // All of them start at the same moment, or the dot leaves the line
  $effect(() => {
    if (still) running.forEach((animation) => animation.pause());
    else {
      const start = document.timeline.currentTime - (running[0]?.currentTime ?? 0);
      for (const animation of running) animation.startTime = start;
    }
  });
</script>

{#snippet line(i, stroke)}
  <svg viewBox="0 0 {PERIOD * BEATS} 64" fill="none" bind:this={lines[i]} {stroke} stroke-linejoin="round">
    <path d={trace} stroke-width="7" opacity="0.18" />
    <path d={trace} stroke-width="2.2" />
  </svg>
{/snippet}

<div class="pulse" class:near={at !== null}>
  <div class="fade">
    <div class="own">
      {@render line(0, "rgb(var(--accent-rgb))")}
      <div class="bright">{@render line(1, "#d6f3ff")}</div>
    </div>
  </div>
  <div class="head"><i bind:this={dot}></i></div>
  {#if at !== null}
    <div class="lane" style:--at={last} in:dissolve={{ duration: 250, delay: 250 }} out:dissolve={{ duration: 150 }}>
      <div class="clip">
        <span class="way"></span>
        <span class="behind"></span>
      </div>
      <span class="medic"><i></i></span>
    </div>
  {/if}
</div>

<style>
  .pulse {
    --end: 100%;
    position: relative;
    height: calc(64 * var(--u));
  }

  .fade,
  .head {
    position: absolute;
    inset: 0 calc(10 * var(--u)) 0 0;
  }

  .fade {
    overflow: hidden;
    -webkit-mask-image: linear-gradient(90deg, transparent, #000 26%);
    mask-image: linear-gradient(90deg, transparent, #000 26%);
  }

  .own {
    position: absolute;
    inset: 0;
    overflow: hidden;
  }

  .own,
  .head {
    transition: transform 900ms var(--ease);
  }

  .near .own,
  .near .head {
    transform: translateX(-54%);
  }

  .bright {
    position: absolute;
    inset: 0;
    -webkit-mask-image: linear-gradient(90deg, transparent 55%, #000);
    mask-image: linear-gradient(90deg, transparent 55%, #000);
  }

  svg {
    position: absolute;
    top: 0;
    right: calc(-92 * var(--u));
    width: calc(644 * var(--u));
    height: calc(64 * var(--u));
  }

  .head i {
    position: absolute;
    right: calc(-3 * var(--u));
    top: calc(29 * var(--u));
    width: calc(6 * var(--u));
    height: calc(6 * var(--u));
    border-radius: 50%;
    background: #fff;
    box-shadow: 0 0 0 calc(4 * var(--u)) rgba(var(--accent-rgb), 0.3);
  }

  .lane {
    position: absolute;
    left: calc(46% + 8 * var(--u));
    right: 0;
    top: calc(31 * var(--u));
    height: calc(2 * var(--u));
  }

  .clip {
    position: absolute;
    inset: 0;
    overflow: hidden;
  }

  .way,
  .behind {
    position: absolute;
    inset: 0;
    transition: transform 900ms var(--ease);
  }

  .way {
    background: repeating-linear-gradient(270deg, transparent 0 calc(7 * var(--u)), rgba(255, 255, 255, 0.3) calc(7 * var(--u)) calc(9 * var(--u)));
    transform: translateX(calc(var(--at) * 100% - 100% - 13 * var(--u)));
  }

  .behind {
    background: rgba(var(--ok-rgb), 0.5);
    transform: translateX(calc(var(--at) * 100% + 13 * var(--u)));
  }

  .medic {
    position: absolute;
    left: calc(14 * var(--u));
    right: calc(14 * var(--u));
    top: 50%;
    transform: translateX(calc(var(--at) * 100%));
    transition: transform 900ms var(--ease);
  }

  .medic i {
    position: absolute;
    left: calc(-11 * var(--u));
    top: calc(-11 * var(--u));
    width: calc(22 * var(--u));
    height: calc(22 * var(--u));
    border-radius: 50%;
    background: linear-gradient(#06281a, #06281a) center / calc(10 * var(--u)) calc(2.6 * var(--u)) no-repeat, linear-gradient(#06281a, #06281a) center / calc(2.6 * var(--u)) calc(10 * var(--u)) no-repeat, var(--ok);
  }
</style>
