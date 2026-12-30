<script>
  import Icon from "./Icon.svelte";
  import Picture from "./Picture.svelte";
  import { ui } from "../lib/state.svelte.js";
  import UsesBar from "./UsesBar.svelte";
  import { held } from "../lib/pieces.svelte.js";
  import { glyphOf, picturesOf } from "../lib/rules.js";
  import { barOf } from "../lib/uses.js";

  let { prize, size = 60, tone = null, hidden = false, price = false } = $props();

  const piece = $derived(prize?.kind === "item" ? barOf(held.pieces, prize.name, price) : null);
</script>

<span class="thing" class:small={size < 60} style="--s:{size};--ink:{tone ?? 'var(--muted)'}">
  {#if hidden}
    <Icon name="question" />
  {:else}
    <Picture eager srcs={picturesOf(prize, ui.images, ui.vehicles, held.pieces)} label={prize.label} glyph={glyphOf(prize, ui.icons, ui.customs)} />
    {#if piece}<UsesBar {piece} over />{/if}
  {/if}
</span>

<style>
  .thing {
    position: relative;
    display: grid;
    place-items: center;
    flex-shrink: 0;
    width: calc(var(--s) * var(--u));
    height: calc(var(--s) * var(--u));
    color: var(--ink);
  }
  .thing :global(.pic) {
    width: 100%;
    height: 100%;
  }
  .thing :global(.ph) {
    width: 82%;
    height: 82%;
    max-width: none;
    max-height: none;
    border-radius: 50%;
    background: radial-gradient(closest-side, rgba(255, 255, 255, 0.07), transparent);
    color: var(--ink);
  }
  .thing :global(.ph span) {
    font-size: calc(var(--s) * 0.44 * var(--u));
    color: var(--ink);
  }
  .small :global(.ph) {
    background: none;
  }
  .thing.small > :global(.icon),
  .thing.small :global(.ph .icon) {
    width: 84%;
    height: 84%;
  }
  .thing > :global(.icon),
  .thing :global(.ph .icon) {
    width: 48%;
    height: 48%;
  }
</style>
