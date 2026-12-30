<script>
  import { tick as paint } from "svelte";
  import Board from "./components/Board.svelte";
  import Trip from "./components/Trip.svelte";
  import { load, look, mock, setLook, setStates, states, ui } from "./lib/ui.svelte.js";
  import { left } from "./lib/rules.js";
  import { fetchNui, inGame, onNuiMessage } from "./lib/nui.js";

  let session = $state(0);
  let frame = $state();
  let trip = $state(null);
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

  // The seconds on the cards count here. When one of them is over the server is asked once whether it is open now
  $effect(() => {
    if (!ui.visible) return;
    const id = setInterval(() => {
      const before = ui.now;
      const now = performance.now();
      const rows = [...states.values()].filter((row) => row.seconds > 0);
      if (!rows.length) return;
      ui.now = now;
      if (rows.some((row) => left(row, ui.since, before) > 0 && left(row, ui.since, now) <= 0)) look();
    }, 1000);
    return () => clearInterval(id);
  });

  function receive(msg) {
    if (msg.action === "open") open(msg);
    else if (msg.action === "close") close(false);
    else if (msg.action === "states") setStates(msg.states);
    else if (msg.action === "trip") {
      setLook(msg.look);
      trip = { id: (trip?.id ?? 0) + 1, locale: msg.locale ?? {}, label: String(msg.label ?? ""), seconds: Number(msg.seconds) || 0, key: msg.key ?? "" };
    } else if (msg.action === "trip_over") trip = null;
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
      <div class="t-modal" class:is-open={ui.visible} class:is-closing={ui.closing} bind:this={frame}>
        <Board {close} />
      </div>
      {#if ui.side === "center"}<i class="r-shards"></i>{/if}
    </div>
  {/key}
{/if}

{#if trip}
  {#key trip.id}<Trip {trip} />{/key}
{/if}
