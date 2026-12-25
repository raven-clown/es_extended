<script module>
  // Which address had the picture, so one that was seen once is there at once
  const found = new Map();
</script>

<script>
  import Icon from "./Icon.svelte";
  import { app } from "../lib/store.svelte.js";
  import { itemPictures } from "../lib/logic.js";

  // The picture of an item. A sign for its kind while there is none. kind: 1 items, 2 money, 3 weapons
  // bare: without the box behind it. --art sets the size
  let { item, kind, bare = false } = $props();

  const pictures = $derived(itemPictures(app.config, item));
  let missing = $state(0);
  let shown = $state(false);

  $effect.pre(() => {
    missing = found.get(item) || 0;
    shown = found.has(item) && missing < pictures.length;
  });

  function there() {
    shown = true;
    found.set(item, missing);
  }

  function next() {
    shown = false;
    missing++;
    if (missing >= pictures.length) found.set(item, missing);
  }
</script>

<span class="item-art" class:bare>
  <span class="sign" class:gone={shown}><Icon name={kind === 2 ? "coins" : kind === 3 ? "gun" : "box"} /></span>
  {#if pictures[missing]}
    {#key pictures[missing]}
      <img src={pictures[missing]} alt="" class:shown onload={there} onerror={next} />
    {/key}
  {/if}
</span>

<style>
  .item-art {
    position: relative;
    display: block;
    width: var(--art, 4rem);
    height: var(--art, 4rem);
    border-radius: 0.6rem;
    background: linear-gradient(180deg, rgba(255, 255, 255, 0.09), rgba(255, 255, 255, 0.035));
    box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.07);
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
