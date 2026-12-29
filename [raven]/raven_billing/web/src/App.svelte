<script>
  import { tick as paint } from "svelte";
  import Admin from "./components/admin/Admin.svelte";
  import Bills from "./components/Bills.svelte";
  import Office from "./components/Office.svelte";
  import Pad from "./components/Pad.svelte";
  import Taken from "./components/Taken.svelte";
  import { load, mock, readOver, setBills, setCases, ui, words } from "./lib/ui.svelte.js";
  import { fetchNui, inGame, onNuiMessage } from "./lib/nui.js";
  import { addSlip } from "./lib/rules.js";

  let session = $state(0);
  let frame = $state();
  let screen = $state();
  let slip = $state(null);
  let closeTimer = 0;
  let touched = 0;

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
    if (!ui.visible) return;
    const seconds = Number(ui.idle);
    const id = setInterval(() => {
      ui.now = performance.now();
      if (seconds > 0 && inGame && !ui.busy && ui.now - touched > seconds * 1000) close(true, true);
    }, 1000);
    return () => clearInterval(id);
  });

  function receive(msg) {
    if (msg.action === "open") open(msg);
    else if (msg.action === "close") close(false);
    else if (msg.action === "bills") {
      const gone = ui.bills.some((bill) => !msg.bills?.some?.((other) => other.id === bill.id));
      setBills(msg);
      if (gone) readOver();
    } else if (msg.action === "disputes") setCases(msg);
    else if (msg.action === "people") ui.people = Array.isArray(msg.people) ? msg.people : [];
    else if (msg.action === "apart") ui.apart = msg.apart ?? {};
    else if (msg.action === "slip") {
      if (!ui.shown) words(msg);
      slip = { side: msg.look?.side, top: msg.look?.top, seconds: msg.look?.seconds, at: performance.now(), sums: addSlip(slip?.sums, msg.slip) };
    }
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
    <div class="stage t-scrim" data-side={ui.look.side} class:is-open={ui.visible} class:is-closing={ui.closing}>
      {#if ui.look.side !== "left" && ui.look.side !== "right"}<i class="r-shards"></i>{/if}
      <div class="t-modal" class:is-open={ui.visible} class:is-closing={ui.closing} bind:this={frame}>
        {#if ui.screen === "pad"}<Pad {close} bind:this={screen} />{:else if ui.screen === "office"}<Office {close} bind:this={screen} />{:else if ui.screen === "admin"}<Admin {close} bind:this={screen} />{:else}<Bills {close} bind:this={screen} />{/if}
      </div>
    </div>
  {/key}
{/if}
{#if slip}<Taken {slip} over={() => (slip = null)} />{/if}
