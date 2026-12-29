<script>
  import Icon from "./Icon.svelte";
  import { more } from "../lib/scroll.js";
  import { say, t } from "../lib/ui.svelte.js";

  // Players to pick from. null while the server is asked: the room is kept, and the old list stays until the new one is there
  let { list, empty, hint = "", icon = "send", busy = false, onpick } = $props();
</script>

<div class="people fade" use:more>
  {#if list === null}
    <p>{hint}</p>
  {:else if list.length === 0}
    <p>{empty}</p>
  {/if}
  {#each list ?? [] as one (one.id)}
    <button type="button" disabled={busy} onclick={() => onpick(one)}>
      <span class="id">{one.id}</span><b class="cut">{one.name || say("player", one.id)}</b><Icon name={icon} size={18} />
    </button>
  {/each}
</div>

<style>
  .people {
    display: grid;
    align-content: start;
    gap: calc(6 * var(--u));
    height: 100%;
    overflow-y: auto;
  }
  p {
    margin: calc(36 * var(--u)) calc(20 * var(--u));
    font-size: calc(14.5 * var(--u));
    text-align: center;
    color: var(--muted);
  }
  button {
    display: grid;
    grid-template-columns: calc(46 * var(--u)) minmax(0, 1fr) auto;
    align-items: center;
    gap: calc(12 * var(--u));
    height: calc(52 * var(--u));
    padding: 0 calc(16 * var(--u)) 0 calc(8 * var(--u));
    border: 0;
    border-radius: calc(26 * var(--u));
    background: var(--glass-card);
    color: var(--text);
    text-align: left;
    cursor: pointer;
    transition: box-shadow var(--dur-fast) var(--ease);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.07), inset 0 calc(1 * var(--u)) 0 rgba(255, 255, 255, 0.1);
  }
  button:hover {
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.26);
  }
  button :global(svg) {
    color: var(--muted);
    transition: color var(--dur-fast) var(--ease);
  }
  button:hover :global(svg) {
    color: var(--accent);
  }
  .id {
    padding: calc(5 * var(--u)) 0;
    border-radius: 999px;
    background: var(--control);
    font-family: var(--font-head);
    font-size: calc(14 * var(--u));
    font-weight: 600;
    text-align: center;
    color: var(--text-2);
  }
  b {
    font-size: calc(15.5 * var(--u));
    font-weight: 500;
  }
</style>
