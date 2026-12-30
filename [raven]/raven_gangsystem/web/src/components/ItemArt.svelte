<script module>
  // Which address had the picture, so one that was seen once is there at once
  const found = new Map();
</script>

<script>
  import Icon from "./Icon.svelte";
  import UsesBar from "./UsesBar.svelte";
  import { held } from "../lib/pieces.svelte.js";
  import { app } from "../lib/store.svelte.js";
  import { itemPictures } from "../lib/logic.js";
  import { barOf } from "../lib/uses.js";

  // The picture of an item. A sign for its kind while there is none. kind: 1 items, 2 money, 3 weapons
  // bare: without the box behind it. price: what somebody hands in. --art sets the size
  let { item, kind, bare = false, price = false } = $props();

  const pictures = $derived(itemPictures(app.config, item, held.pieces));
  const key = $derived(pictures.join());
  const piece = $derived(kind === 1 ? barOf(held.pieces, item, price) : null);
  let missing = $state(0);
  let shown = $state(false);

  $effect.pre(() => {
    missing = found.get(key) || 0;
    shown = found.has(key) && missing < pictures.length;
  });

  function there() {
    shown = true;
    found.set(key, missing);
  }

  function next() {
    shown = false;
    missing++;
    if (missing >= pictures.length) found.set(key, missing);
  }
</script>

<span class="item-art" class:bare>
  <span class="sign" class:gone={shown}><Icon name={kind === 2 ? "coins" : kind === 3 ? "gun" : "box"} /></span>
  {#if pictures[missing]}
    {#key pictures[missing]}
      <img src={pictures[missing]} alt="" class:shown onload={there} onerror={next} />
    {/key}
  {/if}
  {#if piece}<UsesBar {piece} over />{/if}
</span>

<style>
  .item-art {
    position: relative;
    display: block;
    width: var(--art, 4rem);
    height: var(--art, 4rem);
    border-radius: 1.1rem;
    background: var(--card);
    box-shadow: var(--rim);
  }

  .bare {
    background: none;
    box-shadow: none;
  }

  .bare .sign {
    color: rgba(255, 255, 255, 0.62);
  }

  .bare .sign :global(.icon) {
    width: 68%;
    height: 68%;
    stroke-width: 1.1;
  }

  .sign,
  img {
    position: absolute;
    inset: 0;
    transition: opacity var(--fast) var(--ease);
  }

  .sign {
    display: grid;
    place-items: center;
    color: var(--muted);
  }

  .gone {
    opacity: 0;
  }

  img {
    width: 100%;
    height: 100%;
    padding: 0.4rem;
    object-fit: contain;
    opacity: 0;
  }

  .shown {
    opacity: 1;
  }
</style>
