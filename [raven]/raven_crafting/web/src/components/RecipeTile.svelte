<script>
  import Thing from "./Thing.svelte";
  import { ui, wordsFor } from "../lib/state.svelte.js";
  import { faceOf, recipePictures, titleOf } from "../lib/rules.js";

  let { recipe, status, selected = false, onpick } = $props();

  const title = $derived(titleOf(recipe, ui.names));
</script>

<button type="button" class="tile rim {status.kind}" class:selected aria-pressed={selected} title="{title}, {wordsFor(status)}" onclick={() => onpick(recipe.index)}>
  <span class="art"><Thing thing={faceOf(recipe)} srcs={recipePictures(recipe, ui.images)} /></span>
  <span class="name">{title}</span>
</button>

<style>
  .tile {
    min-width: 0;
    display: flex;
    flex-direction: column;
    align-items: center;
    gap: calc(4 * var(--u));
    padding: calc(6 * var(--u)) calc(5 * var(--u)) calc(4 * var(--u));
    color: var(--text-2);
    cursor: pointer;
  }
  .tile:hover {
    --edge-ring: rgba(255, 255, 255, 0.24);
    color: var(--text);
  }
  .selected {
    background-color: var(--accent-soft);
    --edge-ring: var(--accent-line);
    color: var(--text);
  }
  .art {
    width: calc(38 * var(--u));
    height: calc(38 * var(--u));
    transition: opacity var(--dur-fast) var(--ease);
  }
  .tile:not(.ready) .art {
    opacity: 0.5;
  }
  .art :global(.ph) {
    width: 100%;
    height: 100%;
  }
  .name {
    width: 100%;
    overflow: hidden;
    font-family: var(--font-body);
    font-size: calc(11.5 * var(--u));
    font-weight: 500;
    line-height: 1.35;
    text-align: center;
    text-overflow: ellipsis;
    white-space: nowrap;
  }
  @media (prefers-reduced-motion: reduce) {
    .art {
      transition: none;
    }
  }
</style>
