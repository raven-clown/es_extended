<script>
  import { onMount, tick } from "svelte";
  import Icon from "../Icon.svelte";
  import Page from "../Page.svelte";
  import PickPicture from "../PickPicture.svelte";
  import Audience from "../feed/Audience.svelte";
  import Who from "../feed/Who.svelte";
  import Left from "../feed/Left.svelte";
  import Find from "../music/Find.svelte";
  import Part from "../music/Part.svelte";
  import Card from "./Card.svelte";
  import { drag } from "../../lib/drag.js";
  import { photos } from "../../lib/photos.svelte.js";
  import { can, darkens, phone, t } from "../../lib/phone.svelte.js";
  import { FOR_ALL } from "../../lib/post.js";
  import { PAPERS, paperOf } from "../../lib/story.js";
  import { tellStory } from "../../lib/stories.svelte.js";
  import { reaches } from "../feed/audience.js";

  let { onback, onfriends, picture = null } = $props();
  const { length } = phone.cfg.stories;
  const papers = Math.min(phone.cfg.stories.papers, PAPERS.length);
  let story = $state({ picture, text: "", paper: 1, place: 42, song: null });
  let audience = $state(FOR_ALL);
  let layer = $state(null);
  // The song whose part is chosen right now
  let part = $state(null);
  let busy = $state(false);
  let box = $state();
  const ready = $derived(!busy && (story.picture || story.text.trim() || story.song));

  let writing = $state(!picture);
  async function write() {
    writing = true;
    await tick();
    box?.focus();
  }
  onMount(() => !picture && write());

  function picked(name) {
    if (!name) return (story.picture = null);
    const { width, height } = photos.list?.find((p) => p.name === name) || { width: 3, height: 4 };
    story.picture = { name, width, height };
  }
  let from = 0;
  const pull = {
    start: (e) => !e.target.closest("button, .tools, .foot") && ((from = story.place), true),
    move: (by) => (story.place = Math.round(Math.min(100, Math.max(0, from + by.y / 4.6)))),
    end: (_, { moved }) => !moved && write(),
  };
  async function share() {
    busy = true;
    const { picture, text, paper, place, song } = story;
    const done = await tellStory({ picture: picture?.name, text, paper, place, audience: reaches(audience), song: song?.id, start: song?.start || 0, clip: song?.clip || 0 });
    busy = false;
    if (done) onback();
  }
</script>

{#snippet words()}
  <div class="write">
    <p class:long={story.text.length > 70} aria-hidden="true">{story.text || t("story_text")}&#8203;</p>
    <textarea class:long={story.text.length > 70} bind:this={box} bind:value={story.text} onblur={() => (writing = false)} maxlength={length} placeholder={t("story_text")}></textarea>
  </div>
{/snippet}

<div class="make" use:darkens={"feed"} use:drag={pull}>
  <Card {story} {words} {writing} onsong={() => (part = story.song)} />
  <button class="rnd gd close press" onclick={onback} aria-label={t("back")}><Icon name="x" size={25} width={2.1} /></button>
  <div class="tools">
    <button class="rnd gd press" onclick={() => (layer = "picture")} aria-label={t("feed_picture_add")}><Icon name="photo" size={24} /></button>
    {#if can("storySongs")}<button class="rnd gd press" onclick={() => (story.song ? (part = story.song) : (layer = "songs"))} aria-label={t("song_add")}><Icon name="music" size={24} /></button>{/if}
    {#if !story.picture}<button class="rnd gd paper press" style:background={paperOf((story.paper % papers) + 1)} onclick={() => (story.paper = (story.paper % papers) + 1)} aria-label={t("story_paper")}><Icon name="paper" size={24} /></button>{/if}
  </div>
  <div class="foot">
    <Audience value={audience} glass onclick={() => (layer = "who")} />
    <Left {length} text={story.text} />
    <button class="btn main press" onclick={share} disabled={!ready}>{t("story_post")}<Icon name="up" size={20} width={2.4} /></button>
  </div>
  <div class="over">
    {#if layer === "picture"}<PickPicture fit="screen" none={!!story.picture} onclose={() => (layer = null)} onpick={picked} />
    {:else if layer === "who"}<Who value={audience} onpick={(value) => (audience = value)} onclose={() => (layer = null)} onfriends={() => { layer = null; onfriends(); }} />
    {:else if layer === "songs"}<Page title={t("song_add")} onback={() => (layer = null)}><Find onpick={(song) => { part = song; layer = null; }} /></Page>{/if}
    {#if part}<Part song={part} start={part.start} clip={part.clip || Math.min(2, phone.cfg.music.clips.length)} onpick={(song) => { story.song = song; writing = false; }} ondrop={story.song ? () => (story.song = null) : null} onclose={() => (part = null)} />{/if}
  </div>
</div>

<style>
  .make {
    position: absolute;
    inset: 0;
    z-index: 2;
    overflow: hidden;
    color: #fff;
    background: #07080c;
    animation: up var(--dur) var(--ease);
  }
  @keyframes up {
    from {
      opacity: 0;
      transform: translateY(40px);
    }
  }
  .write {
    position: relative;
  }
  .write p {
    visibility: hidden;
  }
  textarea {
    position: absolute;
    inset: 0;
    height: 100%;
    color: inherit;
    overflow: hidden;
  }
  textarea::placeholder {
    color: inherit;
    opacity: 0.6;
  }
  .make :global(.words) {
    cursor: ns-resize;
  }
  .close {
    position: absolute;
    left: 16px;
    top: 62px;
    width: 46px;
    height: 46px;
  }
  .tools {
    position: absolute;
    right: 16px;
    top: 62px;
    display: flex;
    gap: 10px;
  }
  .tools .rnd {
    width: 46px;
    height: 46px;
  }
  .paper {
    box-shadow: inset 0 0 0 2px rgba(255, 255, 255, 0.75);
  }
  .foot {
    position: absolute;
    left: 16px;
    right: 16px;
    bottom: 40px;
    display: flex;
    align-items: center;
    gap: 12px;
  }
  .foot .btn {
    flex: none;
    min-height: 52px;
    margin-left: auto;
    border-radius: 26px;
    padding: 0 20px 0 24px;
  }
  .foot :global(span) {
    flex: 0 1 auto;
  }
  .over {
    color: var(--tx);
  }
</style>
