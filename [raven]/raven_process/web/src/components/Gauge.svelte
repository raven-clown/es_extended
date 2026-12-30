<script>
  import { onDestroy } from "svelte";

  // The ring goes from one part to the other in ms. A new beat starts it again
  let { r = 50, from = 0, to = 0, ms = 0, beat = 0, color = "#fff", children } = $props();

  const around = $derived(2 * Math.PI * (r - 11));
  let ring;
  let run;
  const still = () => matchMedia("(prefers-reduced-motion: reduce)").matches;

  $effect(() => {
    beat;
    const [a, b] = [from, to].map((part) => around * (1 - Math.min(1, Math.max(0, part))));
    run?.cancel();
    ring.style.strokeDashoffset = still() ? a : b;
    if (ms > 0 && a !== b && !still()) run = ring.animate([{ strokeDashoffset: a }, { strokeDashoffset: b }], { duration: ms, easing: "linear" });
  });
  onDestroy(() => run?.cancel());
</script>

<div class="gauge" style="--r:{r}">
  <div class="face"></div>
  <svg viewBox="0 0 {2 * r} {2 * r}">
    <circle cx={r} cy={r} r={r - 11} stroke="rgba(3,5,9,.75)" />
    <circle class="ring" class:none={to <= 0} bind:this={ring} cx={r} cy={r} r={r - 11} stroke={color} stroke-dasharray={around} transform="rotate(-90 {r} {r})" />
  </svg>
  <div class="in">{@render children?.()}</div>
</div>

<style>
  .gauge {
    position: relative;
    flex: none;
    width: calc(2 * var(--r) * var(--k));
    height: calc(2 * var(--r) * var(--k));
    border-radius: 50%;
    background: rgba(5, 6, 9, 0.9);
    box-shadow:
      0 0 0 1px rgba(255, 255, 255, 0.07),
      0 calc(10 * var(--k)) calc(24 * var(--k)) rgba(0, 0, 0, 0.45);
  }
  .face {
    position: absolute;
    inset: calc(5 * var(--k));
    border-radius: 50%;
    background: linear-gradient(118deg, rgba(255, 255, 255, 0.075), rgba(255, 255, 255, 0.02) 40%, transparent 40.4%), linear-gradient(180deg, #1c2028, #0c0e13 70%);
    box-shadow:
      inset 0 0 0 1px rgba(255, 255, 255, 0.09),
      inset 0 1px 0 rgba(255, 255, 255, 0.16);
  }
  svg {
    position: absolute;
    inset: 0;
    width: 100%;
    height: 100%;
    fill: none;
    stroke-width: 5.5;
    stroke-linecap: round;
  }
  .ring {
    transition: stroke var(--in) var(--ease), opacity var(--in) var(--ease);
  }
  .none {
    opacity: 0;
  }
  .in {
    position: absolute;
    inset: 0;
    display: grid;
    place-content: center;
    justify-items: center;
  }
</style>
