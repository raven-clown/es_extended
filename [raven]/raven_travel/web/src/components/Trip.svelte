<script>
  import { dissolve } from "../lib/motion.js";

  let { trip } = $props();

  const began = performance.now();
  let now = $state(began);
  const left = $derived(Math.max(0, Math.ceil(trip.seconds - (now - began) / 1000)));

  $effect(() => {
    const id = setInterval(() => (now = performance.now()), 200);
    return () => clearInterval(id);
  });
</script>

<aside in:dissolve={{ duration: 250 }} out:dissolve={{ duration: 150 }}>
  <span class="clock">
    <svg viewBox="0 0 48 48" aria-hidden="true">
      <circle cx="24" cy="24" r="21" />
      <circle class="run" cx="24" cy="24" r="21" pathLength="100" style="animation-duration:{trip.seconds}s" />
    </svg>
    <b>{left}</b>
  </span>
  <span class="words">
    <small>{trip.locale.leaving}</small>
    <strong class="cut">{trip.label}</strong>
  </span>
  {#if trip.key}<span class="stop"><kbd>{trip.key}</kbd>{trip.locale.stop}</span>{/if}
</aside>

<style>
  aside {
    position: fixed;
    bottom: 15vh;
    left: 50%;
    display: flex;
    align-items: center;
    gap: calc(14 * var(--u));
    max-width: calc(560 * var(--u));
    padding: calc(7 * var(--u)) calc(16 * var(--u)) calc(7 * var(--u)) calc(7 * var(--u));
    border-radius: 999px;
    background: rgba(10, 12, 18, 0.66);
    box-shadow:
      inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.12),
      0 0 0 calc(3 * var(--u)) rgba(150, 170, 200, 0.1);
    transform: translateX(-50%);
  }
  .clock {
    position: relative;
    display: grid;
    flex: none;
    place-items: center;
    width: calc(50 * var(--u));
    height: calc(50 * var(--u));
  }
  svg {
    position: absolute;
    inset: 0;
    transform: rotate(-90deg);
  }
  circle {
    fill: none;
    stroke: rgba(255, 255, 255, 0.12);
    stroke-width: 4;
  }
  .run {
    stroke: var(--accent);
    stroke-linecap: round;
    stroke-dasharray: 100;
    animation: run linear both;
  }
  @keyframes run {
    to {
      stroke-dashoffset: 100;
    }
  }
  b {
    font-family: var(--font-head);
    font-size: calc(20 * var(--u));
    font-weight: 600;
    line-height: 1;
  }
  .words {
    display: grid;
    min-width: 0;
  }
  small {
    font-size: calc(12.5 * var(--u));
    line-height: 1.4;
    color: var(--text-2);
  }
  strong {
    font-family: var(--font-head);
    font-size: calc(17 * var(--u));
    font-weight: 600;
    line-height: 1.35;
  }
  .stop {
    display: flex;
    flex: none;
    align-items: center;
    gap: calc(8 * var(--u));
    margin-left: calc(10 * var(--u));
    font-size: calc(13 * var(--u));
    color: var(--text-2);
  }
  kbd {
    min-width: calc(26 * var(--u));
    padding: 0 calc(8 * var(--u));
    border-radius: 999px;
    background: rgba(255, 255, 255, 0.13);
    font-family: var(--font-head);
    font-weight: 600;
    line-height: calc(26 * var(--u));
    text-align: center;
    color: var(--text);
  }
</style>
