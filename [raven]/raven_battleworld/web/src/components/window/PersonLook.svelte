<script>
  import Segmented from "../Segmented.svelte";
  import { arenaOf, book, nameOf } from "../../lib/books.svelte.js";
  import { LINES, axis, corner, day, kdaOf, mean, part, reach } from "../../lib/stats.js";
  import { fill, num } from "../../lib/text.js";

  let { data, name, L, onperson, onmatch } = $props();

  const [matches, wins, , kills, deaths, assists, revives, revived, damage, rounds, first, , mvps] = $derived(data.sum);
  const numbers = $derived([
    [L.kda, kdaOf({ kills, deaths, assists }), fill(L.kills_line, num(kills), num(deaths), num(assists))], [L.win_rate, `${part(wins, matches)}%`, fill(L.of_matches, num(matches))], [L.first_kills, num(first), fill(L.of_rounds, num(rounds))],
    [L.got_up, num(revives), fill(L.was_up, num(revived))], [L.all_damage, num(damage), fill(L.in_rounds, num(rounds))], [L.col_mvp, num(mvps), fill(L.out_of_matches, num(matches))],
  ]);

  const FAR = 122;
  // Corners in the order of the averages the server sends, and where their text stands around the middle
  const CORNERS = [["avg_kills", 0, -152], ["avg_damage", 124, -72], ["avg_assists", 124, 70], ["avg_revives", 0, 156], ["avg_survived", -124, 70], ["avg_first", -124, -72]];
  const shown = (value, i) => (i >= 4 ? `${Math.round(value * 100)}%` : i === 1 ? num(value) : value.toFixed(2));
  const parts = $derived(reach(data.averages, data.all));
  const shape = (list) => list.map((value, i) => corner(i, FAR * value).map((n) => n.toFixed(1)).join(",")).join(" ");
  const ring = (value) => shape(Array(6).fill(value));
  const middle = $derived(data.all.map((value) => (value > 0 ? 0.5 : 0)));

  let kind = $state("kda");
  let over = $state(null);
  // The oldest one is on the left
  const line = $derived([...data.line].reverse());
  const values = $derived(line.map(LINES[kind]));
  const steps = $derived(axis(Math.max(0, ...values)));
  const top = $derived(steps.at(-1));
  const usual = $derived(mean(values));
  const W = 825;
  const H = 260;
  const x = (i) => (line.length > 1 ? 16 + (i / (line.length - 1)) * (W - 36) : W / 2);
  const y = (value) => H - (value / top) * H;
  const path = $derived(values.map((value, i) => `${x(i).toFixed(1)},${y(value).toFixed(1)}`).join(" "));
  const text = (value) => (kind === "kda" ? value.toFixed(2) : num(value));
  const point = $derived(over !== null && line[over] ? line[over] : null);
  // Kept while the note fades
  let last = $state.raw(null);
  $effect(() => {
    if (point) last = { point, value: values[over], x: x(over), y: y(values[over]) };
  });
  const foes = $derived(data.foes);
</script>

