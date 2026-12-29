<script>
  import { ask, read } from "../lib/agency.svelte.js";
  import { fill } from "../lib/format.js";

  // sure = { kind = "kick" or "quit", row } or { kind = "pay", title, text, yes, done }, null closes it
  let { config, sure, onclose } = $props();

  const L = $derived(config.locale);
  // Keeps its words while it closes
  let shown = $state.raw(null);
  let phase = $state("");
  let reason = $state("");
  let busy = $state(false);
  let field = $state();
  let timer = 0;
  let frame = 0;

  $effect(() => {
    clearTimeout(timer);
    cancelAnimationFrame(frame);
    if (sure) {
      shown = sure;
      reason = "";
      busy = false;
      frame = requestAnimationFrame(() => {
        frame = requestAnimationFrame(() => {
          phase = "is-open";
          field?.focus({ preventScroll: true });
        });
      });
    } else {
      phase = phase ? "is-closing" : "";
      timer = setTimeout(() => {
        phase = "";
        shown = null;
      }, 150);
    }
    return () => {
      clearTimeout(timer);
      cancelAnimationFrame(frame);
    };
  });

  const kick = $derived(shown?.kind === "kick");
  const words = $derived.by(() => {
    if (shown?.kind === "pay") return shown;
    if (kick) return { title: fill(L.kick_title, { name: shown.row.name }), text: L.kick_text, yes: L.kick };
    return { title: fill(L.quit_title, { agency: read.board.setup?.label ?? "" }), text: L.quit_text, yes: L.quit };
  });
  const enough = $derived(!kick || [...reason.trim()].length >= config.least);

  async function go(e) {
    e.preventDefault();
    if (busy || !enough || !sure) return;
    busy = true;
    const about = sure;
    const done = await (kick ? ask("kick", { n: shown.row.n, reason: reason.trim() }) : ask(about.kind === "pay" ? "paynow" : "quit"));
    // It was closed meanwhile, and maybe opened again for somebody else
    if (sure !== about) return;
    busy = false;
    if (!done) return;
    onclose();
    about.done?.();
  }

  function key(e) {
    if (e.key !== "Escape" || !sure) return;
    e.stopImmediatePropagation();
    onclose();
  }

  $effect(() => {
    window.addEventListener("keydown", key, true);
    return () => window.removeEventListener("keydown", key, true);
  });
</script>

{#if shown}
  <div class="layer">
    <button type="button" class="scrim" class:on={phase === "is-open"} tabindex="-1" aria-label={L.back} onclick={onclose}></button>
    <form class="r-win r-cap t-modal {phase}" role="dialog" onsubmit={go}>
      <b>{words.title}</b>
      <p>{words.text}</p>
      {#if kick}<input class="field" type="text" maxlength={config.most} placeholder={L.reason} bind:value={reason} bind:this={field} />{/if}
      <div>
        <button type="button" class="act" onclick={onclose}><span>{L.back}</span></button>
        <button type="submit" class="act {shown.kind === 'pay' ? 'go' : 'bad'}" disabled={busy || !enough}><span>{words.yes}</span></button>
      </div>
    </form>
  </div>
{/if}

<style>
  .layer {
    position: absolute;
    z-index: 10;
    inset: 0;
    display: grid;
    place-items: center;
  }
  .scrim {
    position: absolute;
    inset: 0;
    border: 0;
    background: rgba(5, 7, 12, 0.6);
    opacity: 0;
    transition: opacity 150ms var(--ease);
  }
  .scrim.on {
    opacity: 1;
    transition-duration: 250ms;
  }
  .scrim:focus-visible {
    outline: none;
  }
  form {
    position: relative;
    width: calc(480 * var(--u));
    padding: calc(26 * var(--u)) calc(24 * var(--u)) calc(24 * var(--u));
    background-color: var(--surface-1);
  }
  b {
    display: block;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font: 600 calc(21 * var(--u)) / 1.5 var(--font-head);
    text-shadow: 0 0 calc(12 * var(--u)) rgba(255, 255, 255, 0.35);
  }
  p {
    margin: calc(4 * var(--u)) 0 calc(18 * var(--u));
    font-size: calc(16 * var(--u));
    line-height: 1.6;
    color: var(--text-2);
  }
  form div {
    display: flex;
    justify-content: flex-end;
    gap: calc(10 * var(--u));
    margin-top: calc(18 * var(--u));
  }
</style>
