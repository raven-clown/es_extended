<script>
  import Scene from "./Scene.svelte";
  import { pictureOf } from "../lib/rules.js";
  import { ui } from "../lib/ui.svelte.js";

  let { image = "", scene = "city" } = $props();

  const url = $derived(pictureOf(image, ui.images));
  let there = $state("");
</script>

<span class="picture">
  <Scene name={scene} />
  {#if url}<img src={url} alt="" decoding="async" class:there={there === url} onload={() => (there = url)} />{/if}
</span>

<style>
  .picture,
  img {
    position: absolute;
    inset: 0;
    display: block;
    width: 100%;
    height: 100%;
  }
  img {
    object-fit: cover;
    opacity: 0;
    transition: opacity var(--dur) var(--ease);
  }
  .there {
    opacity: 1;
  }
</style>
