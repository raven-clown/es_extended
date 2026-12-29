<script>
  import Icon from "./Icon.svelte";
  import { fill } from "../lib/format.js";
  import { call, ui } from "../lib/ui.svelte.js";

  // Somebody sends an outfit. The keys work without the mouse, with a panel open the buttons do
  let { offer, words } = $props();
</script>

<div class="offer" class:on={offer.on} data-panel={ui.visible ? ui.side : ""}>
  <span class="r-disc" style="--size:46"><Icon name="hanger" size={24} /></span>
  <div class="text">
    <span class="cut">{fill(words.offer, offer.name)}</span>
    <b class="cut">{offer.outfit}</b>
  </div>
  <button type="button" class="act go" onclick={() => call("answer", { yes: true })}><kbd>{offer.yes}</kbd>{words.take}</button>
  <button type="button" class="act" onclick={() => call("answer", { yes: false })}><kbd>{offer.no}</kbd>{words.turn_down}</button>
  <u><i style="animation-duration:{offer.seconds}s"></i></u>
</div>

<style>
  .offer {
    position: fixed;
    z-index: 5;
    top: calc(56 * var(--u));
    left: calc(50vw - 270 * var(--u));
    display: grid;
    grid-template-columns: auto minmax(0, 1fr) auto auto;
    align-items: center;
    gap: calc(10 * var(--u));
    width: calc(540 * var(--u));
    padding: calc(14 * var(--u)) calc(14 * var(--u)) calc(24 * var(--u));
    border-radius: calc(20 * var(--u));
    background: radial-gradient(calc(300 * var(--u)) calc(150 * var(--u)) at 6% 0, var(--wash), transparent 72%), rgba(8, 11, 18, 0.72);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--edge), 0 0 0 calc(3 * var(--u)) var(--frame-ring);
    overflow: hidden;
    opacity: 0;
    transform: translate(var(--free, 0px), calc(-12 * var(--u)));
    transition:
      opacity var(--dur-fast) var(--ease),
      transform var(--dur) var(--ease);
  }
  .offer[data-panel="right"] {
    --free: calc(-370 * var(--u));
  }
  .offer[data-panel="left"] {
    --free: calc(370 * var(--u));
  }
  .on {
    opacity: 1;
    transform: translate(var(--free, 0px), 0);
  }
  .text {
    display: grid;
    min-width: 0;
    margin-right: calc(8 * var(--u));
  }
  .text span {
    font-size: calc(14 * var(--u));
    color: var(--text-2);
  }
  .text b {
    font-size: calc(16.5 * var(--u));
    font-weight: 600;
  }
  .act {
    height: calc(42 * var(--u));
    padding: 0 calc(14 * var(--u)) 0 calc(8 * var(--u));
  }
  kbd {
    display: grid;
    place-items: center;
    min-width: calc(26 * var(--u));
    height: calc(26 * var(--u));
    padding: 0 calc(6 * var(--u));
    border-radius: calc(7 * var(--u));
    background: rgba(255, 255, 255, 0.12);
    font-family: var(--font-head);
    font-size: calc(14 * var(--u));
    font-weight: 700;
  }
  .go kbd {
    background: rgba(var(--accent-rgb), 0.3);
  }
  u {
    position: absolute;
    left: calc(16 * var(--u));
    right: calc(16 * var(--u));
    bottom: calc(9 * var(--u));
    height: calc(6 * var(--u));
    border-radius: 999px;
    background: rgba(255, 255, 255, 0.14);
    overflow: hidden;
  }
  i {
    display: block;
    height: 100%;
    border-radius: inherit;
    background: var(--accent);
    animation: run linear forwards;
  }
  @keyframes run {
    to {
      transform: translateX(-100%);
    }
  }
</style>
