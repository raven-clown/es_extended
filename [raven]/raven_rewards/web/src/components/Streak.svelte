<script>
  import Icon from "./Icon.svelte";
  import SubtleNumber from "./SubtleNumber.svelte";
  import Thing from "./Thing.svelte";
  import { along, stateOf } from "../lib/rules.js";
  import { amountOf, isAsked, say, t, take, ui } from "../lib/ui.svelte.js";

  let { hover, leave } = $props();

  const steps = $derived(ui.rewards.steps);
  const far = $derived(along(steps, ui.page.streak - ui.page.base));
  const label = (entry) => say(ui.page.base + entry.slot === 1 ? "streak_day" : "streak_days", ui.page.base + entry.slot);
</script>

<footer>
  <i class="r-disc" class:off={!ui.page.streak} style="--size:40"><Icon name="flame" size={21} /></i>
  <div class="count">
    <span class="cut">{t("streak")}</span>
    <strong><SubtleNumber value={ui.page.streak} format={(n) => say(n === 1 ? "streak_day" : "streak_days", n)} /></strong>
  </div>
  <div class="track" style="--many:{steps.length}">
    <div class="bar"><i style="transform:translateX({(far - 1) * 100}%)"></i></div>
    {#each steps as entry, i (entry.slot)}
      {@const state = stateOf("streak", entry, false, ui.page, ui.time)}
      <button
        type="button"
        class={state}
        class:asked={isAsked("streak", entry, false)}
        style="left:{((i + 1) / steps.length) * 100}%"
        aria-disabled={state !== "ready"}
        aria-label={label(entry)}
        onclick={() => state === "ready" && take("streak", entry)}
        onpointerenter={(e) => hover(e.currentTarget, "streak", entry, false)}
        onpointerleave={leave}
        onfocus={(e) => hover(e.currentTarget, "streak", entry, false)}
        onblur={leave}
      >
        <i class="node">{#if state === "taken"}<Icon name="check" size={13} />{:else}<span><Thing thing={entry.image ? { ...entry.things[0], image: entry.image } : entry.things[0]} /></span>{/if}</i>
        <span class="words"><b>{label(entry)}</b><small class="cut">{amountOf(entry.things[0])}{entry.things.length > 1 ? ` +${entry.things.length - 1}` : ""}</small></span>
      </button>
    {/each}
  </div>
</footer>

<style>
  footer {
    display: flex;
    flex: none;
    align-items: center;
    gap: calc(16 * var(--u));
    height: calc(58 * var(--u));
    padding: 0 calc(84 * var(--u)) 0 calc(6 * var(--u));
  }
  .count {
    flex: none;
    width: calc(112 * var(--u));
    font-size: calc(12.5 * var(--u));
    line-height: 1.35;
    color: var(--text-2);
  }
  .count span {
    display: block;
  }
  strong {
    font-family: var(--font-head);
    font-size: calc(18 * var(--u));
    font-weight: 600;
    color: var(--text);
  }
  .track {
    position: relative;
    flex: 1;
    height: 100%;
  }
  .bar {
    position: absolute;
    top: calc(14 * var(--u));
    right: 0;
    left: 0;
    height: calc(6 * var(--u));
    overflow: hidden;
    border-radius: 999px;
    background: rgba(255, 255, 255, 0.1);
  }
  .bar i {
    display: block;
    width: 100%;
    height: 100%;
    border-radius: inherit;
    background: var(--accent);
    transition: transform var(--dur) var(--ease);
  }
  button {
    position: absolute;
    top: 0;
    display: grid;
    grid-template-columns: minmax(0, 1fr);
    justify-items: center;
    gap: calc(2 * var(--u));
    width: calc(100% / var(--many) - 8 * var(--u));
    max-width: calc(130 * var(--u));
    padding: 0;
    border: 0;
    background: none;
    color: var(--text-2);
    transform: translateX(-50%);
    cursor: default;
  }
  button:focus-visible {
    border-radius: calc(10 * var(--u));
  }
  .node {
    display: grid;
    place-items: center;
    width: calc(34 * var(--u));
    height: calc(34 * var(--u));
    border-radius: 50%;
    background: radial-gradient(circle at 50% 0, #262d3d, #0b0e16 75%);
    box-shadow:
      inset 0 0 0 calc(1.5 * var(--u)) rgba(255, 255, 255, 0.24),
      0 0 0 calc(3 * var(--u)) #0a0e17;
    transition: transform var(--dur-fast) var(--ease);
  }
  .node span {
    width: calc(21 * var(--u));
    height: calc(21 * var(--u));
  }
  .ready {
    color: #ffffff;
    cursor: pointer;
  }
  .taken .node {
    background: #0f5f8d;
    box-shadow:
      inset 0 0 0 calc(1.5 * var(--u)) var(--accent),
      0 0 0 calc(3 * var(--u)) #0a0e17;
    color: #ffffff;
  }
  .ready .node {
    background: radial-gradient(circle at 50% 12%, var(--accent), rgba(var(--accent-rgb), 0.34) 95%) var(--deep);
    box-shadow:
      inset 0 0 0 calc(1.5 * var(--u)) var(--lit),
      0 0 0 calc(3 * var(--u)) #0a0e17,
      0 0 calc(17 * var(--u)) calc(2 * var(--u)) rgba(var(--accent-rgb), 0.6);
  }
  .ready:hover .node {
    transform: translateY(calc(-2 * var(--u)));
  }
  .ready:active .node,
  .asked .node {
    transform: scale(0.94);
  }
  .words {
    display: flex;
    justify-content: center;
    gap: calc(7 * var(--u));
    max-width: 100%;
    font-family: var(--font-head);
    font-size: calc(12.5 * var(--u));
    line-height: calc(18 * var(--u));
    white-space: nowrap;
  }
  .words b {
    font-weight: 600;
  }
  .words small {
    font-size: inherit;
    color: var(--muted);
  }
</style>
