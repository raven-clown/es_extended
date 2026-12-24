<script>
  import Icon from "../Icon.svelte";
  import Sheet from "../Sheet.svelte";
  import Slider from "../Slider.svelte";
  import Cover from "./Cover.svelte";
  import Menu from "./Menu.svelte";
  import Song from "./Song.svelte";
  import { drag } from "../../lib/drag.js";
  import { back, cover, move, music, repeat, seek, shuffle, speaker, stopMusic, toggle } from "../../lib/music.svelte.js";
  import { sheet } from "../../lib/motion.js";
  import { can, darkens, t } from "../../lib/phone.svelte.js";
  import { lengthText, NO, ONE } from "../../lib/queue.js";
  import { awake } from "../../lib/awake.js";

  let { here, onclose } = $props();
  let node = $state();
  let menu = $state(false);
  let queue = $state(false);
  // Where the thumb is while it is pulled
  let pulled = $state(null);
  const { song } = $derived(music);
  const after = $derived(music.queue.order.slice(music.queue.at + 1));
  const at = $derived(pulled ?? Math.min(music.time, music.length || music.time));
  function jump(one) {
    music.queue.at = music.queue.order.findIndex((s) => s.id === one.id) - 1;
    move(1);
    queue = false;
  }
  const key = (e) => {
    if (e.key !== "Escape" || !awake(node) || menu || queue) return;
    e.stopPropagation();
    onclose();
  };
</script>

