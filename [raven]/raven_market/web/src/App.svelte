<script>
  import { tick as paint } from "svelte";
  import Petition from "./components/Petition.svelte";
  import Shop from "./components/Shop.svelte";
  import Showroom from "./components/Showroom.svelte";
  import Vouchers from "./components/Vouchers.svelte";
  import { load, mock, setBag, setGangs, setMoney, ui } from "./lib/ui.svelte.js";
  import { fetchNui, inGame, onNuiMessage } from "./lib/nui.js";

  const SCREENS = { shop: Shop, gangshop: Showroom, welfare: Petition, rewards: Vouchers };

  let session = $state(0);
  let frame = $state();
  let screen = $state();
  let closeTimer = 0;
  let touched = 0;

  const Screen = $derived(SCREENS[ui.screen] ?? Shop);

  async function open(msg) {
    clearTimeout(closeTimer);
    load(msg);
    session += 1;
    ui.closing = false;
    ui.shown = true;
    touched = performance.now();
    await paint();
    void frame?.offsetWidth;
    ui.visible = true;
  }

  function close(tell = true, idle = false) {
    if (!ui.shown || ui.closing) return;
    if (tell) fetchNui("close", { idle });
    clearTimeout(closeTimer);
    ui.closing = true;
    ui.visible = false;
    closeTimer = setTimeout(() => {
      ui.closing = false;
      ui.shown = false;
    }, 150);
  }

  $effect(() => {
    const seconds = Number(ui.idle);
    if (!ui.visible || !inGame || !(seconds > 0)) return;
    const id = setInterval(() => {
      if (!ui.busy && performance.now() - touched > seconds * 1000) close(true, true);
    }, 1000);
    return () => clearInterval(id);
  });

  function receive(msg) {
    if (msg.action === "open") open(msg);
    else if (msg.action === "close") close(false);
    else if (!ui.shown) return;
    else if (msg.action === "money") setMoney(msg);
    else if (msg.action === "bag") setBag(msg.bag);
    else if (msg.action === "gangs") setGangs(msg);
  }

  $effect(() => onNuiMessage(receive));

  const touch = () => (touched = performance.now());

  function onkey(e) {
    if (e.key !== "Escape") return;
    e.preventDefault();
    if (!screen?.back?.()) close();
  }

  if (import.meta.env.DEV && !inGame) {
    import("./lib/mock.js").then(({ start }) => start(receive, mock, new URLSearchParams(location.search)));
  }
</script>

<svelte:window onkeydown={onkey} onkeydowncapture={touch} onpointermove={touch} onpointerdown={touch} onwheel={touch} />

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
        <Screen {close} bind:this={screen} />
      </div>
      {#if ui.side === "center"}<i class="r-shards"></i>{/if}
    </div>
  {/key}
{/if}
