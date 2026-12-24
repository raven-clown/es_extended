<script>
  import Cover from "../music/Cover.svelte";
  import { pictureUrl } from "../../lib/phone.svelte.js";
  import { inkOf, paperOf } from "../../lib/story.js";

  // The story itself: the picture or the colour, the words and the song. words: what is there instead of the text while it is written
  let { story, onready = null, onsong = null, words = null, writing = false } = $props();
  const { picture } = $derived(story);
  const alone = $derived(!picture && !story.text && !!story.song && !writing);
</script>

<div class="card" style:background={picture ? "#07080c" : paperOf(story.paper)} style:color={picture ? "#fff" : inkOf(story.paper)}>
  {#if picture}
    <img class="far" src={pictureUrl(picture.name, true)} alt="" draggable="false" />
    <img class="pic" class:fill={picture.height / picture.width > 1.5} src={pictureUrl(picture.name)} alt="" draggable="false" onload={onready} onerror={onready} />
  {/if}
  <div class="room">
    <div class="words" class:plate={picture} style:top="{story.place}%" style:transform="translateY(-{story.place}%)">
      {#if alone}{:else if words}{@render words()}{:else if story.text}<p class:long={story.text.length > 70}>{story.text}</p>{/if}
    </div>
  </div>
  {#if story.song}
    <svelte:element this={onsong ? "button" : "div"} class="song" class:alone class:press={onsong} onclick={onsong}>
      <Cover id={story.song.id} size={alone ? 236 : 50} round={alone ? 26 : 12} large={alone} />
      <span><b class="cut">{story.song.title}</b><small class="cut">{story.song.artist}</small></span>
    </svelte:element>
  {/if}
</div>

<style>
  .card {
    position: absolute;
    inset: 0;
    overflow: hidden;
  }
  img {
    position: absolute;
    inset: 0;
    width: 100%;
    height: 100%;
    object-fit: contain;
  }
  .fill {
    object-fit: cover;
  }
  .far {
    object-fit: cover;
    filter: blur(28px) brightness(0.5);
    transform: scale(1.2);
  }
  .room {
    position: absolute;
    left: 26px;
    right: 26px;
    top: 140px;
    bottom: 200px;
  }
  .words {
    position: absolute;
    left: 0;
    right: 0;
    width: fit-content;
    margin: 0 auto;
    text-align: center;
  }
  .words :global(p),
  .words :global(textarea) {
    display: block;
    width: 100%;
    margin: 0;
    padding: 0;
    text-align: center;
    font: 600 calc(33px * var(--t)) / 1.42 var(--head);
    letter-spacing: -0.3px;
    white-space: pre-wrap;
    overflow-wrap: anywhere;
  }
  .words :global(.long) {
    font-size: calc(25px * var(--t));
  }
  .plate:not(:empty) {
    padding: 10px 16px;
    border-radius: 18px;
    background: rgba(8, 10, 16, 0.58);
  }
  .plate :global(p),
  .plate :global(textarea) {
    font-size: calc(23px * var(--t));
  }
  .song {
    position: absolute;
    left: 20px;
    bottom: 126px;
    display: flex;
    align-items: center;
    gap: 12px;
    max-width: calc(100% - 40px);
    padding: 7px 18px 7px 7px;
    border-radius: 18px;
    text-align: left;
    color: #fff;
    background: rgba(8, 10, 16, 0.6);
    box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.14);
  }
  .song span {
    min-width: 0;
  }
  b {
    display: block;
    font: 600 calc(15.5px * var(--t)) / 1.45 var(--head);
  }
  small {
    display: block;
    font-size: calc(13.5px * var(--t));
    line-height: 1.45;
    opacity: 0.78;
  }
  .song.alone {
    left: 50%;
    bottom: auto;
    top: 240px;
    display: grid;
    justify-items: center;
    gap: 18px;
    width: 330px;
    max-width: none;
    margin-left: -165px;
    padding: 0;
    text-align: center;
    color: inherit;
    background: none;
    box-shadow: none;
  }
  .alone span {
    width: 100%;
  }
  .alone :global(.cov) {
    box-shadow: 0 30px 44px -22px rgba(0, 0, 0, 0.75);
  }
  .alone b {
    font-size: calc(23px * var(--t));
  }
  .alone small {
    font-size: calc(17px * var(--t));
  }
</style>
