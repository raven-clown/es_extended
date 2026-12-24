<script>
  import Icon from "../Icon.svelte";
  import Cover from "./Cover.svelte";
  import { move, music, toggle } from "../../lib/music.svelte.js";
  import { t } from "../../lib/phone.svelte.js";

  let { onopen } = $props();
</script>

<div class="mini bar">
  <button class="what press" onclick={onopen} aria-label={t("music_now")}>
    <Cover id={music.song.id} size={46} round={12} />
    <span><b class="cut">{music.song.title}</b><small class="cut">{music.song.artist}</small></span>
  </button>
  <button class="rnd press" onclick={toggle} aria-label={t(music.on ? "music_pause" : "music_play")}><Icon name={music.on ? "pause" : "play"} size={27} solid={!music.on} width={music.on ? 3.4 : 1.6} /></button>
  <button class="rnd press" onclick={() => move(1)} aria-label={t("music_next")}><Icon name="skip" size={24} solid width={2} /></button>
  <i style:transform="scaleX({music.length ? Math.min(1, music.time / music.length) : 0})"></i>
</div>

<style>
  .mini {
    position: relative;
    display: flex;
    align-items: center;
    height: 66px;
    padding: 0 8px 0 10px;
    border-radius: 21px;
    overflow: hidden;
  }
  .what {
    display: flex;
    flex: 1;
    align-items: center;
    gap: 12px;
    min-width: 0;
    text-align: left;
  }
  span {
    min-width: 0;
  }
  b {
    display: block;
    font: 600 calc(15.5px * var(--t)) / 1.4 var(--head);
  }
  small {
    display: block;
    font-size: calc(13px * var(--t));
    line-height: 1.4;
    color: var(--tx2);
  }
  .rnd {
    width: 46px;
    height: 46px;
  }
  i {
    position: absolute;
    left: 0;
    right: 0;
    bottom: 0;
    height: 2.5px;
    background: var(--accent);
    transform-origin: left;
  }
</style>
