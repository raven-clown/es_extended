<script>
  import { onDestroy, onMount } from "svelte";
  import Icon from "../Icon.svelte";
  import Segment from "../Segment.svelte";
  import Sheet from "../Sheet.svelte";
  import Slider from "../Slider.svelte";
  import Cover from "./Cover.svelte";
  import { holdMusic, strength } from "../../lib/music.svelte.js";
  import { phone, say, t } from "../../lib/phone.svelte.js";
  import { lengthText } from "../../lib/queue.js";
  import { tube } from "../../lib/tube.js";

  // Which part of a song a story plays. clip is the place in the list of config.music.lua
  let { song, start = 0, clip = 1, onpick, ondrop = null, onclose } = $props();
  const { clips } = phone.cfg.music;
  let from = $state(start);
  let which = $state(clip);
  let length = $state(song.seconds);
  let at = $state(null);
  let player = null;
  const most = $derived(Math.max(0, length - clips[which - 1]));
  const play = () => player?.load(song.id, from);

  onMount(() => {
    holdMusic("story", true);
    player = tube({
      ontime(now, whole) {
        if (whole) length = Math.floor(whole);
        at = now;
        if (now >= from + clips[which - 1]) player.seek(from);
      },
      onbad(why) {
        say(t(why), true);
        onclose();
      },
    });
    player.volume(strength(phone.device.volume));
    play();
  });
  onDestroy(() => {
    player?.close();
    holdMusic("story", false);
  });
  const choose = (value) => {
    which = value;
    from = Math.min(from, Math.max(0, length - clips[value - 1]));
  };
</script>

<Sheet title={t("song_add")} {onclose}>
  <div class="what">
    <Cover id={song.id} size={76} round={16} />
    <span><b class="cut">{song.title}</b><small class="cut">{song.artist}</small></span>
  </div>
  {#if clips.length > 1}<Segment options={clips.map((seconds, i) => ({ value: i + 1, label: t("song_clip", seconds) }))} value={which} onchange={choose} />{/if}
  <div class="part" style:--a={most ? from / length : 0} style:--w={length ? Math.min(1, clips[which - 1] / length) : 1} style:--n={length && at !== null ? Math.min(1, at / length) : 0}><i class="now"></i><i class="cut_"></i><Slider value={from} max={Math.max(1, most)} label={t("music_place")} onchange={(value) => (from = Math.min(value, most))} onend={() => player?.seek(from)} /></div>
  <p>{t("song_start", lengthText(from))}</p>
  <button class="btn main press" onclick={() => { onpick({ ...song, seconds: length, start: from, clip: which }); onclose(); }}>{t("song_take")}</button>
  {#if ondrop}<button class="btn press" onclick={() => { ondrop(); onclose(); }}><Icon name="trash" size={20} />{t("song_drop")}</button>{/if}
</Sheet>

<style>
  .what {
    display: flex;
    align-items: center;
    gap: 15px;
    margin: 0 4px 18px;
  }
  .what span {
    min-width: 0;
  }
  b {
    display: block;
    font: 600 calc(18px * var(--t)) / 1.45 var(--head);
  }
  small {
    display: block;
    font-size: calc(14.5px * var(--t));
    color: var(--tx2);
  }
  .part {
    position: relative;
    height: 54px;
    margin: 20px 0 8px;
    border-radius: 13px;
    overflow: hidden;
    background: repeating-linear-gradient(90deg, var(--line) 0 3px, transparent 3px 8px), var(--card);
  }
  .part :global(input) {
    position: absolute;
    inset: 0;
    width: 100%;
    height: 100%;
    opacity: 0;
  }
  .part:focus-within .cut_ {
    background: rgba(10, 175, 251, 0.26);
  }
  .cut_ {
    position: absolute;
    top: 0;
    bottom: 0;
    left: calc(var(--a) * 100%);
    width: calc(var(--w) * 100%);
    min-width: 12px;
    border-radius: 13px;
    box-shadow: inset 0 0 0 2.5px var(--accent);
    background: rgba(10, 175, 251, 0.16);
  }
  .now {
    position: absolute;
    top: 9px;
    bottom: 9px;
    left: calc(var(--n) * 100%);
    width: 2.5px;
    border-radius: 2px;
    background: var(--tx);
  }
  p {
    margin: 2px 4px 16px;
    font-size: calc(14.5px * var(--t));
    color: var(--tx2);
  }
  .btn {
    width: 100%;
  }
  .btn + .btn {
    margin-top: 10px;
    background: var(--card);
    box-shadow: var(--card-hi);
  }
</style>
