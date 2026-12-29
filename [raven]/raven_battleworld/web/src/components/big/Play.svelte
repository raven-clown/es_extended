<script>
  import Badge from "../Badge.svelte";
  import { here, time } from "../../lib/store.svelte.js";
  import { facing } from "../../lib/match.js";
  import { dissolve } from "../../lib/motion.js";
  import { along, deedText, track } from "../../lib/stats.js";
  import { fill } from "../../lib/text.js";

  // The best moment. The people of it move in the game behind the page, this is the bar around it
  let { match, tones, L } = $props();

  const play = $derived(match.play);
  const person = $derived(play && match.people[play.who]);
  const side = $derived(person ? match.sides[person.side - 1] : match.sides[0]);
  const order = $derived(facing(match));
  const score = (number) => (number === 1 ? match.final.a : match.final.b);
  const line = $derived(play ? track(play.deeds, play.length) : { spots: [], gap: 0.2 });
  // Nothing runs before the game says it began
  const ms = $derived(here.playing ? Math.min(play.length, time.now - here.playing) : 0);
  const done = $derived(play ? along(play.deeds, line.spots, play.length, ms) : 0);
</script>

<div class="play" in:dissolve={{ duration: 300 }} out:dissolve={{ duration: 200 }}>
  <div class="black" class:gone={here.playing}></div>
  <div class="top"></div>
  <div class="bottom"></div>
  <div class="canvas">
    <b class="title">{L.play_title}</b>
    <span class="score">{match.sides[order[0] - 1].name} {score(order[0])} : {score(order[1])} {match.sides[order[1] - 1].name}</span>
    {#if person}
      <div class="who" in:dissolve={{ duration: 250 }}>
        <Badge {side} size={106} tone={tones[person.side].main} />
        <div><b>{person.name}</b><span>{deedText(play, L)}, {fill(L.round, play.round)}{play.clutch ? `, ${L.play_clutch}` : ""}</span></div>
      </div>
      <div class="line" in:dissolve={{ duration: 250 }}>
        <div class="way"><u class="clock" style="transform:translateX({(done - 1) * 100}%)"></u></div>
        {#each play.deeds as [, kind, place], i (i)}
          <div class="deed" class:done={done >= line.spots[i] - 0.002} style="left:{line.spots[i] * 100}%;--w:{line.gap * 100}"><i class:up={kind === 2}></i><span>{match.people[place]?.name ?? ""}</span></div>
        {/each}
      </div>
    {/if}
    <div class="keys"><kbd>Space</kbd><span>{L.play_skip}</span></div>
  </div>
</div>

<style>
  .play,
  .black {
    position: absolute;
    inset: 0;
  }
  .black {
    background: #04060a;
    transition: opacity 400ms var(--ease);
  }
  .gone {
    opacity: 0;
  }
  .top,
  .bottom {
    position: absolute;
    left: 0;
    right: 0;
  }
  .top {
    top: 0;
    height: calc(50% - 444 * var(--u));
    background: #04060a;
  }
  .bottom {
    bottom: 0;
    height: calc(300 * var(--u));
    background: linear-gradient(0deg, #04060a 38%, rgba(4, 6, 10, 0.82) 62%, transparent);
  }
  .title,
  .score {
    position: absolute;
    top: calc(24 * var(--u));
  }
  .title {
    left: calc(150 * var(--u));
    font: 600 calc(25 * var(--u)) / 1.6 var(--font-head);
    color: #fff;
  }
  .score {
    right: calc(150 * var(--u));
    max-width: calc(1000 * var(--u));
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font: 400 calc(19 * var(--u)) / 2.1 var(--font-body);
    color: #dbe2ec;
  }
  .who {
    position: absolute;
    left: calc(150 * var(--u));
    bottom: calc(110 * var(--u));
    display: flex;
    align-items: center;
    gap: calc(24 * var(--u));
    width: calc(800 * var(--u));
  }
  .who div {
    min-width: 0;
  }
  .who b {
    display: block;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font: 600 calc(46 * var(--u)) / 1.35 var(--font-head);
    color: #fff;
  }
  .who span {
    font: 400 calc(21 * var(--u)) / 1.5 var(--font-body);
    color: #cfd6e2;
  }
  .line {
    position: absolute;
    right: calc(150 * var(--u));
    bottom: calc(120 * var(--u));
    width: calc(760 * var(--u));
    height: calc(64 * var(--u));
  }
  .way {
    position: absolute;
    top: calc(7 * var(--u));
    left: 0;
    right: 0;
    height: calc(6 * var(--u));
    overflow: hidden;
    border-radius: 999px;
    background: rgba(255, 255, 255, 0.18);
  }
  u {
    display: block;
    height: 100%;
    background: var(--accent);
    transition: transform 100ms linear;
    border-radius: inherit;
  }
  .deed {
    position: absolute;
    top: 0;
    display: grid;
    justify-items: center;
    width: calc(var(--w) * 7.6 * var(--u) - 10 * var(--u));
    transform: translateX(-50%);
    color: #8b93a4;
    transition: color 250ms var(--ease);
  }
  .deed i {
    width: calc(20 * var(--u));
    height: calc(20 * var(--u));
    border-radius: 50%;
    background: #424a5c;
    box-shadow: 0 0 0 calc(4 * var(--u)) #06080d;
    transition: background-color 250ms var(--ease);
  }
  .deed span {
    max-width: 100%;
    margin-top: calc(10 * var(--u));
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font: 400 calc(17 * var(--u)) / 1.5 var(--font-body);
  }
  .done {
    color: #fff;
  }
  .done i {
    background: #f0924a;
  }
  .done .up {
    background: var(--ok);
  }
  .keys {
    position: absolute;
    left: 0;
    right: 0;
    bottom: calc(34 * var(--u));
    display: flex;
    align-items: center;
    justify-content: center;
    gap: calc(10 * var(--u));
    font: 400 calc(17 * var(--u)) / 1.5 var(--font-body);
    color: #dbe2ec;
  }
  .keys kbd {
    height: calc(28 * var(--u));
    padding: 0 calc(10 * var(--u));
    font-size: calc(14 * var(--u));
  }
</style>
