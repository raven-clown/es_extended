<script>
  import Badge from "../Badge.svelte";
  import SubtleNumber from "../SubtleNumber.svelte";
  import Slot from "./Slot.svelte";
  import { fill } from "../../lib/text.js";
  import { alive } from "../../lib/match.js";

  let { teams, clock, match, marked, L } = $props();

  const pips = $derived(Array.from({ length: match.need }));
</script>

{#snippet team(one, right)}
  {@const most = Math.max(match.size, one.people.length)}
  <div class="team" class:right style="--tone:{one.shade.main}">
    <span class="mark"><Badge side={one.side} size={112} tone={one.shade.main} /></span>
    <div class="who">
      <b class:long={[...one.side.name].length > 9}>{one.side.name}</b>
      <span class="pips">{#each pips as _, i (i)}<i class:on={i < one.score}></i>{/each}</span>
    </div>
    {#if most > 15}
      <div class="mass">
        <span><b><SubtleNumber value={alive(one.people)} /></b>{fill(L.count_of, "", one.people.length)}</span>
        <u><s style="--part:{one.people.length ? alive(one.people) / one.people.length : 0}"></s></u>
      </div>
    {:else}
      <div class="slots" class:small={most > 8} style="--n:{most}">
        {#each one.people as person (person.place)}<Slot {person} me={person.place === marked} small={most > 8} mirror={right} />{/each}
      </div>
    {/if}
    <b class="score"><SubtleNumber value={one.score} /></b>
  </div>
{/snippet}

<div class="bar">
  {@render team(teams[0], false)}
  <div class="clock" class:hot={clock.hot}><b>{clock.time}</b><span>{clock.note}</span></div>
  {@render team(teams[1], true)}
</div>

<style>
  .bar {
    display: inline-grid;
    grid-template-columns: 1fr auto 1fr;
    height: calc(82 * var(--u));
    border-radius: calc(20 * var(--u));
    background: rgba(8, 11, 18, 0.72);
    box-shadow: var(--hud-rim);
    font: 600 calc(20 * var(--u)) / 1.2 var(--font-head);
  }
  .team {
    position: relative;
    isolation: isolate;
    display: flex;
    align-items: center;
    gap: calc(18 * var(--u));
    padding: 0 calc(20 * var(--u));
  }
  .team::after {
    content: "";
    position: absolute;
    background: linear-gradient(90deg, var(--tone), transparent 72%);
    inset: 0;
    z-index: -1;
    border-radius: calc(20 * var(--u)) 0 0 calc(20 * var(--u));
    opacity: 0.34;
  }
  .right {
    flex-direction: row-reverse;
  }
  .right::after {
    background: linear-gradient(270deg, var(--tone), transparent 72%);
    border-radius: 0 calc(20 * var(--u)) calc(20 * var(--u)) 0;
  }
  .mark {
    margin: calc(-16 * var(--u)) 0 calc(-16 * var(--u)) calc(-62 * var(--u));
  }
  .right .mark {
    margin: calc(-16 * var(--u)) calc(-62 * var(--u)) calc(-16 * var(--u)) 0;
  }
  .who {
    flex: 1;
    width: calc(112 * var(--u));
    min-width: calc(112 * var(--u));
  }
  .right .who {
    text-align: right;
  }
  .who b {
    display: block;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font-size: calc(21 * var(--u));
  }
  .who .long {
    font-size: calc(17 * var(--u));
    line-height: 1.48;
  }
  .pips {
    display: flex;
    gap: calc(5 * var(--u));
    margin-top: calc(8 * var(--u));
  }
  .right .pips {
    flex-direction: row-reverse;
  }
  .pips i {
    position: relative;
    flex: 1;
    max-width: calc(22 * var(--u));
    height: calc(5 * var(--u));
    border-radius: calc(3 * var(--u));
    background: rgba(255, 255, 255, 0.14);
  }
  .pips i::after {
    content: "";
    position: absolute;
    inset: 0;
    border-radius: inherit;
    background: var(--tone);
    opacity: 0;
    transition: opacity 400ms var(--ease);
  }
  .pips .on::after {
    opacity: 1;
  }
  .slots {
    display: flex;
    gap: calc(6 * var(--u));
    min-width: calc((var(--n) * 56 - 6) * var(--u));
  }
  .slots.small {
    justify-content: flex-start;
    gap: calc(4 * var(--u));
    min-width: calc((var(--n) * 18 - 4) * var(--u));
  }
  .team:not(.right) .slots {
    flex-direction: row-reverse;
  }
  .mass {
    width: calc(274 * var(--u));
  }
  .mass span {
    display: flex;
    align-items: baseline;
    gap: calc(5 * var(--u));
    font: 400 calc(16 * var(--u)) / 1 var(--font-body);
    color: var(--text-2);
  }
  .team:not(.right) .mass span {
    justify-content: flex-end;
  }
  .mass b {
    font: 600 calc(30 * var(--u)) / 1 var(--font-head);
    color: var(--text);
  }
  .mass u {
    position: relative;
    display: block;
    height: calc(8 * var(--u));
    margin-top: calc(8 * var(--u));
    border-radius: 999px;
    background: rgba(255, 255, 255, 0.13);
    overflow: hidden;
  }
  .mass s {
    position: absolute;
    inset: 0;
    background: var(--tone);
    transform: translateX(calc((var(--part) - 1) * 100%));
    transition: transform 250ms var(--ease);
    border-radius: inherit;
  }
  .team:not(.right) .mass s {
    transform: translateX(calc((1 - var(--part)) * 100%));
  }
  .score {
    min-width: calc(46 * var(--u));
    font-size: calc(54 * var(--u));
    line-height: 1;
    text-align: center;
  }
  .clock {
    display: grid;
    align-content: center;
    width: calc(160 * var(--u));
    text-align: center;
    background: rgba(3, 5, 9, 0.42);
  }
  .clock b {
    font-size: calc(40 * var(--u));
    line-height: 1.05;
    transition: color 250ms var(--ease);
  }
  .clock span {
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font: 400 calc(16 * var(--u)) / 1.4 var(--font-body);
    color: var(--text-2);
  }
  .hot b {
    color: #ff5d5d;
  }
</style>
