<script>
  import Icon from "../Icon.svelte";
  import { pictureUrl, t } from "../../lib/phone.svelte.js";
  import { shape } from "../../lib/post.js";

  // With ondrop each picture can be taken out again
  let { pictures, onopen = null, ondrop = null } = $props();
  let broken = $state({});
</script>

<div class="shots n{pictures.length}" style:aspect-ratio={pictures.length === 1 ? shape(pictures[0]) : null}>
  {#each pictures as p, i (p.name)}
    <div class="one">
      {#if broken[p.name]}<span class="none"><Icon name="photo" size={30} width={1.4} /></span>
      {:else}<button onclick={(e) => { e.stopPropagation(); onopen?.(i); }} aria-label={t("chat_picture")}><img src={pictureUrl(p.name, pictures.length > 2)} alt="" loading="lazy" onerror={() => (broken[p.name] = true)} /></button>{/if}
      {#if ondrop}<button class="rnd gd out press" onclick={() => ondrop(i)} aria-label={t("feed_picture_drop")}><Icon name="x" size={17} width={2.3} /></button>{/if}
    </div>
  {/each}
</div>

<style>
  .shots {
    display: grid;
    gap: 3px;
    border-radius: 15px;
    overflow: hidden;
  }
  .n2,
  .n3,
  .n4 {
    grid-template-columns: 1fr 1fr;
  }
  .n2 {
    height: 216px;
  }
  .n3,
  .n4 {
    height: 292px;
    grid-template-rows: 1fr 1fr;
  }
  .n3 .one:first-child {
    grid-row: span 2;
  }
  .one {
    position: relative;
    min-height: 0;
    background: var(--card2);
  }
  .one > button:first-child {
    display: block;
    width: 100%;
    height: 100%;
  }
  img {
    width: 100%;
    height: 100%;
    object-fit: cover;
  }
  .none {
    display: grid;
    place-items: center;
    height: 100%;
    color: var(--tx3);
  }
  .out {
    position: absolute;
    top: 8px;
    right: 8px;
    width: 34px;
    height: 34px;
  }
</style>
