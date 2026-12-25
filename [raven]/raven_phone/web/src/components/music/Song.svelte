<script>
  import Icon from "../Icon.svelte";
  import Cover from "./Cover.svelte";
  import { music } from "../../lib/music.svelte.js";
  import { t } from "../../lib/phone.svelte.js";
  import { lengthText } from "../../lib/queue.js";

  let { song, onclick, onmore = null } = $props();
  const now = $derived(music.song?.id === song.id);
</script>

<div class="song" class:now>
  <button class="press" {onclick}>
    <Cover id={song.id} live={now && music.on} />
    <span><b class="cut">{song.title}</b><small class="cut">{song.artist}</small></span>
    {#if song.seconds > 0}<em>{lengthText(song.seconds)}</em>{/if}
  </button>
  {#if onmore}<button class="dots press" onclick={onmore} aria-label={t("feed_more")}><Icon name="more" size={22} width={2.6} /></button>{/if}
</div>

<style>
  .song {
    display: flex;
    align-items: center;
    padding: 0 4px 0 10px;
  }
  .song > button:first-child {
    display: flex;
    flex: 1;
    align-items: center;
    gap: 13px;
    min-width: 0;
    padding: 8px 0;
    text-align: left;
  }
  .song > button:only-child {
    padding-right: 10px;
  }
  span {
    flex: 1;
    min-width: 0;
  }
  b {
    display: block;
    font: 600 calc(16px * var(--t)) / 1.45 var(--head);
  }
  .now b {
    color: var(--link);
  }
  small {
    display: block;
    font-size: calc(13.5px * var(--t));
    line-height: 1.45;
    color: var(--tx2);
  }
  em {
    font-style: normal;
    font-size: calc(13.5px * var(--t));
    color: var(--tx3);
  }
  .dots {
    display: grid;
    place-items: center;
    width: 42px;
    height: 46px;
    color: var(--tx3);
  }
</style>
