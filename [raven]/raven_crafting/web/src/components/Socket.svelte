<script>
  import Icon from "./Icon.svelte";
  import Small from "./Small.svelte";
  import Thing from "./Thing.svelte";
  import { ui } from "../lib/state.svelte.js";
  import { labelOf } from "../lib/rules.js";

  let { thing, note = "", value = 0, max = 0, toggle = false, on = false, disabled = false, onchange } = $props();

  const label = $derived(labelOf(thing, ui.names));
</script>

{#snippet inside()}
  <span class="art"><Thing {thing} /></span>
  <span class="name">{label}</span>
  <span class="note">{note}</span>
{/snippet}

{#if toggle}
  <button type="button" class="socket rim" class:on {disabled} aria-pressed={on} onclick={onchange}>
    {@render inside()}
    <span class="tick"><Icon name="check" size={12} /></span>
  </button>
{:else}
  <div class="socket rim" class:on={value > 0}>
    {@render inside()}
    <Small {value} {max} {onchange} {label} />
  </div>
{/if}

<style>
  .socket {
    width: 100%;
    min-width: 0;
    display: flex;
    flex-direction: column;
    align-items: center;
    padding: calc(6 * var(--u)) calc(3 * var(--u));
    color: var(--text);
    text-align: center;
  }
  button {
    cursor: pointer;
  }
  button:disabled {
    opacity: 0.5;
    cursor: default;
  }
  .on {
    background-color: var(--accent-soft);
    --edge-ring: var(--accent-line);
  }
  .art {
    width: calc(34 * var(--u));
    height: calc(34 * var(--u));
  }
  .art :global(.ph) {
    width: 100%;
    height: 100%;
    background: none;
    box-shadow: none;
  }
  .name,
  .note {
    max-width: 100%;
    overflow: hidden;
    font-family: var(--font-body);
  }
  .name {
    margin-top: calc(3 * var(--u));
    font-size: calc(11 * var(--u));
    font-weight: 500;
    line-height: 1.3;
    white-space: nowrap;
    text-overflow: ellipsis;
  }
  .note {
    margin: calc(1 * var(--u)) 0 calc(5 * var(--u));
    font-size: calc(10 * var(--u));
    line-height: 1.25;
    color: var(--muted);
  }
  .tick {
    width: calc(20 * var(--u));
    height: calc(20 * var(--u));
    display: grid;
    place-items: center;
    border-radius: calc(6 * var(--u));
    background: var(--surface-1);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--line-strong);
    color: transparent;
    transition:
      background-color var(--dur-fast) var(--ease),
      color var(--dur-fast) var(--ease);
  }
  .on .tick {
    background: var(--accent);
    color: #061420;
  }
  @media (prefers-reduced-motion: reduce) {
    .tick {
      transition: none;
    }
  }
</style>
