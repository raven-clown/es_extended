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
  <button type="button" class="socket plate" class:on {disabled} aria-pressed={on} onclick={onchange}>
    {@render inside()}
    <span class="ctl"><span class="tick"><Icon name="check" size={12} /></span></span>
  </button>
{:else}
  <div class="socket plate" class:on={value > 0}>
    {@render inside()}
    <span class="ctl"><Small {value} {max} {onchange} {label} /></span>
  </div>
{/if}

<style>
  .socket {
    flex-shrink: 0;
    width: 100%;
    height: var(--socket);
    min-width: 0;
    display: flex;
    flex-direction: column;
    align-items: center;
    padding: calc(6 * var(--u)) calc(5 * var(--u)) calc(7 * var(--u));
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
    height: calc(25 * var(--u));
    margin-top: calc(1 * var(--u));
    font-size: calc(10 * var(--u));
    line-height: calc(12.5 * var(--u));
    color: var(--muted);
    display: -webkit-box;
    -webkit-line-clamp: 2;
    -webkit-box-orient: vertical;
  }
  .ctl {
    height: calc(30 * var(--u));
    margin-top: auto;
    display: grid;
    place-items: center;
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
