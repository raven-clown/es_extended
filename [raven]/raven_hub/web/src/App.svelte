<script>
  import { tick as paint } from "svelte";
  import Board from "./components/Board.svelte";
  import Rail from "./components/Rail.svelte";
  import { load, look, mock, setParts, turn, ui } from "./lib/ui.svelte.js";
  import { fetchNui, inGame, onNuiMessage } from "./lib/nui.js";

  let session = $state(0);
  let frame = $state();
  let closeTimer = 0;

  async function open(msg) {
    clearTimeout(closeTimer);
    load(msg);
    session += 1;
    ui.closing = false;
    ui.shown = true;
    await paint();
    void frame?.offsetWidth;
    ui.visible = true;
  }

  function close(told = true) {
    if (!ui.shown || ui.closing) return;
    if (told) fetchNui("close");
    clearTimeout(closeTimer);
    ui.closing = true;
    ui.visible = false;
    closeTimer = setTimeout(() => {
      ui.closing = false;
      ui.shown = false;
    }, 150);
  }

  $effect(() => {
    if (!ui.visible) return;
    const clock = setInterval(() => (ui.now = performance.now()), 1000);
    const ask = setInterval(look, ui.every * 1000);
    return () => {
      clearInterval(clock);
      clearInterval(ask);
    };
  });

  // A page can be gone after a script stopped or the job changed
  function parts(raw) {
    setParts(raw);
    const at = ui.at;
    ui.at = "";
    turn("home");
    turn(at);
  }

  function receive(msg) {
    if (msg.action === "open") open(msg);
    else if (msg.action === "close") close(false);
    else if (msg.action === "parts") parts(msg.parts);
    else if (msg.action === "turn") turn(msg.at);
    else if (msg.action === "face") ui.face = String(msg.url ?? "");
  }

  $effect(() => onNuiMessage(receive));

  // The key that opened it closes it again, except while somebody writes
  function onkey(e) {
    const same = /^[a-z0-9]$/i.test(ui.key) && (e.code === `Key${ui.key.toUpperCase()}` || e.code === `Digit${ui.key}`) && !/^(TEXTAREA|INPUT)$/.test(e.target?.tagName ?? "");
    if (e.key !== "Escape" && (!same || e.repeat || e.ctrlKey || e.altKey)) return;
    e.preventDefault();
    close();
  }

  if (import.meta.env.DEV && !inGame) {
    import("./lib/mock.js").then(({ start }) => start(receive, mock, new URLSearchParams(location.search)));
  }
</script>

<svelte:window onkeydown={onkey} />

{#if ui.shown}
  {#key session}
    <div class="stage t-scrim" data-side={ui.side} class:is-open={ui.visible} class:is-closing={ui.closing}>
      <svg class="paint" aria-hidden="true">
        <linearGradient id="thing-body" x2="0.35" y2="1">
          <stop offset="0" stop-color="#dfe8f7" stop-opacity="0.5" />
          <stop offset="0.45" stop-color="#8b98b3" stop-opacity="0.34" />
          <stop offset="1" stop-color="#2a3246" stop-opacity="0.72" />
        </linearGradient>
      </svg>
      <div class="t-modal hub" class:is-open={ui.visible} class:is-closing={ui.closing} bind:this={frame}>
        <Rail />
        <Board {close} />
      </div>
      {#if ui.side === "center"}<i class="r-shards"></i>{/if}
    </div>
  {/key}
{/if}
