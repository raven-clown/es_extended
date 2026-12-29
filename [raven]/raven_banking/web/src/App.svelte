<script>
  import { tick as paint } from "svelte";
  import Admin from "./components/admin/Admin.svelte";
  import Atm from "./components/atm/Atm.svelte";
  import Branch from "./components/branch/Branch.svelte";
  import Sign from "./components/sign/Sign.svelte";
  import Slip from "./components/Slip.svelte";
  import { bank, load, mock, setAccounts } from "./lib/bank.svelte.js";
  import { fetchNui, inGame, onNuiMessage } from "./lib/nui.js";

  let session = $state(0);
  let frame = $state();
  let paper = $state();
  let closeTimer = 0;
  let touched = 0;

  async function open(msg) {
    clearTimeout(closeTimer);
    load(msg);
    session += 1;
    bank.closing = false;
    bank.shown = true;
    touched = performance.now();
    await paint();
    void frame?.offsetWidth;
    bank.visible = true;
  }

  function close(tell = true, idle = false) {
    if (!bank.shown || bank.closing) return;
    if (tell) fetchNui("close", { idle });
    clearTimeout(closeTimer);
    bank.closing = true;
    bank.visible = false;
    closeTimer = setTimeout(() => {
      bank.closing = false;
      bank.shown = false;
    }, 150);
  }

  $effect(() => {
    const seconds = Number(bank.idle);
    if (!bank.visible || !(seconds > 0) || !inGame) return;
    const id = setInterval(() => {
      if (!bank.busy && performance.now() - touched > seconds * 1000) close(true, true);
    }, 1000);
    return () => clearInterval(id);
  });

  function receive(msg) {
    if (msg.action === "open") open(msg);
    else if (msg.action === "close") close(false);
    else if (msg.action === "accounts") setAccounts(msg);
  }

  $effect(() => onNuiMessage(receive));

  const touch = () => (touched = performance.now());

  function onkey(e) {
    if (e.key === "Escape") {
      e.preventDefault();
      if (bank.slip && paper) paper.shut();
      else close();
    } else if (bank.screen === "slip" && (e.key === "ArrowLeft" || e.key === "ArrowRight")) paper?.turn(e.key === "ArrowLeft" ? -1 : 1);
  }

  if (import.meta.env.DEV && !inGame) {
    import("./lib/mock.js").then(({ mockAnswer, mockOpen }) => {
      const asked = new URLSearchParams(location.search);
      mock.answer = mockAnswer(receive, () => bank.rules);
      open(mockOpen(asked.get("screen") || "branch", Number(asked.get("many")) || 0, asked));
    });
  }
</script>

<svelte:window onkeydown={onkey} onkeydowncapture={touch} onpointermove={touch} onpointerdown={touch} onwheel={touch} />

{#if bank.shown}
  {#key session}
    <div class="stage t-scrim" class:is-open={bank.visible} class:is-closing={bank.closing}>
      {#if bank.screen !== "slip"}<i class="r-shards"></i>{/if}
      {#if bank.screen === "slip"}
        {#if bank.slips.length}<Slip bind:this={paper} slips={bank.slips} bare {close} />{/if}
      {:else}
        <div class="t-modal" class:is-open={bank.visible} class:is-closing={bank.closing} bind:this={frame} inert={!!bank.slip}>
          {#if bank.screen === "atm"}<Atm {close} />{:else if bank.screen === "sign"}<Sign {close} />{:else if bank.screen === "admin"}<Admin {close} />{:else}<Branch {close} />{/if}
        </div>
        {#if bank.slip}<Slip bind:this={paper} slips={[bank.slip]} close={() => (bank.slip = null)} />{/if}
      {/if}
    </div>
  {/key}
{/if}
