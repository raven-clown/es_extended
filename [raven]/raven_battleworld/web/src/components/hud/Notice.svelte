<script>
  import Arm from "../Arm.svelte";
  import { app, here, time } from "../../lib/store.svelte.js";
  import { PHASE, left } from "../../lib/match.js";
  import { dissolve, rise } from "../../lib/motion.js";
  import { clock, fill } from "../../lib/text.js";

  // The lines low in the middle: how long a break lasts with the keys for it, a pause, and why the hand is empty
  let { match, L } = $props();

  const keys = $derived(app.config.keys);
  const seconds = $derived(Math.ceil(left(match, time.now)));
  const back = $derived(here.prompts.find((prompt) => prompt.what === "base"));
  const breaks = $derived([PHASE.base, PHASE.field, PHASE.final].includes(match.phase));
  const kind = $derived(match.paused ? "paused" : here.hand && !breaks ? "hand" : breaks ? "break" : "");
  const own = $derived(match.ready ? (match.side === 2 ? match.ready.slice(2) : match.ready.slice(0, 2)) : null);
  const both = $derived(match.ready ? [match.ready[0] + match.ready[2], match.ready[1] + match.ready[3]] : null);
  const title = $derived(match.phase === PHASE.base ? L.base_title : match.phase === PHASE.field ? L.field_title : L.final_title);
  const hand = $derived(here.hand);
</script>

{#if kind === "paused"}
  <div class="notice" in:rise={{ far: 8 }} out:dissolve={{ duration: 120 }}>
    <b>{match.resumes > 0 ? L.starts_soon : L.paused}</b>
    <strong>{match.resumes > 0 ? Math.max(1, Math.ceil((match.resumes - time.now) / 1000)) : " "}</strong>
  </div>
{:else if kind === "hand"}
  {#key hand.key}
    <div class="notice hand" in:rise={{ far: 8 }} out:dissolve={{ duration: 120 }}>
      <span class="round"><Arm code={hand.code} width={44} height={32} /></span>
      <div><b>{hand.reason === 2 ? fill(L.hand_banned, hand.label) : fill(L.hand_most, hand.label, hand.limit)}</b><small>{L.hand_hint}</small></div>
    </div>
  {/key}
{:else if kind === "break"}
  <div class="notice" in:rise={{ far: 8 }} out:dissolve={{ duration: 120 }}>
    <b>{title} {clock(seconds)}</b>
    <small>{match.phase === PHASE.field ? L.field_hint : " "}</small>
    <div class="keys">
      {#if back}<span out:dissolve={{ duration: 120 }}><kbd>{back.label}</kbd>{L.to_base}</span>{/if}
      {#if keys.ready}<span><kbd>{keys.ready}</kbd>{L.ready}{#if both && own}<i>{fill(L.ready_count, both[0], both[1])}</i>{/if}</span>{/if}
    </div>
  </div>
{/if}

<style>
  .notice {
    position: absolute;
    left: 0;
    right: 0;
    bottom: calc(128 * 1vh / 10.8);
    display: grid;
    justify-items: center;
    text-align: center;
    text-shadow: 0 1px 6px rgba(0, 0, 0, 0.9);
  }
  b {
    font: 600 calc(24 * var(--u)) / 1.4 var(--font-head);
  }
  strong {
    height: calc(64 * var(--u));
    font: 600 calc(56 * var(--u)) / 1.15 var(--font-head);
    white-space: pre;
  }
  small {
    font: 400 calc(16 * var(--u)) / 1.5 var(--font-body);
    color: #dfe3ea;
    white-space: pre;
  }
  .keys {
    display: flex;
    gap: calc(34 * var(--u));
    min-height: calc(28 * var(--u));
    margin-top: calc(16 * var(--u));
    font: 600 calc(16 * var(--u)) / 1.5 var(--font-head);
  }
  .keys span {
    display: flex;
    align-items: center;
    gap: calc(10 * var(--u));
  }
  .keys i {
    font: 400 calc(15 * var(--u)) / 1.5 var(--font-body);
    color: #dfe3ea;
  }
  kbd {
    height: calc(28 * var(--u));
    min-width: calc(28 * var(--u));
    text-shadow: none;
  }
  .hand {
    display: flex;
    justify-content: center;
    align-items: center;
    gap: calc(16 * var(--u));
    text-align: left;
  }
  .hand b {
    display: block;
    font-size: calc(20 * var(--u));
  }
  .hand small {
    color: #e4e8ef;
  }
  .round {
    display: grid;
    place-items: center;
    width: calc(62 * var(--u));
    height: calc(62 * var(--u));
    border-radius: 50%;
    background: rgba(13, 16, 24, 0.92);
    box-shadow: inset 0 0 0 calc(3 * var(--u)) #f5b545;
  }
</style>