<svelte:window onkeydowncapture={key} />
{#if song}
  <section bind:this={node} use:darkens={"music"} in:sheet={{}} out:sheet={{}}>
    <img class="far" src={cover(song.id)} alt="" />
    <header use:drag={{ end: (by) => by.y > 60 && onclose() }}>
      <button class="rnd press" onclick={onclose} aria-label={t("back")}><Icon name="next1" size={25} width={2.1} /></button>
      <h2>{t("music_now")}</h2>
      <button class="rnd press" onclick={() => (menu = true)} aria-label={t("feed_more")}><Icon name="more" size={25} width={2.6} /></button>
    </header>
    <div class="record" class:out={music.on && !music.waits}>
      <div class="disc"><div class="turn" class:still_={!here || !music.on || music.waits}><Cover id={song.id} size={96} round={48} /></div></div>
      {#key song.id}<div class="sleeve"><Cover id={song.id} size={284} round={14} large /></div>{/key}
    </div>
    <div class="what"><b class="cut">{song.title}</b><small class="cut">{song.artist}</small></div>
    <div class="time">
      <Slider value={at} max={Math.max(1, music.length)} label={t("music_place")} onchange={(value) => (pulled = value)} onend={() => { if (pulled !== null) seek(pulled); pulled = null; }} />
      <p><span>{lengthText(at)}</span><span>{music.length ? lengthText(music.length) : ""}</span></p>
    </div>
    <div class="do">
      <button class="rnd press" class:on={music.shuffle} onclick={shuffle} aria-pressed={music.shuffle} aria-label={t("music_shuffle")}><Icon name="shuffle" size={25} width={2} /></button>
      <button class="rnd press skip" onclick={back} aria-label={t("music_before")}><Icon name="before" size={33} solid width={2} /></button>
      <button class="rnd press big" onclick={toggle} aria-label={t(music.on ? "music_pause" : "music_play")}>{#if music.on}<Icon name="pause" size={40} width={3.8} />{:else}<Icon name="play" size={40} solid width={1.6} />{/if}</button>
      <button class="rnd press skip" onclick={() => move(1)} aria-label={t("music_next")}><Icon name="skip" size={33} solid width={2} /></button>
      <button class="rnd press" class:on={music.repeat !== NO} onclick={repeat} aria-pressed={music.repeat !== NO} aria-label={t("music_repeat")}><Icon name="repeat" size={25} width={2} />{#if music.repeat === ONE}<em>1</em>{/if}</button>
    </div>
    <footer>
      {#if can("musicSpeaker")}<button class="loud press" class:on={music.speaker} onclick={speaker} aria-pressed={music.speaker}><Icon name="speaker" size={22} width={2} /><span><b>{t("music_speaker")}</b><small>{t(music.speaker ? "music_speaker_on" : "music_speaker_off")}</small></span></button>{/if}
      <button class="rnd press list" onclick={() => (queue = true)} disabled={!after.length} aria-label={t("music_queue")}><Icon name="list" size={25} width={2} /></button>
    </footer>
    <div class="over">
      {#if menu}<Menu {song} next={false} onstop={stopMusic} onclose={() => (menu = false)} />{/if}
      {#if queue}<Sheet title={t("music_queue")} onclose={() => (queue = false)}><div class="group">{#each after.slice(0, 60) as one (one.id)}<Song song={one} onclick={() => jump(one)} />{/each}</div></Sheet>{/if}
    </div>
  </section>
{/if}

<style>
  section {
    --card2: rgba(255, 255, 255, 0.24);
    --line: transparent;
    position: absolute;
    inset: 0;
    z-index: 6;
    display: flex;
    flex-direction: column;
    padding: 58px 26px 40px;
    overflow: hidden;
    color: #fff;
    background: #10131b;
  }
  .far {
    position: absolute;
    inset: -60px;
    width: calc(100% + 120px);
    height: calc(100% + 120px);
    object-fit: cover;
    filter: blur(46px) brightness(0.42) saturate(1.25);
  }
  section > :not(.far, .over) {
    position: relative;
  }
  header {
    display: flex;
    align-items: center;
    margin: 0 -10px;
  }
  header .rnd {
    width: 46px;
    height: 46px;
  }
  header .rnd:first-child {
    transform: rotate(90deg);
  }
  h2 {
    flex: 1;
    text-align: center;
    font: 600 calc(17px * var(--t)) / 1.6 var(--head);
  }
  .record {
    flex: none;
    align-self: flex-start;
    width: 284px;
    height: 284px;
    margin: 44px 0 0 50px;
    transition: transform var(--d-lock) var(--ease);
  }
  .record.out {
    transform: translateX(-42px);
  }
  .sleeve {
    position: absolute;
    inset: 0;
    border-radius: 14px;
    box-shadow: 0 34px 50px -24px rgba(0, 0, 0, 0.85), 12px 0 22px -10px rgba(0, 0, 0, 0.65), 0 0 0 1px rgba(255, 255, 255, 0.08);
    animation: in var(--dur) var(--ease);
  }
  @keyframes in {
    from {
      opacity: 0;
      transform: scale(0.97);
    }
  }
  .disc {
    position: absolute;
    top: 9px;
    left: 9px;
    width: 266px;
    height: 266px;
    border-radius: 50%;
    transition: transform var(--d-lock) var(--ease);
    box-shadow: 0 24px 40px -20px rgba(0, 0, 0, 0.9);
  }
  .out .disc {
    transform: translateX(98px);
  }
  .turn {
    display: grid;
    place-items: center;
    width: 100%;
    height: 100%;
    border-radius: 50%;
    background: conic-gradient(from 30deg, transparent 0 8%, rgba(255, 255, 255, 0.17) 13%, transparent 19% 50%, transparent 58%, rgba(255, 255, 255, 0.13) 63%, transparent 70%), repeating-radial-gradient(circle, #14161c 0 2px, #1d2028 3px 4px);
    animation: turn 5s linear infinite;
  }
  .turn.still_ {
    animation-play-state: paused;
  }
  @keyframes turn {
    to {
      transform: rotate(360deg);
    }
  }
  .turn > :global(.cov) {
    box-shadow: 0 0 0 5px #0c0e13;
  }
  .what {
    margin-top: 42px;
  }
  .what b {
    display: block;
    font: 600 calc(25px * var(--t)) / 1.45 var(--head);
    letter-spacing: -0.2px;
  }
  .what small {
    display: block;
    font-size: calc(17px * var(--t));
    line-height: 1.45;
    color: rgba(255, 255, 255, 0.74);
  }
  .time {
    margin-top: 16px;
  }
  .time p {
    display: flex;
    justify-content: space-between;
    font-size: 13.5px;
    color: rgba(255, 255, 255, 0.7);
  }
  .do {
    display: flex;
    align-items: center;
    justify-content: space-between;
    margin: 12px -8px 0;
  }
  .do .rnd {
    position: relative;
    width: 52px;
    height: 52px;
    color: rgba(255, 255, 255, 0.72);
  }
  .do .skip {
    width: 60px;
    height: 60px;
    color: #fff;
  }
  .do .big {
    width: 82px;
    height: 82px;
    color: #10131b;
    background: #fff;
    box-shadow: 0 18px 30px -14px rgba(0, 0, 0, 0.7);
  }
  .do .on {
    color: #54c8ff;
  }
  em {
    position: absolute;
    right: 5px;
    top: 5px;
    width: 16px;
    border-radius: 8px;
    font: 600 11.5px/16px var(--head);
    text-align: center;
    color: #10131b;
    background: #54c8ff;
  }
  footer {
    display: flex;
    align-items: center;
    gap: 10px;
    margin-top: auto;
  }
  .loud {
    display: flex;
    flex: 1;
    align-items: center;
    gap: 13px;
    min-width: 0;
    height: 62px;
    padding: 0 18px;
    border-radius: 20px;
    text-align: left;
    background: rgba(255, 255, 255, 0.13);
    transition: background-color var(--dur) var(--ease), color var(--dur) var(--ease);
  }
  .loud.on {
    color: #10131b;
    background: #fff;
  }
  .loud b {
    display: block;
    font: 600 calc(15.5px * var(--t)) / 1.35 var(--head);
  }
  .loud small {
    display: block;
    font-size: calc(13px * var(--t));
    line-height: 1.4;
    opacity: 0.75;
  }
  .list {
    width: 62px;
    height: 62px;
    margin-left: auto;
    border-radius: 20px;
    background: rgba(255, 255, 255, 0.13);
  }
  .over {
    position: absolute;
    inset: 0;
    color: var(--tx);
    pointer-events: none;
  }
  .over > :global(*) {
    pointer-events: auto;
  }
  :global(.screen.dark) .over {
    --card2: #22252e;
    --line: rgba(255, 255, 255, 0.07);
  }
  :global(.screen.light) .over {
    --card2: #eef0f5;
    --line: rgba(18, 26, 46, 0.09);
  }
  .over .group {
    max-height: 600px;
    overflow: hidden auto;
  }
</style>
