<script>
  import Icon from "./Icon.svelte";
  import { fadeBlur, reduced } from "../lib/motion.js";

  let { base = null, more = 0, due = false, run = null, outcome = null, children } = $props();

  const R = 46;
  const LENGTH = 2 * Math.PI * R;
  const OUTCOMES = { success: "check", guaranteed: "check", failed: "x", protected: "shield" };

  let bar = $state();

  const live = $derived(!!run?.started);
  const arc = (part) => `${(Math.min(100, Math.max(0, part)) / 100) * LENGTH} ${LENGTH}`;

  $effect(() => {
    if (!bar || !live) return;
    const { from, duration } = run;
    run.round;
    const passed = performance.now() - from;
    const at = Math.min(1, passed / Math.max(1, duration));
    const move = bar.animate([{ strokeDashoffset: LENGTH * (1 - at) }, { strokeDashoffset: 0 }], {
      duration: Math.max(0, duration - passed),
      easing: reduced() ? "steps(10)" : "linear",
      fill: "forwards",
    });
    return () => move.cancel();
  });
</script>

<div class="ring" class:live class:due data-outcome={outcome}>
  <svg viewBox="0 0 100 100" aria-hidden="true">
    <circle class="rail" cx="50" cy="50" r={R} />
    {#if base != null}
      <g class="odds">
        <circle class="more" cx="50" cy="50" r={R} stroke-dasharray={arc(base + more)} />
        <circle class="base" cx="50" cy="50" r={R} stroke-dasharray={arc(base)} />
      </g>
    {:else}
      <circle class="secret odds" cx="50" cy="50" r={R} />
    {/if}
    <circle class="time" cx="50" cy="50" r={R} stroke-dasharray={LENGTH} stroke-dashoffset={LENGTH} bind:this={bar} />
  </svg>
  <i class="r-floor"></i>
  <div class="art">{@render children()}</div>
  {#if outcome}
    <span class="stamp" transition:fadeBlur><Icon name={OUTCOMES[outcome] ?? "check"} size={17} /></span>
  {/if}
</div>

<style>
  .ring {
    --tone: var(--accent);
    position: relative;
    width: calc(132 * var(--u));
    height: calc(132 * var(--u));
    flex-shrink: 0;
    display: grid;
    place-items: center;
    border-radius: 50%;
    background: radial-gradient(circle at 50% 0, #1b202c, #05070c 75%);
    box-shadow:
      0 0 0 calc(4 * var(--u)) rgba(5, 7, 12, 0.8),
      0 0 0 calc(5 * var(--u)) rgba(150, 170, 200, 0.16),
      0 0 calc(34 * var(--u)) rgba(var(--accent-rgb), 0.2);
  }
  .ring[data-outcome="success"],
  .ring[data-outcome="guaranteed"],
  .due {
    --tone: var(--ok);
  }
  .ring[data-outcome="failed"] {
    --tone: var(--red);
  }
  .ring[data-outcome="protected"] {
    --tone: var(--warn);
  }
  svg {
    position: absolute;
    inset: 0;
    width: 100%;
    height: 100%;
    transform: rotate(-90deg);
  }
  circle {
    fill: none;
    stroke-width: 4;
    transition:
      stroke var(--dur) var(--ease),
      stroke-dasharray var(--dur) var(--ease);
  }
  .rail {
    stroke: rgba(255, 255, 255, 0.07);
  }
  .odds {
    transition: opacity var(--dur) var(--ease);
  }
  .live .odds {
    opacity: 0;
  }
  .base,
  .time {
    stroke: var(--tone);
  }
  .more {
    stroke: var(--ok);
  }
  .due .more,
  .ring[data-outcome] .more {
    stroke: var(--tone);
  }
  .secret {
    stroke: rgba(var(--accent-rgb), 0.5);
    stroke-dasharray: 3 5.03;
  }
  .time {
    opacity: 0;
    transition: opacity var(--dur) var(--ease);
  }
  .live .time {
    opacity: 1;
  }
  .r-floor {
    top: 72%;
    width: 52%;
    height: 9%;
  }
  .art {
    position: relative;
    width: 58%;
    height: 58%;
  }
  .stamp {
    position: absolute;
    right: calc(4 * var(--u));
    bottom: calc(4 * var(--u));
    width: calc(32 * var(--u));
    height: calc(32 * var(--u));
    display: grid;
    place-items: center;
    border-radius: 50%;
    background: var(--tone);
    box-shadow: 0 0 0 calc(4 * var(--u)) var(--surface-1);
    color: #ffffff;
  }
  @media (prefers-reduced-motion: reduce) {
    circle,
    .odds,
    .time {
      transition: none;
    }
  }
</style>
