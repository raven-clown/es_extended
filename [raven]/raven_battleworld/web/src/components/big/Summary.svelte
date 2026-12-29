<script>
  import Arm from "../Arm.svelte";
  import Badge from "../Badge.svelte";
  import Points from "./Points.svelte";
  import { app, time } from "../../lib/store.svelte.js";
  import { PHASE, facing, left, sized } from "../../lib/match.js";
  import { dissolve } from "../../lib/motion.js";
  import { clock, fill, kda, num } from "../../lib/text.js";

  let { match, tones, L } = $props();

  // Most people of a side, height of a row, size of the text
  const ROWS = [[5, 68, 20], [8, 48, 18.5], [10, 42, 18], [15, 35, 17], [20, 28, 15.5], [25, 23.5, 14.5], [99, 22, 14.5]];

  const final = $derived(match.final);
  const order = $derived(facing(match));
  const teams = $derived(order.map((number) => ({ number, side: match.sides[number - 1], people: final.people.filter((row) => row.side === number), score: number === 1 ? final.a : final.b })));
  const people = $derived(Math.max(1, ...teams.map((one) => one.people.length)));
  const size = $derived(sized(ROWS, people));
  const many = $derived(people > 10);
  const total = $derived(final.rounds.reduce((all, [, , seconds]) => all + seconds, 0));
  const awards = $derived([
    ...final.people.filter((row) => row.mvp).map((row) => ({ row, label: L.mvp, value: `${row.kills} / ${row.deaths} / ${row.assists}`, gold: true })),
    ...final.people.filter((row) => row.award).map((row) => {
      const name = app.config.awards[row.award - 1];
      return { row, label: L[`award_${name}`], value: fill(L[`award_value_${name}`], num(row.value)) };
    }),
  ]);
  const word = (number) => (final.winner === 0 ? L.draw : final.winner === number ? L.win : L.lose);
</script>

