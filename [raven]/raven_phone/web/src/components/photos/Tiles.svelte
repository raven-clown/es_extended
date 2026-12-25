<script>
  import { flip } from "svelte/animate";
  import Icon from "../Icon.svelte";
  import { eased, ms } from "../../lib/motion.js";
  import { pictureUrl, t } from "../../lib/phone.svelte.js";
  import { photos, starred } from "../../lib/photos.svelte.js";

  // chosen is a list of ids while several are picked, note writes under a picture
  let { list, onopen, chosen = null, even = false, note = null } = $props();
  const large = (i) => !even && i % 7 === 0;
</script>

<div class="grid" class:even>
  {#each list as p, i (p.id)}
    {@const on = chosen?.includes(p.id)}
    <button animate:flip={{ duration: ms("normal"), easing: eased }} onclick={() => onopen(p, i)} class:tall={large(i)} class:on class:going={photos.going.includes(p.id)} aria-pressed={chosen ? !!on : undefined} aria-label="{t('chat_picture')} {i + 1}">
      <img src={pictureUrl(p.name, !large(i))} alt="" loading="lazy" />
      {#if note}<small>{note(p)}</small>{:else if starred(p.id)}<i class="star"><Icon name="heart" size={17} solid /></i>{/if}
      <i class="mark" class:shown={chosen} class:on>{#if on}<Icon name="check" size={16} width={3} />{/if}</i>
    </button>
  {/each}
</div>

<style>
  .grid {
    display: grid;
    grid-template-columns: repeat(3, 1fr);
    grid-auto-rows: 145px;
    grid-auto-flow: dense;
    gap: 3px;
    margin: 0 -16px;
  }
  button {
    position: relative;
    overflow: hidden;
    background: var(--card);
    transition: opacity var(--dur) var(--ease);
  }
  .going {
    opacity: 0;
  }
  .tall {
    grid-column: span 2;
    grid-row: span 2;
  }
  img {
    width: 100%;
    height: 100%;
    object-fit: cover;
    transition: transform var(--dur) var(--ease), opacity var(--dur) var(--ease);
  }
  button:hover img {
    transform: scale(1.03);
  }
  button.on img {
    opacity: 0.62;
  }
  .star {
    position: absolute;
    left: 8px;
    bottom: 7px;
    display: grid;
    color: #fff;
    filter: drop-shadow(0 1px 3px rgba(0, 0, 0, 0.6));
  }
  small {
    position: absolute;
    left: 6px;
    bottom: 6px;
    padding: 2px 9px;
    border-radius: 8px;
    font: 500 12.5px/18px var(--head);
    color: #fff;
    background: rgba(6, 9, 16, 0.66);
  }
  .mark {
    position: absolute;
    right: 7px;
    top: 7px;
    display: grid;
    place-items: center;
    width: 26px;
    height: 26px;
    border-radius: 50%;
    color: #fff;
    background: rgba(8, 11, 18, 0.35);
    box-shadow: inset 0 0 0 2px #fff;
    opacity: 0;
    transition: opacity var(--dur) var(--ease), background-color var(--dur-fast) var(--ease);
  }
  .mark.shown {
    opacity: 1;
  }
  .mark.on {
    background: #0a9cf2;
  }
</style>
