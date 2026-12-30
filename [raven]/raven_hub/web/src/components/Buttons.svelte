<script>
  import Icon from "./Icon.svelte";
  import { more } from "../lib/scroll.js";
  import { press } from "../lib/ui.svelte.js";

  let { list } = $props();
</script>

<div class="grid fade" data-rows={list.length > 6 ? "many" : list.length > 3 ? "two" : "one"} use:more>
  {#each list as button (button.id)}
    <button type="button" class="r-card" onclick={() => press(button.id)}>
      <span class="large"><Icon name={button.icon} size={190} /></span>
      <i class="r-disc" style="--size:46"><Icon name={button.icon} size={23} /></i>
      <span class="words">
        <strong class="two">{button.label}</strong>
        {#if button.text}<span class="two">{button.text}</span>{/if}
      </span>
      <i class="arrow"><Icon name="right" size={17} /></i>
    </button>
  {/each}
</div>

<style>
  .grid {
    display: grid;
    grid-template-columns: repeat(3, minmax(0, 1fr));
    gap: calc(12 * var(--u));
    height: 100%;
    padding: calc(12 * var(--u));
    overflow-y: auto;
  }
  [data-rows="two"] {
    grid-template-rows: repeat(2, minmax(0, 1fr));
  }
  [data-rows="many"] {
    grid-auto-rows: calc(168 * var(--u));
  }
  button {
    display: flex;
    flex-direction: column;
    justify-content: space-between;
    gap: calc(10 * var(--u));
    overflow: hidden;
    min-width: 0;
    padding: calc(20 * var(--u));
    border: 0;
    text-align: left;
    color: var(--text);
    cursor: pointer;
  }
  .r-card::before {
    transition-duration: var(--dur-fast);
  }
  .r-card:hover::before,
  .r-card:focus-visible::before {
    opacity: 0.55;
  }
  .r-card:focus-visible {
    outline-offset: calc(-3 * var(--u));
  }
  .large {
    position: absolute;
    right: calc(-34 * var(--u));
    bottom: calc(-40 * var(--u));
    color: rgba(170, 215, 245, 0.075);
    transition: transform var(--dur) var(--ease);
  }
  .large :global(svg) {
    stroke-width: 1.1;
  }
  [data-rows="one"] .r-disc {
    visibility: hidden;
  }
  [data-rows="one"] .large {
    top: calc(34 * var(--u));
    right: 0;
    bottom: auto;
    left: 0;
    display: grid;
    place-items: center;
    height: calc(200 * var(--u));
    background: radial-gradient(circle closest-side, rgba(var(--accent-rgb), 0.3), rgba(var(--accent-rgb), 0.09) 55%, transparent);
    color: var(--lit);
  }
  [data-rows="one"] .large :global(svg) {
    transform: scale(0.52);
  }
  button:hover .large {
    transform: translateX(calc(-8 * var(--u)));
  }
  [data-rows="one"] button:hover .large {
    transform: translateY(calc(-5 * var(--u)));
  }
  .words {
    display: grid;
    gap: calc(3 * var(--u));
    padding-right: calc(40 * var(--u));
  }
  strong {
    font-family: var(--font-head);
    font-size: calc(18 * var(--u));
    font-weight: 600;
    line-height: 1.35;
  }
  [data-rows="one"] strong {
    font-size: calc(22 * var(--u));
  }
  .words span {
    font-size: calc(13.5 * var(--u));
    line-height: 1.5;
    color: var(--text-2);
  }
  .grid:not([data-rows="one"]) .words span {
    -webkit-line-clamp: 1;
    overflow-wrap: anywhere;
  }
  .arrow {
    position: absolute;
    right: calc(16 * var(--u));
    bottom: calc(18 * var(--u));
    display: grid;
    place-items: center;
    width: calc(32 * var(--u));
    height: calc(32 * var(--u));
    border-radius: 50%;
    background: rgba(5, 7, 12, 0.7);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.16);
    color: var(--text-2);
    transition: color var(--dur-fast) var(--ease);
  }
  button:hover .arrow {
    color: #ffffff;
  }
</style>
