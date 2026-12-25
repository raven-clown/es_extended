<script>
  import { dissolve } from "../lib/motion.js";

  // at is the place of the medic, 0 to 1, null without one
  let { at = null } = $props();

  const BEAT = "h40l9 -13l9 13h12l7 11l11 -74l12 106l9 -43h15l12 -16l14 16";
  const trace = `M0 74${BEAT.repeat(16)}`;
  let last = $state(1);
  $effect(() => {
    if (at !== null) last = at;
  });
</script>

<div class="line">
  <div class="own">
    <svg class="trace" viewBox="0 0 2400 130" fill="none">
      <path d={trace} stroke="rgb(var(--accent-rgb))" stroke-width="4" stroke-linejoin="round" />
    </svg>
  </div>
  <div class="way"></div>
  <span class="head"><i></i></span>
  {#if at !== null}
    <div class="lane" style:--at={last} in:dissolve={{ duration: 250 }} out:dissolve={{ duration: 180 }}>
      <div class="come"><span class="tail"></span><span class="medic"></span></div>
    </div>
  {/if}
</div>

<style>
  .line {
    --start: 41.6vw;
    --mid: calc(74 * var(--u));
    position: absolute;
    left: 0;
    right: 0;
    bottom: calc(194 * var(--u));
    height: calc(130 * var(--u));
  }

  .own {
    position: absolute;
    inset: 0 auto 0 0;
    width: var(--start);
    overflow: hidden;
    -webkit-mask-image: linear-gradient(90deg, transparent, #000 85%);
    mask-image: linear-gradient(90deg, transparent, #000 85%);
  }

  .trace {
    position: absolute;
    top: 0;
    left: calc(var(--start) - 2250 * var(--u));
    width: calc(2400 * var(--u));
    height: calc(130 * var(--u));
    animation: run 1.9s linear infinite;
  }

  @keyframes run {
    to {
      transform: translateX(calc(-150 * var(--u)));
    }
  }

  .head {
    position: absolute;
    left: var(--start);
    top: var(--mid);
    animation: beat 1.9s linear infinite;
  }

  .head::before,
  .head i {
    content: "";
    position: absolute;
    border-radius: 50%;
  }

  .head::before {
    inset: calc(-18 * var(--u));
    background: rgba(var(--accent-rgb), 0.3);
  }

  .head i {
    inset: calc(-8 * var(--u));
    background: #fff;
  }

  /* The same corners as the line, so the dot stays on it */
  @keyframes beat {
    0%, 26.67% { transform: translateY(0); }
    32.67% { transform: translateY(calc(-13 * var(--u))); }
    38.67%, 46.67% { transform: translateY(0); }
    51.33% { transform: translateY(calc(11 * var(--u))); }
    58.67% { transform: translateY(calc(-63 * var(--u))); }
    66.67% { transform: translateY(calc(43 * var(--u))); }
    72.67%, 82.67% { transform: translateY(0); }
    90.67% { transform: translateY(calc(-16 * var(--u))); }
    100% { transform: translateY(0); }
  }

  .way {
    position: absolute;
    left: calc(var(--start) + 24 * var(--u));
    right: 0;
    top: calc(var(--mid) - 1.5 * var(--u));
    height: calc(3 * var(--u));
    background: repeating-linear-gradient(90deg, rgba(255, 255, 255, 0.28) 0 calc(3 * var(--u)), transparent calc(3 * var(--u)) calc(16 * var(--u)));
  }

  .lane {
    position: absolute;
    left: calc(var(--start) + 62 * var(--u));
    right: calc(var(--edge) + 34 * var(--u));
    top: var(--mid);
    height: 0;
  }

  .come {
    position: absolute;
    left: 0;
    width: 100%;
    transform: translateX(calc(var(--at) * 100%));
    transition: transform 900ms var(--ease);
  }

  .tail {
    position: absolute;
    left: 0;
    width: 100vw;
    top: calc(-3.5 * var(--u));
    height: calc(7 * var(--u));
    background: linear-gradient(#1f8659, #1f8659) center / 100% calc(3 * var(--u)) no-repeat, #04070c;
  }

  .medic {
    position: absolute;
    left: 0;
    top: 0;
  }

  .medic::before {
    content: "";
    position: absolute;
    inset: calc(-34 * var(--u));
    border-radius: 50%;
    background: radial-gradient(closest-side, var(--ok) 0 61%, #0f3a2a 63% 98%, transparent 100%);
  }

  .medic::after {
    content: "";
    position: absolute;
    inset: calc(-9 * var(--u));
    background: linear-gradient(#06281a, #06281a) center / 100% calc(5 * var(--u)) no-repeat, linear-gradient(#06281a, #06281a) center / calc(5 * var(--u)) 100% no-repeat;
  }

  @media (prefers-reduced-motion: reduce) {
    .head {
      transform: none;
    }
  }
</style>
