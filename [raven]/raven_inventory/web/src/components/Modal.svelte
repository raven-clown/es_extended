<script>
  import { untrack } from "svelte";
  import { Presence } from "../lib/presence.svelte.js";

  let { open = false, onclose, width = 340, children } = $props();

  const p = new Presence("--modal-close-dur", 150);

  $effect(() => {
    const v = open;
    untrack(() => p.set(v));
  });
</script>

{#if p.mounted}
  <div class="dim t-scrim" class:is-open={p.open} class:is-closing={p.closing}></div>
  <div class="wrap" role="presentation" onpointerdown={(e) => e.target === e.currentTarget && onclose?.()}>
    <div class="dialog r-win r-cap t-modal" class:is-open={p.open} class:is-closing={p.closing} style="width:calc({width} * var(--u))" role="dialog">
      {@render children()}
    </div>
  </div>
{/if}

<style>
  .dim {
    position: fixed;
    inset: 0;
    z-index: 9400;
    background: rgba(5, 7, 12, 0.45);
  }
  .wrap {
    position: fixed;
    inset: 0;
    z-index: 9500;
    display: flex;
    align-items: center;
    justify-content: center;
  }
  .dialog {
    display: flex;
    flex-direction: column;
    gap: calc(14 * var(--u));
    padding: calc(20 * var(--u));
    color: var(--text);
    background: radial-gradient(calc(300 * var(--u)) calc(170 * var(--u)) at 6% 0, var(--wash), transparent 72%),
      linear-gradient(var(--frame), var(--frame)),
      #080b12;
  }
</style>
