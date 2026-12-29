<script>
  import { tick as paint } from "svelte";
  import Offer from "./components/Offer.svelte";
  import Panel from "./components/Panel.svelte";
  import View from "./components/View.svelte";
  import { call, load, mock, setCloset, setLock, setLocks, setMarks, setMoney, setSkin, setUndo, ui } from "./lib/ui.svelte.js";
  import { fetchNui, inGame, onNuiMessage } from "./lib/nui.js";
  import { turning } from "./lib/turn.js";

  let session = $state(0);
  let side = $state();
  let panel = $state();
  let hint = $state(true);
  let offer = $state(null);
  let words = $state({});
  let closeTimer = 0;
  let offerTimer = 0;
  let touched = 0;

  async function open(msg) {
    clearTimeout(closeTimer);
    load(msg);
    session += 1;
    hint = true;
    ui.closing = false;
    ui.shown = true;
    touched = performance.now();
    await paint();
    void side?.offsetWidth;
    ui.visible = true;
    frame();
  }

  // The character stands in the middle of what the panel leaves free
  function frame() {
    if (ui.visible && side) call("frame", { share: Math.min(0.8, side.offsetWidth / Math.max(1, window.innerWidth)) });
  }

  function close(tell = true, idle = false) {
    if (!ui.shown || ui.closing || (tell && ui.mode === "creation")) return;
    if (tell) fetchNui("close", { idle });
    clearTimeout(closeTimer);
    ui.closing = true;
    ui.visible = false;
    closeTimer = setTimeout(() => {
      ui.closing = false;
      ui.shown = false;
    }, 150);
  }

  async function ask(msg) {
    clearTimeout(offerTimer);
    if (!msg.offer) {
      if (offer) offer = { ...offer, on: false };
      offerTimer = setTimeout(() => (offer = null), 250);
      return;
    }
    words = msg.locale ?? {};
    offer = { ...msg.offer, on: false, at: performance.now() };
    await paint();
    void document.body.offsetWidth;
    requestAnimationFrame(() => offer && (offer = { ...offer, on: true }));
  }

  $effect(() => {
    const seconds = Number(ui.idle);
    if (!ui.visible || !inGame || !(seconds > 0)) return;
    const id = setInterval(() => {
      if (!ui.busy && performance.now() - touched > seconds * 1000) close(true, true);
    }, 1000);
    return () => clearInterval(id);
  });

  const TAKES = { money: setMoney, skin: setSkin, closet: setCloset, locks: setLocks, lock: setLock, marks: setMarks, undo: setUndo };

  function receive(msg) {
    if (msg.action === "open") open(msg);
    else if (msg.action === "close") close(false);
    else if (msg.action === "offer") ask(msg);
    else if (ui.shown) TAKES[msg.action]?.(msg);
  }

  $effect(() => onNuiMessage(receive));

  const touch = () => (touched = performance.now());

  function onkey(e) {
    if (!ui.visible) return;
    if (e.key === "Escape") {
      e.preventDefault();
      if (!panel?.back()) close();
    } else if (e.key === "ArrowLeft" || e.key === "ArrowRight") {
      e.preventDefault();
      panel?.step(e.key === "ArrowLeft" ? -1 : 1);
    }
  }

  if (import.meta.env.DEV && !inGame) {
    import("./lib/mock.js").then(({ start }) => start(receive, mock, new URLSearchParams(location.search)));
  }
</script>

<svelte:window onkeydown={onkey} onkeydowncapture={touch} onpointermove={touch} onpointerdown={touch} onwheel={touch} onresize={frame} />

{#if ui.shown}
  {#key session}
    <div class="stage" class:open={ui.visible}>
      <div class="free" role="presentation" use:turning={{ turn: ui.view.turn, zoom: ui.view.zoom, used: () => (hint = false) }}></div>
      <div class="side" data-side={ui.side} bind:this={side}>
        <View />
        <Panel {close} bind:this={panel} />
      </div>
      {#if ui.view.turn && ui.view.zoom}<p class="hint" class:on={hint} data-side={ui.side}><span>{ui.locale.view?.turn}</span></p>{/if}
    </div>
  {/key}
{/if}
{#if offer}{#key offer.at}<Offer {offer} {words} />{/key}{/if}

<style>
  .free {
    position: absolute;
    inset: 0;
    cursor: grab;
    touch-action: none;
  }
  .free:global([data-held="true"]) {
    cursor: grabbing;
  }
  .side {
    position: absolute;
    top: 0;
    bottom: 0;
    display: flex;
    gap: calc(12 * var(--u));
    padding: var(--away);
    opacity: 0;
    transition:
      opacity var(--dur-fast) var(--ease),
      transform var(--dur-fast) var(--ease);
    pointer-events: none;
  }
  .side > :global(*) {
    pointer-events: auto;
  }
  .side[data-side="right"] {
    right: 0;
    transform: translateX(calc(28 * var(--u)));
  }
  .side[data-side="left"] {
    left: 0;
    flex-direction: row-reverse;
    transform: translateX(calc(-28 * var(--u)));
  }
  .open .side {
    opacity: 1;
    transform: none;
    transition-duration: var(--dur);
  }
  .hint {
    position: absolute;
    bottom: calc(36 * var(--u));
    display: flex;
    justify-content: center;
    width: calc(100vw - 740 * var(--u));
    margin: 0;
    opacity: 0;
    pointer-events: none;
    transition: opacity var(--dur) var(--ease);
  }
  .hint[data-side="right"] {
    left: 0;
  }
  .hint[data-side="left"] {
    right: 0;
  }
  .open .hint.on {
    opacity: 1;
  }
  .hint span {
    padding: calc(8 * var(--u)) calc(16 * var(--u));
    border-radius: 999px;
    background: rgba(8, 11, 18, 0.72);
    font-size: calc(14 * var(--u));
    color: var(--text-2);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--edge);
  }
</style>