<div class="look">
  <div class="numbers">{#each numbers as [label, value, under] (label)}<div><span>{label}</span><strong>{value}</strong><small>{under}</small></div>{/each}</div>

  <div class="charts">
    <div class="web">
      <h3>{L.per_round}</h3>
      <svg viewBox="-260 -200 520 400" aria-hidden="true">
        {#each [1, 0.75, 0.25] as value (value)}<polygon class="ring" points={ring(value)} />{/each}
        {#each { length: 6 } as _, i (i)}{@const [cx, cy] = corner(i, FAR)}<line class="ring" x2={cx} y2={cy} />{/each}
        <polygon class="usual" points={shape(middle)} />
        <polygon class="own" points={shape(parts)} />
        {#each parts as value, i (i)}{@const [cx, cy] = corner(i, FAR * value)}<circle {cx} {cy} r="4.500" />{/each}
        {#each CORNERS as [key, cx, cy], i (key)}
          <text x={cx} y={cy} text-anchor={cx === 0 ? "middle" : cx > 0 ? "start" : "end"}><tspan class="what" x={cx}>{L[key]}</tspan><tspan class="value" x={cx} dy="22">{shown(data.averages[i], i)}</tspan><tspan class="other" dx="7">{shown(data.all[i], i)}</tspan></text>
        {/each}
      </svg>
      <div class="legend"><i></i><span class="cut">{name}</span><i class="dash"></i><span>{fill(L.average_of, num(data.people))}</span></div>
    </div>

    <div class="line">
      <div class="top"><h3>{line.length > 0 ? fill(L.last_matches, line.length) : L.lens_matches}</h3><Segmented items={Object.keys(LINES).map((entry) => ({ name: entry, label: L[{ kda: "kda", kills: "table_kills", deaths: "table_deaths", damage: "table_damage" }[entry]] }))} value={kind} onchange={(value) => (kind = value)} /></div>
      {#if line.length > 0}
        <div class="plot">
          <svg viewBox="-34 -8 {W + 34} {H + 66}">
            {#each steps as step (step)}<line class="grid" x2={W} y1={y(step)} y2={y(step)} /><text class="axis" x="-12" y={y(step) + 5} text-anchor="end">{num(step)}</text>{/each}
            {#if line.length > 1}<polygon class="area" points="{x(0)},{H} {path} {x(line.length - 1)},{H}" /><polyline points={path} />{/if}
            <line class="average" x2={W} y1={y(usual)} y2={y(usual)} />
            {#each line as row, i (row.code)}
              <circle cx={x(i)} cy={y(values[i])} r={over === i ? 6 : 4} />
              <text class="end" class:won={row.won === 1} x={x(i)} y={H + 28} text-anchor="middle">{[L.draw_letter, L.won_letter, L.lost_letter][row.won]}</text>
              <!-- svelte-ignore a11y_no_static_element_interactions, a11y_click_events_have_key_events -->
              <rect class:opens={onmatch} x={x(i) - (W - 36) / Math.max(1, line.length - 1) / 2} y="-8" width={(W - 36) / Math.max(1, line.length - 1)} height={H + 44} onpointerenter={() => (over = i)} onpointerleave={() => (over = null)} onclick={() => onmatch?.(row.code)} />
            {/each}
            <text class="axis" x={x(0)} y={H + 54}>{day(line[0].ended, L)}</text>
            {#if line.length > 1}<text class="axis" x={x(line.length - 1)} y={H + 54} text-anchor="end">{day(line.at(-1).ended, L)}</text>
              <text class="axis" x={W / 2} y={H + 54} text-anchor="middle">{fill(L.own_average, text(usual))}</text><line class="average" x1={W / 2 - 84} x2={W / 2 - 62} y1={H + 49} y2={H + 49} />{/if}
          </svg>
          {#if last}
            <div class="note" class:on={point} class:left={last.x > W * 0.5} style="left:{((last.x + 34) / (W + 34)) * 100}%;top:{((last.y + 8) / (H + 66)) * 100}%">
              <b>{L[{ kda: "kda", kills: "table_kills", deaths: "table_deaths", damage: "table_damage" }[kind]]} {text(last.value)}</b><span>{fill([L.note_draw, L.note_won, L.note_lost][last.point.won], last.point.scoreA, last.point.scoreB, last.point.code)}</span>
            </div>
          {/if}
        </div>
      {:else}<p class="nothing">{L.no_matches_yet}</p>{/if}
    </div>
  </div>

  <div class="foes">
    {#each [[L.killed_most, foes.killed], [L.killed_by, foes.by]] as [label, foe] (label)}
      <div><span><small>{label}</small>{#if foe}<button type="button" disabled={!book.others} onclick={() => onperson({ number: foe[0], name: foe[1] })}>{foe[1]}</button>{:else}<b>{L.nobody}</b>{/if}</span>{#if foe}<em>{fill(L.times, num(foe[2]))}</em>{/if}</div>
    {/each}
    <div><span><small>{L.best_round}</small><b>{foes.round ? fill(foes.round[0] === 1 ? L.kill_in_round : L.kills_in_round, foes.round[0]) : L.nobody}</b></span>{#if foes.round}<em>{arenaOf(foes.round[1])}, {day(foes.round[2], L)}</em>{/if}</div>
    <div><span><small>{L.dies_to}</small><b>{foes.weapon ? nameOf(foes.weapon[0]) : L.nobody}</b></span>{#if foes.weapon}<em>{fill(L.times, num(foes.weapon[1]))}</em>{/if}</div>
  </div>
</div>

<style>
  .look {
    display: flex;
    flex-direction: column;
    height: 100%;
  }
  .numbers {
    flex: none;
    display: grid;
    grid-template-columns: minmax(0, 1.2fr) repeat(5, minmax(0, 1fr));
    padding: calc(18 * var(--u)) 0;
    border-bottom: 1px solid var(--line-strong);
  }
  .numbers div {
    display: grid;
    min-width: 0;
    padding: 0 calc(8 * var(--u)) 0 calc(22 * var(--u));
    border-left: 1px solid var(--line-strong);
  }
  .numbers div:first-child {
    padding-left: calc(4 * var(--u));
    border: 0;
  }
  .numbers span,
  .numbers small {
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font: 400 calc(15.5 * var(--u)) / 1.5 var(--font-body);
    color: var(--text-2);
  }
  .numbers small {
    color: var(--muted);
  }
  .numbers strong {
    font: 600 calc(28 * var(--u)) / 1.35 var(--font-head);
  }
  .charts {
    flex: 1;
    min-height: 0;
    display: grid;
    grid-template-columns: calc(500 * var(--u)) minmax(0, 1fr);
    gap: calc(30 * var(--u));
    padding-top: calc(14 * var(--u));
  }
  h3 {
    margin: 0;
    font: 600 calc(16 * var(--u)) / calc(42 * var(--u)) var(--font-head);
    color: var(--text-2);
  }
  .web {
    position: relative;
    padding-left: calc(4 * var(--u));
  }
  .web svg {
    display: block;
    width: calc(500 * var(--u));
    height: calc(385 * var(--u));
    margin-top: calc(-16 * var(--u));
  }
  .ring,
  .grid {
    fill: none;
    stroke: rgba(255, 255, 255, 0.09);
  }
  .usual,
  .average {
    fill: none;
    stroke: rgba(255, 255, 255, 0.62);
    stroke-width: 1.5;
    stroke-dasharray: 6 6;
  }
  .own,
  polyline {
    fill: rgba(var(--accent-rgb), 0.26);
    stroke: var(--accent);
    stroke-width: 2.4;
    stroke-linejoin: round;
  }
  polyline {
    fill: none;
  }
  .area {
    fill: rgba(var(--accent-rgb), 0.13);
  }
  circle {
    fill: var(--accent);
    stroke: #11151f;
    stroke-width: 2;
  }
  text {
    fill: var(--text-2);
    font: 400 15px var(--font-body);
  }
  .value {
    fill: #fff;
    font: 600 19px var(--font-head);
  }
  .other {
    fill: var(--muted);
    font-size: 14.5px;
  }
  .legend {
    display: flex;
    align-items: center;
    justify-content: center;
    gap: calc(10 * var(--u));
    margin: 0;
    font: 400 calc(15 * var(--u)) / 1.5 var(--font-body);
    color: var(--text-2);
  }
  .legend {
    margin-top: calc(-6 * var(--u));
  }
  .legend i {
    flex: none;
    width: calc(22 * var(--u));
    height: calc(3 * var(--u));
    border-radius: calc(2 * var(--u));
    background: var(--accent);
  }
  .legend .dash {
    flex: none;
    width: calc(22 * var(--u));
    height: 0;
    border-top: calc(1.6 * var(--u)) dashed rgba(255, 255, 255, 0.62);
    border-radius: 0;
    background: none;
  }
  .cut {
    max-width: calc(180 * var(--u));
    margin-right: calc(12 * var(--u));
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
  }
  .top {
    display: flex;
    align-items: center;
    justify-content: space-between;
    height: calc(42 * var(--u));
    margin-bottom: calc(16 * var(--u));
  }
  .plot {
    position: relative;
  }
  .plot svg {
    display: block;
    width: 100%;
  }
  .axis {
    fill: var(--muted);
    font-size: 14.5px;
  }
  .end {
    fill: var(--muted);
    font: 600 14px var(--font-head);
  }
  .end.won {
    fill: var(--ok);
  }
  rect {
    fill: transparent;
  }
  .opens {
    cursor: pointer;
  }
  .note {
    position: absolute;
    display: grid;
    padding: calc(9 * var(--u)) calc(15 * var(--u));
    border-radius: calc(14 * var(--u));
    background: radial-gradient(calc(220 * var(--u)) calc(140 * var(--u)) at 6% 0, var(--wash), transparent 72%), var(--surface-1);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--edge), 0 0 0 calc(3 * var(--u)) var(--frame-ring), 0 calc(16 * var(--u)) calc(40 * var(--u)) calc(-12 * var(--u)) rgba(0, 0, 0, 0.75);
    white-space: nowrap;
    opacity: 0;
    transform: translate(calc(16 * var(--u)), -10%);
    pointer-events: none;
    transition: opacity 150ms var(--ease);
  }
  .note.left {
    transform: translate(calc(-100% - 16 * var(--u)), -10%);
  }
  .note.on {
    opacity: 1;
  }
  .note b {
    font: 600 calc(16.5 * var(--u)) / 1.5 var(--font-head);
  }
  .note span {
    font: 400 calc(14.5 * var(--u)) / 1.5 var(--font-body);
    color: var(--text-2);
  }
  .nothing {
    margin: calc(120 * var(--u)) 0 0;
    text-align: center;
    font: 400 calc(16 * var(--u)) / 1.5 var(--font-body);
    color: var(--muted);
  }
  .foes {
    flex: none;
    display: grid;
    grid-template-columns: repeat(4, minmax(0, 1fr));
    padding-top: calc(14 * var(--u));
    border-top: 1px solid var(--line-strong);
  }
  .foes div {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: calc(12 * var(--u));
    min-width: 0;
    height: calc(56 * var(--u));
    padding: 0 calc(22 * var(--u));
    border-left: 1px solid var(--line-strong);
  }
  .foes div:first-child {
    padding-left: calc(4 * var(--u));
    border: 0;
  }
  .foes span {
    display: grid;
    min-width: 0;
  }
  .foes small {
    font: 400 calc(15 * var(--u)) / 1.5 var(--font-body);
    color: var(--text-2);
  }
  .foes b,
  .foes button {
    overflow: hidden;
    padding: 0;
    border: 0;
    border-radius: calc(4 * var(--u));
    background: none;
    color: var(--text);
    text-align: left;
    text-overflow: ellipsis;
    white-space: nowrap;
    font: 600 calc(17.5 * var(--u)) / 1.5 var(--font-head);
  }
  .foes button:not(:disabled) {
    cursor: pointer;
    transition: color var(--dur-fast) var(--ease);
  }
  .foes button:hover:not(:disabled) {
    color: var(--accent);
  }
  em {
    flex: none;
    font: 400 calc(15.5 * var(--u)) / 1.5 var(--font-body);
    color: var(--text-2);
  }
</style>
