<script>
  import { flip } from "svelte/animate";
  import Arm from "../Arm.svelte";
  import BuffRing from "./BuffRing.svelte";
  import Slot from "./Slot.svelte";
  import { app } from "../../lib/store.svelte.js";
  import { glideOut, reduced } from "../../lib/motion.js";
  import { alive, ranked, sized } from "../../lib/match.js";
  import { fill, num } from "../../lib/text.js";

  let { teams, match, L } = $props();

  // Most people, height of a row, room between two, size of the text
  const THEME = [[6, 58, 0, 19.5], [10, 47, 0, 18], [15, 40, 0, 16.5], [20, 35, 0, 15.5], [25, 29, 0, 14.5], [99, 25, 0, 14]];
  const SLANT = [[6, 58, 6, 19], [10, 46, 5, 17.5], [15, 38, 4, 16], [20, 33, 4, 15], [25, 27, 3, 14], [99, 23, 2, 13.5]];

  const slant = $derived(app.look === "slant");
  const people = $derived(Math.max(...teams.map((one) => one.people.length), 1));
  const size = $derived(sized(slant ? SLANT : THEME, people));
  const small = $derived(people > 10);
  const tiny = $derived(people > 20);
  const top = $derived(Math.max(1, ...teams.flatMap((one) => one.people.map((person) => person.damage))));
  const arm = $derived(tiny ? 34 : small ? 46 : 60);
  const COLUMNS = $derived([slant ? 46 : small ? 24 : 44, 0, tiny ? 84 : small ? 108 : 136, 54, 54, 54, 56, 98]);
  const HEAD = $derived([["table_kills", "kills"], ["table_deaths", "deaths"], ["table_assists", "assists"], ["table_revives", "revives"], ["table_damage", "damage"]]);
  const grid = $derived(COLUMNS.map((w) => (w ? `calc(${w} * var(--u))` : "minmax(0, 1fr)")).join(" "));
  const sum = (list, name) => list.reduce((all, person) => all + person[name], 0);

  function cell(right) {
    const w = tiny ? 22 : small ? 25 : 30;
    const h = tiny ? 12 : small ? 15 : 19;
    return { w, h, l: h * 0.372, X: (x) => (right ? w + h * 0.372 - x : x) };
  }

  function drop() {
    return { duration: reduced() ? 0 : 220, easing: glideOut, css: (t, u) => `opacity:${t};transform:translateY(calc(${-8 * u} * var(--u)))` };
  }
  const away = () => ({ duration: reduced() ? 0 : 130, css: (t) => `opacity:${t}` });
</script>