<div class="summary" style="--a:{tones[order[0]].main};--b:{tones[order[1]].main};--a-low:{tones[order[0]].low};--b-low:{tones[order[1]].low}" in:dissolve={{ duration: 350 }} out:dissolve={{ duration: 200 }}>
  <div class="ground"></div>
  <div class="canvas" class:many style="--row:{size[1]};--text-size:{size[2]}">
    <header>
      {#each teams as one, i (one.number)}
        <div class="team" class:right={i === 1}>
          <Badge side={one.side} size={many ? 84 : 112} tone={tones[one.number].main} />
          <div><b>{one.side.name}</b><span class:won={final.winner === one.number}>{word(one.number)}</span></div>
        </div>
        {#if i === 0}
          <div class="middle">
            <strong>{teams[0].score} : {teams[1].score}</strong>
            <span>{app.config.arenas[match.arena - 1]?.name}, {clock(total)}, {match.code}</span>
          </div>
        {/if}
      {/each}
    </header>

    <div class="rounds">
      {#each final.rounds as [winner, how, seconds], i (i)}
        <div style="flex:{Math.max(seconds, total * 0.06, 1)};--tone:{winner ? tones[winner].main : '#6d778b'}" title={L[`how_${how}`]}><b>{i + 1}</b><span>{clock(seconds)}</span></div>
      {/each}
    </div>
    {#if final.walkover}<p>{L.walkover}</p>{/if}

    <div class="tables">
      {#each teams as one, side (one.number)}
        <div class="table" class:other={side === 1}>
          <div class="line names"><span>{L.table_name}</span><span>{L.table_weapons}</span><span>{L.table_kills} / {L.table_deaths} / {L.table_assists}</span><span>{L.table_revives}</span><span>{L.table_damage}</span><span>{L.kda}</span></div>
          {#each one.people as row (row.place)}
            <div class="line" class:me={row.place === match.place} class:gone={row.gone}>
              <span class="name"><em>{row.name}</em>{#if row.mvp}<i>{L.mvp}</i>{:else if row.gone}<small>{L.table_gone}</small>{/if}</span>
              <span class="arms">{#each (row.arms ?? []).slice(0, 2) as code, n (n)}<Arm {code} width={many ? 42 : 58} height={Math.min(28, size[1] - 4)} />{/each}</span>
              <span class="strong">{row.kills} / {row.deaths} / {row.assists}</span>
              <span>{row.revives}</span>
              <span>{num(row.damage)}</span>
              <span class="strong">{kda(row)}</span>
            </div>
          {/each}
        </div>
      {/each}
    </div>

    <div class="grow"></div>
    {#if awards.length > 0}
      <div class="awards">
        {#each awards as { row, label, value, gold } (row.place + label)}
          <div style="--tone:{tones[row.side].text}"><small class:gold>{label}</small><b>{row.name}</b><span>{value}</span></div>
        {/each}
      </div>
    {/if}
    <footer>
      <Points {match} {L} />
      <span class="keys">{#if match.phase === PHASE.final && match.place > 0}{fill(L.back_in, clock(Math.ceil(left(match, time.now))))}{/if}<kbd>Space</kbd><b>{L.close_summary}</b></span>
    </footer>
  </div>
</div>

<style>
  .summary,
  .ground {
    position: absolute;
    inset: 0;
  }
  .ground {
    background: linear-gradient(90deg, rgba(8, 12, 20, 0.42), rgba(8, 12, 20, 0.96) 38%, rgba(8, 12, 20, 0.96) 62%, rgba(8, 12, 20, 0.42)), linear-gradient(90deg, var(--a-low), #0a0e17 48%, #0a0e17 52%, var(--b-low));
  }
  .canvas {
    display: flex;
    flex-direction: column;
    padding: calc(38 * var(--u)) calc(110 * var(--u)) calc(34 * var(--u));
  }
  header {
    display: grid;
    grid-template-columns: 1fr auto 1fr;
    align-items: center;
    gap: calc(40 * var(--u));
    animation: rise 400ms var(--ease) both;
  }
  .team {
    display: flex;
    align-items: center;
    gap: calc(24 * var(--u));
    min-width: 0;
  }
  .team div {
    min-width: 0;
  }
  .right {
    flex-direction: row-reverse;
    text-align: right;
  }
  .team b {
    display: block;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font: 600 calc(42 * var(--u)) / 1.35 var(--font-head);
  }
  .team span {
    font: 600 calc(21 * var(--u)) / 1.4 var(--font-head);
    color: #c0c8d6;
  }
  .team .won {
    color: #8ff0bf;
  }
  .middle {
    text-align: center;
    font: 400 calc(18 * var(--u)) / 1.5 var(--font-body);
    color: #cfd6e2;
  }
  .middle strong {
    display: block;
    font: 600 calc(88 * var(--u)) / 1.1 var(--font-head);
    color: #fff;
  }
  .many .middle strong {
    font-size: calc(64 * var(--u));
  }
  .rounds {
    display: flex;
    gap: calc(6 * var(--u));
    height: calc(46 * var(--u));
    margin-top: calc(22 * var(--u));
    animation: rise 400ms var(--ease) 60ms both;
  }
  .many .rounds {
    height: calc(34 * var(--u));
    margin-top: calc(12 * var(--u));
  }
  .rounds div {
    position: relative;
    display: flex;
    align-items: center;
    justify-content: space-between;
    min-width: calc(74 * var(--u));
    padding: 0 calc(14 * var(--u));
    border-radius: 999px;
    background: linear-gradient(0deg, rgba(8, 12, 22, 0.42), rgba(8, 12, 22, 0.42)), var(--tone);
    font: 400 calc(16 * var(--u)) / 1.5 var(--font-body);
  }
  .rounds b {
    font: 600 calc(18 * var(--u)) / 1.5 var(--font-head);
  }
  p {
    margin: calc(12 * var(--u)) 0 0;
    text-align: center;
    font-size: calc(18 * var(--u));
    color: #cfd6e2;
  }
  .tables {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: calc(48 * var(--u));
    margin-top: calc(18 * var(--u));
    animation: rise 400ms var(--ease) 120ms both;
  }
  .many .tables {
    margin-top: calc(8 * var(--u));
  }
  .table {
    min-width: 0;
  }
  .line {
    display: grid;
    grid-template-columns: minmax(0, 1fr) calc(136 * var(--u)) calc(164 * var(--u)) calc(70 * var(--u)) calc(80 * var(--u)) calc(62 * var(--u));
    align-items: center;
    height: calc(var(--row) * var(--u));
    padding: 0 calc(14 * var(--u));
    border: 0;
    border-top: 1px solid rgba(255, 255, 255, 0.09);
    border-radius: 0;
    text-align: center;
    font: 400 calc(var(--text-size) * var(--u)) / 1.2 var(--font-body);
    color: #d3dae6;
  }
  .line:hover {
    background-color: transparent;
  }
  .names {
    height: calc(32 * var(--u));
    border: 0;
    font-size: calc(14.5 * var(--u));
    color: #aeb7c7;
  }
  .names span {
    white-space: nowrap;
  }
  .names span:first-child {
    text-align: left;
  }
  .other .names span:first-child {
    text-align: right;
  }
  /* The other side is the same row from the other end */
  .other .line {
    direction: rtl;
  }
  .other .line > * {
    direction: ltr;
  }
  .other .name {
    flex-direction: row-reverse;
    padding: 0 0 0 calc(14 * var(--u));
  }
  .name {
    display: flex;
    align-items: center;
    gap: calc(12 * var(--u));
    min-width: 0;
    padding-inline-end: calc(14 * var(--u));
    text-align: left;
    font-family: var(--font-head);
    font-weight: 600;
    color: #fff;
  }
  em {
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    line-height: 1.5;
    font-style: normal;
  }
  .name i {
    flex: none;
    font: 600 calc(14.5 * var(--u)) / 1 var(--font-head);
    color: #ffd76a;
  }
  small {
    flex: none;
    font: 400 calc(14 * var(--u)) / 1 var(--font-body);
    color: #98a2b3;
  }
  .arms {
    display: flex;
    justify-content: center;
    gap: calc(8 * var(--u));
    color: #e6edf7;
  }
  .strong {
    font-family: var(--font-head);
    font-weight: 600;
    color: #fff;
  }
  .me {
    border-radius: calc(12 * var(--u));
    border-color: transparent;
    background: linear-gradient(180deg, rgba(255, 255, 255, 0.15), rgba(255, 255, 255, 0.08));
  }
  .me:hover {
    background: linear-gradient(180deg, rgba(255, 255, 255, 0.15), rgba(255, 255, 255, 0.08));
  }
  .gone {
    opacity: 0.55;
  }
  .grow {
    flex: 1;
  }
  .awards {
    display: grid;
    grid-auto-flow: column;
    grid-auto-columns: 1fr;
    gap: calc(12 * var(--u));
    margin-bottom: calc(24 * var(--u));
    animation: rise 400ms var(--ease) 200ms both;
  }
  .awards div {
    display: grid;
    grid-template-columns: minmax(0, 1fr) auto;
    align-items: center;
    column-gap: calc(12 * var(--u));
    min-width: 0;
    padding: calc(14 * var(--u)) calc(20 * var(--u));
    border-radius: calc(16 * var(--u));
    background: var(--glass-card);
    font: 400 calc(16 * var(--u)) / 1.5 var(--font-body);
    color: #cfd6e2;
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.07), inset 0 calc(1 * var(--u)) 0 rgba(255, 255, 255, 0.1);
  }
  .awards b {
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font: 600 calc(21 * var(--u)) / 1.45 var(--font-head);
    color: var(--tone);
  }
  .awards span {
    grid-area: 1 / 2 / 3 / 3;
  }
  .awards small {
    font: 400 calc(16 * var(--u)) / 1.5 var(--font-body);
    color: #cfd6e2;
  }
  .awards .gold {
    color: #ffd76a;
  }
  .many .awards {
    margin-bottom: calc(12 * var(--u));
  }
  .many .awards div {
    padding: calc(6 * var(--u)) calc(16 * var(--u));
  }
  .many .awards b {
    font-size: calc(17 * var(--u));
  }
  footer,
  .keys {
    display: flex;
    align-items: center;
    gap: calc(30 * var(--u));
    font: 400 calc(18 * var(--u)) / 1.5 var(--font-body);
    color: #cfd6e2;
  }
  footer {
    justify-content: space-between;
    min-height: calc(34 * var(--u));
  }
  footer b {
    font: 600 calc(20 * var(--u)) / 1.5 var(--font-head);
    color: #fff;
  }
  .keys {
    gap: calc(12 * var(--u));
  }
  .keys kbd {
    height: calc(30 * var(--u));
    margin-left: calc(12 * var(--u));
    padding: 0 calc(12 * var(--u));
    font-size: calc(15 * var(--u));
  }
  @keyframes rise {
    from {
      transform: translateY(calc(16 * var(--u)));
      opacity: 0;
    }
  }
</style>
