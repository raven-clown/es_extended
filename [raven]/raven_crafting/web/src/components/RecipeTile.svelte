<script>
  import Thing from "./Thing.svelte";
  import { ui, wordsFor } from "../lib/state.svelte.js";
  import { faceOf, recipePictures, titleOf } from "../lib/rules.js";

  let { recipe, status, selected = false, onpick } = $props();

  const title = $derived(titleOf(recipe, ui.names));
</script>

<button type="button" class="tile r-card {status.kind}" class:on={selected} aria-pressed={selected} title="{title}, {wordsFor(status)}" onclick={() => onpick(recipe.index)}>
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
    border: 0;
    padding: calc(9 * var(--u)) calc(7 * var(--u)) calc(7 * var(--u));
    color: var(--text-2);
    cursor: pointer;
  }
  .tile:hover {
    color: var(--text);
  }
  .tile:hover:not(.on)::before {
    opacity: 0.4;
  }
  .on {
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
