<script>
  import Icon from "../Icon.svelte";
  import Cover from "./Cover.svelte";
  import { back, move, music, speaker, toggle } from "../../lib/music.svelte.js";
  import { can, t, visit } from "../../lib/phone.svelte.js";

  // On the lock screen and in the control panel
  let { glass = "gl" } = $props();
</script>

<div class="small {glass}">
  <button class="what press" onclick={() => visit("music", { page: "now" })} aria-label={t("music_now")}>
    <Cover id={music.song.id} size={62} round={15} live={music.on} />
    <span><b class="cut">{music.song.title}</b><small class="cut">{music.song.artist}</small></span>
  </button>
  <div class="do">
    {#if can("musicSpeaker")}<button class="rnd press side" class:on={music.speaker} onclick={speaker} aria-pressed={music.speaker} aria-label={t("music_speaker")}><Icon name="speaker" size={23} /></button>{:else}<i class="side"></i>{/if}
    <button class="rnd press" onclick={back} aria-label={t("music_before")}><Icon name="before" size={27} solid width={2} /></button>
    <button class="rnd press" onclick={toggle} aria-label={t(music.on ? "music_pause" : "music_play")}><Icon name={music.on ? "pause" : "play"} size={33} solid={!music.on} width={music.on ? 3.6 : 1.6} /></button>
    <button class="rnd press" onclick={() => move(1)} aria-label={t("music_next")}><Icon name="skip" size={27} solid width={2} /></button>
    <i class="side"></i>
  </div>
</div>

<style>
  .small {
    padding: 13px 15px 8px;
    border-radius: 28px;
    color: #fff;
  }
  .what {
    display: flex;
    align-items: center;
    gap: 14px;
    width: 100%;
    text-align: left;
  }
  span {
    min-width: 0;
  }
  b {
    display: block;
    font: 600 17px/1.45 var(--head);
  }
  small {
    display: block;
    font-size: 14px;
    line-height: 1.45;
    color: rgba(255, 255, 255, 0.76);
  }
  .do {
    display: flex;
    align-items: center;
    justify-content: space-between;
    margin-top: 4px;
  }
  .rnd {
    width: 52px;
    height: 52px;
  }
  .side {
    width: 42px;
    height: 42px;
  }
  .side.on {
    color: #14171f;
    background: #fff;
  }
</style>
