<script>
  import Facts from "./Facts.svelte";
  import SubtleNumber from "./SubtleNumber.svelte";
  import { clock, num } from "../lib/format.js";
  import { lives, ring } from "../lib/view.js";
  import { dissolve } from "../lib/motion.js";

  let { view, gone, config, team } = $props();

  const R = 27;
  const ROUND = 2 * Math.PI * R;
  const L = $derived(config.locale);
  const now = $derived(ring(view, gone));
  const short = $derived(now.kind === "until_back" && now.seconds < 60);
  const size = $derived(short ? "" : now.seconds >= 3600 ? "tiny" : "small");
</script>

<div class="row">
  <div class="ring">
    <svg viewBox="0 0 60 60" fill="none" stroke-width="4">
      <circle cx="30" cy="30" r={R} stroke="rgba(255,255,255,.12)" />
      <circle class="arc" cx="30" cy="30" r={R} stroke="rgb(var(--accent-rgb))" stroke-linecap="round" stroke-dasharray={ROUND}
        stroke-dashoffset={ROUND * (1 - (now.kind === "ready" ? 1 : now.part))} opacity={now.part > 0 || now.kind === "ready" ? 1 : 0} transform="rotate(-90 30 30)" />
    </svg>
    {#key now.kind + size}
      <span class="in {size}" in:dissolve={{ delay: 100 }} out:dissolve={{ duration: 120 }}>
        {#if now.kind === "ready"}
          <svg class="tick" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M5 12.5l4.6 4.6L19 7.5" /></svg>
        {:else}
          <SubtleNumber value={now.seconds} format={short ? num : clock} even />
        {/if}
      </span>
    {/key}
  </div>
  <div class="grow">
    <span class="name">{view.mode.label}</span>
    <small>{lives(view.mode, L) ?? L[now.kind]}</small>
  </div>
  <Facts {L} mode={view.mode} {gone} {team} />
</div>

<style>
  .row {
    gap: calc(16 * var(--u));
  }

  .ring {
    position: relative;
    flex: none;
    display: grid;
    place-items: center;
    width: calc(60 * var(--u));
    height: calc(60 * var(--u));
  }

  .ring > svg {
    position: absolute;
    inset: 0;
    width: 100%;
    height: 100%;
  }

  .arc {
    transition: stroke-dashoffset 1s linear, opacity var(--dur) var(--ease);
  }

  .in {
    grid-area: 1 / 1;
    display: grid;
    place-items: center;
    font: 600 calc(26 * var(--u)) / 1 var(--font-head);
  }

  .in.small {
    font-size: calc(15 * var(--u));
  }

  .in.tiny {
    font-size: calc(11.5 * var(--u));
  }

  .tick {
    width: calc(30 * var(--u));
    height: calc(30 * var(--u));
    color: var(--accent);
  }
</style>
