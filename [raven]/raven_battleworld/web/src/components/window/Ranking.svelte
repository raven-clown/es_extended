<script>
  import Menu from "./Menu.svelte";
  import RankGangs from "./RankGangs.svelte";
  import RankPlayers from "./RankPlayers.svelte";
  import RankWeapons from "./RankWeapons.svelte";
  import Segmented from "../Segmented.svelte";
  import { book, choose, rank } from "../../lib/books.svelte.js";
  import { app } from "../../lib/store.svelte.js";
  import { PERIODS, SORTS } from "../../lib/stats.js";
  import { fill } from "../../lib/text.js";

  let { L, onperson } = $props();

  const PARTS = { gangs: RankGangs, players: RankPlayers, weapons: RankWeapons };
  const { features, arenas } = app.config;
  const large = (text) => text[0].toUpperCase() + text.slice(1);
  const parts = Object.keys(PARTS).filter((name) => features.ranking[name]);
  // Built when they are looked at the first time
  let seen = $state({});

  const modes = $derived(["gangs", "citizens", "open"].filter((name) => features[name]).map((name) => ({ value: `m${["gangs", "citizens", "open"].indexOf(name) + 1}`, label: L[`mode_${name}`] })));
  const where = $derived(book.mode ? `m${book.mode}` : book.arena ? `a${book.arena}` : "all");
  const places = $derived([{ items: [{ value: "all", label: L.every_match }] }, { title: L.mode, items: modes }, { title: L.arena, items: arenas.map((arena, i) => ({ value: `a${i + 1}`, label: arena.name })) }]);
  const sorts = $derived([{ items: SORTS.map((name) => ({ value: name, label: large(L[`sort_${name}`]) })) }, ...(book.extra.length ? [{ title: L.other_numbers, items: book.extra.map(([name, label]) => ({ value: name, label })) }] : [])]);
  const sort = $derived(L[`sort_${book.sort}`] ?? book.extra.find(([name]) => name === book.sort)?.[1] ?? "");

  $effect(() => {
    seen[book.part] = true;
  });
</script>

<div class="ranking">
  <div class="bar">
    <Segmented accent width={130} items={parts.map((name) => ({ name, label: L[`rank_${name}`] }))} value={book.part} onchange={rank} />
    <span class="grow"></span>
    <div class="sort" class:away={book.part !== "players"} inert={book.part !== "players"}><Menu groups={sorts} value={book.sort} label={fill(L.sort_by, sort)} onpick={(value) => choose({ sort: value })} /></div>
    {#if features.stats}<button type="button" class="act" onclick={() => onperson({ number: 0 })}>{L.my_page}</button>{/if}
    <Menu groups={places} value={where} onpick={(value) => choose({ mode: value[0] === "m" ? Number(value.slice(1)) : 0, arena: value !== "all" && value[0] === "a" ? Number(value.slice(1)) : 0 })} />
    <Menu groups={[{ items: PERIODS.map((name, i) => ({ value: i + 1, label: L[`period_${name}`] })) }]} value={book.period} onpick={(value) => choose({ period: value })} />
  </div>
  <div class="parts">
    {#each parts as name (name)}
      {@const Part = PARTS[name]}
      {#if seen[name]}<div class="part" class:on={book.part === name} inert={book.part !== name}><Part {L} {onperson} /></div>{/if}
    {/each}
  </div>
</div>

<style>
  .ranking {
    position: absolute;
    inset: calc(20 * var(--u)) calc(22 * var(--u)) calc(18 * var(--u));
    display: flex;
    flex-direction: column;
  }
  .bar {
    position: relative;
    z-index: 2;
    flex: none;
    display: flex;
    align-items: center;
    gap: calc(10 * var(--u));
    height: calc(46 * var(--u));
    margin-bottom: calc(14 * var(--u));
  }
  .grow {
    flex: 1;
  }
  .sort {
    transition: opacity 250ms var(--ease), visibility 0s;
  }
  .away {
    opacity: 0;
    visibility: hidden;
    transition: opacity 150ms var(--ease), visibility 0s 150ms;
  }
  .parts {
    position: relative;
    flex: 1;
    min-height: 0;
  }
  .part {
    position: absolute;
    inset: 0;
    opacity: 0;
    visibility: hidden;
    transition: opacity 150ms var(--ease), visibility 0s 150ms;
  }
  .part.on {
    opacity: 1;
    visibility: visible;
    transition: opacity 250ms var(--ease);
  }
</style>