{#snippet life(person, right)}
  {#if slant}
    {@const box = cell(right)}
    {@const points = (list) => list.map(([x, y]) => `${box.X(x)},${y}`).join(" ")}
    {@const full = box.w * (person.health / 100)}
    <svg class="life" viewBox="0 0 {box.w + box.l} {box.h}" style="--w:{box.w + box.l};--h:{box.h}" aria-hidden="true">
      <polygon points={points([[0, 0], [box.w, 0], [box.w + box.l, box.h], [box.l, box.h]])} fill="#080c14" stroke="rgba(255,255,255,.28)" />
      {#if person.out}
        {@const [x, y, r] = [(box.w + box.l) / 2, box.h / 2, box.h * 0.24]}
        <path d="M{x - r} {y - r}L{x + r} {y + r}M{x + r} {y - r}L{x - r} {y + r}" stroke="#aab3c4" stroke-width={tiny ? 1.5 : 2.2} />
      {:else}
        <polygon points={points([[box.w - full + 1.5, 1.5], [box.w - 1, 1.5], [box.w + box.l - 1.5, box.h - 1.5], [box.w - full + box.l, box.h - 1.5]])} fill="var(--high)" />
        {#if person.armour > 0}
          {@const part = (box.w * person.armour) / 100}
          <polygon points={points([[box.w - part + 1 + (box.h - 4.5) * 0.372, box.h - 4.5], [box.w - 1 + (box.h - 4.5) * 0.372, box.h - 4.5], [box.w + box.l - 1.5, box.h - 1], [box.w - part + box.l, box.h - 1]])} fill="#f1f6ff" />
        {/if}
      {/if}
    </svg>
  {:else}
    <span class="slot"><Slot {person} {small} mirror={right} plain /></span>
  {/if}
{/snippet}

{#snippet wing(one, right)}
  {@const list = ranked(one.people)}
  <div class="wing" class:right style="--grid:{grid};--tone:{one.shade.main};--high:{one.shade.high};--low:{one.shade.low};--deep:{one.shade.deep}">
    <div class="head">
      <span></span>
      <span class="name">{#if slant}{L.alive}<b>{fill(L.count_of, alive(one.people), one.people.length)}</b>{:else}{L.alive} <b>{alive(one.people)}</b> {fill(L.count_of, "", one.people.length).trim()}{/if}</span>
      <span>{L.table_weapons}{#if slant}<b>&nbsp;</b>{/if}</span>
      {#each HEAD as [label, name] (name)}<span>{L[label]}{#if slant}<b>{num(sum(one.people, name))}</b>{/if}</span>{/each}
    </div>
    {#each list as person (person.place)}
      {@const buffs = Object.entries(person.buffs)}
      <div class="row" class:out={person.out} class:me={person.place === match.place} animate:flip={{ duration: reduced() ? 0 : 250, easing: glideOut }}>
        {#if slant}<i></i><i class="fill"></i>{/if}
        {@render life(person, right)}
        <span class="name"><em>{person.name}</em>{#if !person.out}{#each buffs.slice(0, 2) as [buff, data] (buff)}<BuffRing buff={Number(buff)} {data} size={small ? 17 : 23} />{/each}{/if}</span>
        <span class="arms">{#each person.arms.slice(0, 2) as code, n (n)}<Arm {code} width={arm} height={Math.min(26, size[1] - 5)} />{/each}</span>
        <span class="kills">{person.kills}</span>
        <span class="dim">{person.deaths}</span>
        <span class="dim">{person.assists}</span>
        <span class="dim">{person.revives}</span>
        <span class="damage">{num(person.damage)}{#if !tiny}<u><s style="--part:{person.damage / top}"></s></u>{/if}</span>
      </div>
    {/each}
  </div>
{/snippet}

<div class="table" class:slant class:small style="--row:{size[1]};--room:{size[2]};--text-size:{size[3]};--side:{Math.min(46, size[1] - 10)}" in:drop out:away>
  {@render wing(teams[0], false)}
  {@render wing(teams[1], true)}
</div>

<style>
  .table {
    --u: calc(min(1vh / 10.8, 1vw / 15.4) * min(var(--ui-scale), 1.1));
    position: absolute;
    left: calc(50% - 740 * var(--u));
    top: calc(104 * var(--u));
    width: calc(1480 * var(--u));
    display: grid;
    grid-template-columns: 1fr 1fr;
    padding: calc(8 * var(--u)) 0 calc(10 * var(--u));
    border-radius: calc(20 * var(--u));
    background: radial-gradient(calc(540 * var(--u)) calc(290 * var(--u)) at 6% 0, var(--wash), transparent 72%), rgba(8, 11, 18, 0.86);
    box-shadow: var(--hud-rim);
    font: 600 calc(var(--text-size) * var(--u)) / 1.1 var(--font-head);
  }
  .wing {
    min-width: 0;
    padding: 0 calc(14 * var(--u));
  }
  .wing.right {
    box-shadow: inset 1px 0 0 rgba(255, 255, 255, 0.08);
  }
  .head,
  .row {
    position: relative;
    display: grid;
    grid-template-columns: var(--grid);
    align-items: center;
    padding: 0 calc(10 * var(--u));
    text-align: center;
  }
  /* The other side is the same row from the other end */
  .right .head,
  .right .row {
    direction: rtl;
  }
  .right .head > *,
  .right .row > * {
    direction: ltr;
  }
  .head {
    height: calc(38 * var(--u));
    font: 400 calc(14.5 * var(--u)) / 1.3 var(--font-body);
    color: var(--text-2);
  }
  .head span {
    white-space: nowrap;
  }
  .head b {
    font: 600 calc(15.5 * var(--u)) / 1.2 var(--font-head);
    color: var(--text);
  }
  .row {
    height: calc(var(--row) * var(--u));
    border-top: 1px solid rgba(255, 255, 255, 0.06);
  }
  .me {
    border-radius: calc(12 * var(--u));
    background: rgba(var(--accent-rgb), 0.26);
    border-color: transparent;
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--accent);
  }
  .slot {
    --w: 40;
    --h: var(--side);
    display: grid;
    place-items: center;
  }
  .small .slot {
    --w: 11;
  }
  .name {
    display: flex;
    align-items: center;
    gap: calc(7 * var(--u));
    min-width: 0;
    padding: 0 calc(6 * var(--u)) 0 calc(14 * var(--u));
    text-align: left;
    white-space: nowrap;
  }
  .right .name {
    flex-direction: row-reverse;
    padding: 0 calc(14 * var(--u)) 0 calc(6 * var(--u));
    text-align: right;
  }
  .head .name {
    display: block;
  }
  em {
    overflow: hidden;
    text-overflow: ellipsis;
    font-style: normal;
    line-height: 1.5;
  }
  .arms {
    display: flex;
    justify-content: center;
    gap: calc(7 * var(--u));
    color: #e6edf7;
  }
  .kills {
    font-size: 1.25em;
  }
  .dim {
    color: var(--text-2);
  }
  .out .name,
  .out .kills,
  .out .dim,
  .out .damage {
    color: #7f879a;
  }
  .out .arms {
    opacity: 0.4;
  }
  u {
    position: relative;
    display: block;
    height: calc(3 * var(--u));
    margin: calc(5 * var(--u)) calc(10 * var(--u)) 0;
    border-radius: 999px;
    background: rgba(255, 255, 255, 0.1);
    overflow: hidden;
  }
  s {
    position: absolute;
    inset: 0;
    background: var(--tone);
    border-radius: inherit;
    transform: translateX(calc((var(--part) - 1) * 100%));
    transition: transform 250ms var(--ease);
  }
  .right s {
    transform: translateX(calc((1 - var(--part)) * 100%));
  }
  .out s {
    background: #5a6072;
  }

  .slant {
    left: calc(50% - 720 * var(--u));
    top: calc(112 * var(--u));
    width: calc(1440 * var(--u));
    gap: calc(20 * var(--u));
    padding: 0;
    border-radius: 0;
    background: none;
    box-shadow: none;
  }
  .slant .wing {
    --lean: calc(var(--row) * 0.372 * var(--u));
    padding: 0;
    box-shadow: none;
  }
  .slant .head,
  .slant .row {
    padding: 0 calc(12 * var(--u));
  }
  .slant .head {
    height: calc(48 * var(--u));
    color: #d5dbe7;
    text-shadow: 0 1px 3px rgba(0, 0, 0, 0.9);
  }
  .slant .head b {
    display: block;
    font-size: calc(18 * var(--u));
    color: #fff;
  }
  .slant .row {
    margin-bottom: calc(var(--room) * var(--u));
    border: 0;
    border-radius: 0;
    background: none;
  }
  .slant .row > span,
  .slant .row > .life {
    position: relative;
  }
  .slant .row > i {
    position: absolute;
    inset: 0;
    background: rgba(150, 168, 196, 0.36);
    clip-path: polygon(0 0, calc(100% - var(--lean)) 0, 100% 100%, var(--lean) 100%);
  }
  .slant .right .row > i {
    clip-path: polygon(var(--lean) 0, 100% 0, calc(100% - var(--lean)) 100%, 0 100%);
  }
  .slant .row > .fill {
    inset: 1px;
    background: linear-gradient(180deg, rgba(255, 255, 255, 0.07), transparent 50%), linear-gradient(90deg, var(--tone) -35%, var(--low) 24%, #111723 74%);
  }
  .slant .right .row > .fill {
    background: linear-gradient(180deg, rgba(255, 255, 255, 0.07), transparent 50%), linear-gradient(270deg, var(--tone) -35%, var(--low) 24%, #111723 74%);
  }
  .slant .out > i {
    background: rgba(150, 168, 196, 0.2);
  }
  .slant .out > .fill,
  .slant .right .out > .fill {
    background: #0f141e;
  }
  .slant .me > i {
    background: #fff;
  }
  .slant .me > .fill {
    inset: calc(2 * var(--u));
  }
  .slant .out > span {
    color: #929bad;
  }
  .slant s {
    background: var(--high);
  }
  .slant .out s {
    background: #5a6072;
  }
  .life {
    display: block;
    width: calc(var(--w) * var(--u));
    height: calc(var(--h) * var(--u));
    margin: auto;
    overflow: visible;
  }
</style>
