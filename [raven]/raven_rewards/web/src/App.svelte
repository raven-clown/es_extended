<script>
  import { tick as paint } from "svelte";
  import Board from "./components/Board.svelte";
  import { ask, load, mock, setPage, tick, ui } from "./lib/ui.svelte.js";
  import { fetchNui, inGame, onNuiMessage } from "./lib/nui.js";

  let session = $state(0);
  let frame = $state();
  let closeTimer = 0;
  let asking = false;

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

  function close(tell = true) {
    if (!ui.shown || ui.closing) return;
    if (tell) fetchNui("close");
    clearTimeout(closeTimer);
    ui.closing = true;
    ui.visible = false;
    closeTimer = setTimeout(() => {
      ui.closing = false;
      ui.shown = false;
    }, 150);
  }

  async function look() {
    if (asking || ui.asked) return;
    asking = true;
    await ask("look");
    asking = false;
  }

  // The page counts on by itself. It only asks again when a new day begins, and once a minute when standing still can stop the time
  $effect(() => {
    if (!ui.visible) return;
    let steps = 0;
    const id = setInterval(() => {
      tick();
      steps += 1;
      if ((ui.time.left <= 0 && steps % 3 === 0) || (ui.has.idle && steps % 60 === 0)) look();
    }, 1000);
    return () => clearInterval(id);
  });

  function receive(msg) {
    if (msg.action === "open") open(msg);
    else if (msg.action === "close") close(false);
    else if (!ui.shown) return;
    else if (msg.action === "page") setPage(msg.page);
    else if (msg.action === "face") ui.face = String(msg.url ?? "");
  }

  $effect(() => onNuiMessage(receive));

  function onkey(e) {
    if (e.key !== "Escape") return;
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
      <div class="t-modal" class:is-open={ui.visible} class:is-closing={ui.closing} bind:this={frame}>
        <Board {close} />
      </div>
      {#if ui.side === "center"}<i class="r-shards"></i>{/if}
    </div>
  {/key}
{/if}
