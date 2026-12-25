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
    <h1 class="cut">{gang.name ?? ""}</h1>
    <p class="cut">{line}</p>
  </div>
  {#each others as other (other.id)}
    <button type="button" title={other.name} aria-label="{t('switch_gang')} {other.name}" onclick={() => change(other.id)}><Badge gang={other} size={size * 0.62} /></button>
  {/each}
</div>

<style>
  .who {
    display: flex;
    align-items: center;
    gap: calc(12 * var(--u));
    min-width: 0;
  }
  .names {
    min-width: 0;
    margin-right: calc(4 * var(--u));
  }
  h1,
  p {
    margin: 0;
  }
  h1 {
    font-family: var(--font-head);
    font-size: calc(20 * var(--u));
    font-weight: 600;
    line-height: 1.4;
  }
  p {
    font-size: calc(14 * var(--u));
    line-height: 1.45;
    color: var(--text-2);
  }
  button {
    flex-shrink: 0;
    padding: calc(6 * var(--u));
    border: 0;
    border-radius: calc(9 * var(--u));
    background: var(--control);
    cursor: pointer;
    transition: background-color var(--dur-fast) var(--ease);
  }
  button:hover {
    background-color: var(--control-on);
  }
</style>
