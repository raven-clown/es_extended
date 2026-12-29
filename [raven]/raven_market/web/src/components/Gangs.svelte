<script>
  import Badge from "./Badge.svelte";
  import { gangNow, send, t, ui } from "../lib/ui.svelte.js";

  let { size = 48, line = "" } = $props();

  const gang = $derived(gangNow());
  const others = $derived(ui.gangs.filter((other) => other.id !== gang.id));

  // The server answers with the page of the other gang
  const change = (id) => send("gang", { id });
</script>

<div class="who">
  <Badge {gang} {size} />
  <div class="names">
    <h2 class="cut">{gang.name ?? ""}</h2>
    {#if line}<p class="cut">{line}</p>{/if}
  </div>
  {#each others as other (other.id)}
    <button type="button" class="r-pill" title={other.name} aria-label="{t('switch_gang')} {other.name}" onclick={() => change(other.id)}><Badge gang={other} size={size * 0.62} /></button>
  {/each}
</div>

<style>
  .who {
    display: flex;
    align-items: center;
    gap: calc(14 * var(--u));
    min-width: 0;
  }
  .who > :global(:first-child) {
    filter: drop-shadow(0 calc(3 * var(--u)) calc(9 * var(--u)) rgba(0, 0, 0, 0.6));
  }
  .names {
    min-width: 0;
    margin-right: calc(4 * var(--u));
  }
  h2,
  p {
    margin: 0;
  }
  h2 {
    font-family: var(--font-head);
    font-size: calc(20 * var(--u));
    font-weight: 600;
    line-height: 1.4;
    color: var(--text);
    text-shadow: 0 0 calc(12 * var(--u)) rgba(255, 255, 255, 0.3);
  }
  p {
    font-size: calc(14 * var(--u));
    line-height: 1.45;
    color: var(--text-2);
  }
  button {
    flex-shrink: 0;
    height: auto;
    padding: calc(7 * var(--u));
  }
</style>
