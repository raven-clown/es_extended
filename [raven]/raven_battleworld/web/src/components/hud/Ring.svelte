<script>
  import { app, time } from "../../lib/store.svelte.js";
  import { dissolve } from "../../lib/motion.js";
  import { fill } from "../../lib/text.js";

  let { ring, person, L } = $props();

  const ROUND = 2 * Math.PI * 56;
  const rest = $derived(Math.max(0, (ring.till - time.now) / 1000));
  const hurts = $derived(rest <= 0);
  const wait = $derived(ring.till - ring.from);
  const began = $derived(ring.from - performance.now());
</script>

<div class="edge" class:hurts style="--part:{ring.wait > 0 ? 1 - rest / ring.wait : 1}" transition:dissolve={{ duration: 200 }}></div>
<div class="ring" transition:dissolve={{ duration: 200 }}>
  <svg viewBox="-80 -80 160 160" aria-hidden="true">
    <circle class="ground" r="56" />
    <circle class="ground red" class:hurts r="56" />
    <circle r="56" fill="none" stroke="rgba(255,255,255,.13)" stroke-width="7" />
    <circle class="run clock" r="56" fill="none" stroke="#ff5d5d" stroke-width="7" stroke-linecap="round" stroke-dasharray={ROUND} transform="rotate(-90)" style="--round:{ROUND};animation-duration:{wait}ms;animation-delay:{began}ms" />
    {#if ring.far !== null}<g class="arrow" style="transform:rotate({ring.turn}deg)"><path d="M-11-65 0-79 11-65 0-69z" /></g>{/if}
    <text y="15" text-anchor="middle" font-size="42">{hurts ? Math.max(0, person?.health ?? 0) : rest.toFixed(1)}</text>
  </svg>
  <b>{hurts ? L.ring_hurts : L.ring_title}</b>
  <span>{ring.far === null ? " " : fill(L.ring_metres, ring.far)}</span>
</div>

<style>
  .edge {
    position: absolute;
    inset: 0;
    background: radial-gradient(ellipse 74% 76% at 50% 50%, transparent 56%, rgba(140, 18, 28, 0.26) 86%, rgba(190, 24, 36, 0.55));
  }
  .edge {
    --shown: calc(0.35 + 0.5 * var(--part));
    opacity: var(--shown);
  }
  .edge.hurts {
    opacity: 1;
  }
  .ring {
    --u: calc(1vh / 10.8 * var(--ui-scale) * 0.86);
    position: absolute;
    left: 0;
    right: 0;
    top: calc(764 * 1vh / 10.8);
    display: grid;
    justify-items: center;
    font: 600 calc(24 * var(--u)) / 1.4 var(--font-head);
    text-shadow: 0 1px 4px rgba(0, 0, 0, 0.9);
  }
  svg {
    width: calc(160 * var(--u));
    height: calc(160 * var(--u));
    overflow: visible;
    filter: drop-shadow(0 calc(6 * var(--u)) calc(14 * var(--u)) rgba(0, 0, 0, 0.5));
  }
  .ground {
    fill: rgba(13, 16, 24, 0.9);
  }
  .red {
    fill: rgba(58, 12, 18, 0.92);
    opacity: 0;
    transition: opacity 250ms var(--ease);
  }
  .red.hurts {
    opacity: 1;
  }
  .run {
    animation: out linear both;
  }
  @keyframes out {
    to {
      stroke-dashoffset: var(--round);
    }
  }
  .arrow {
    fill: #fff;
    transition: transform 140ms linear;
  }
  text {
    fill: #fff;
    font-family: var(--font-head);
    font-weight: 600;
    text-shadow: none;
  }
  span {
    font: 400 calc(19 * var(--u)) / 1.4 var(--font-body);
    color: #dfe3ea;
    white-space: pre;
  }
</style>
