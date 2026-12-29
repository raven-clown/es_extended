<script>
  import SubtleNumber from "./SubtleNumber.svelte";
  import { ask, read, win } from "../lib/agency.svelte.js";
  import { crew, days, mine, rankName } from "../lib/board.js";
  import { fill, happened, hours, initials, long, num, short, weekday } from "../lib/format.js";
  import { dissolve, glide } from "../lib/motion.js";
  import { more } from "../lib/scroll.js";

  let { config } = $props();

  const L = $derived(config.locale);
  const board = $derived(read.board);
  const setup = $derived(board.setup);
  const now = $derived(win.now);
  const people = $derived(crew(board));
  const each = $derived(config.shifts ? days(board, now) : null);
  const all = $derived((each ?? []).reduce((sum, day) => sum + day.seconds, 0));
  // An hour at least, so a few minutes do not look like a long day
  const top = $derived(Math.max(3600, ...(each ?? []).map((day) => day.seconds)));
  const me = $derived(mine(board));
  const on = $derived(Boolean(me?.since > 0));
  const button = $derived(config.button && setup?.duty && (on ? setup.leaveAnywhere : setup.anywhere));

  let busy = $state(false);
  async function duty() {
    busy = true;
    await ask("duty", { on: !on });
    busy = false;
  }

  const own = $derived.by(() => {
    if (!setup?.duty) return L.you_always;
    if (on) return me.from > 0 ? fill(L.you_since, { time: long(now - me.since, L) }) : L.you_paused;
    return button || !config.points ? L.you_off : L.go_there;
  });
</script>

<div class="grid" class:nochart={!config.shifts} class:nolog={!config.history}>
  <div class="cards">
    <div class="pane card"><small>{L.members}</small>
      {#if board.count !== null}<b><SubtleNumber value={board.count} format={(n) => (setup?.most ? fill(L.members_of, { n: num(n), most: num(setup.most) }) : num(n))} /></b>{:else}<em>{L.failed}</em>{/if}
    </div>
    <div class="pane card"><small>{L.on_duty_now}</small><b><SubtleNumber value={people.length} format={(n) => fill(L.people, { n: num(n) })} /></b></div>
    {#if config.shifts}
      <div class="pane card"><small>{board.all ? L.hours_week : L.own_hours_week}</small>
        {#if each}<b><SubtleNumber value={all} format={(n) => fill(L.hours, { n: hours(n) })} /></b>{:else}<em>{L.failed}</em>{/if}
      </div>
    {/if}
    {#if board.money !== null}
      <div class="pane card money"><span><small>{L.account}</small><b class:much={Math.abs(board.money) >= 1e9}>{config.currency}<SubtleNumber value={board.money} format={num} /></b></span><button type="button" class="act small" onclick={() => ask("bank")}><span>{L.open_bank}</span></button></div>
    {/if}
  </div>

  {#if config.shifts}
    <section class="pane chart">
      <h2 class="title">{L.hours_day}<span>{board.all ? L.of_everybody : L.of_you}</span></h2>
      {#if each}
        <div class="bars">
          {#each each as day, i (i)}
            <div class="bar" class:today={i === each.length - 1}>
              <span class="room"><span class="lift" style:transform="translateY({((1 - day.seconds / top) * 100).toFixed(2)}%)"><b><SubtleNumber value={day.seconds} format={hours} /></b><i></i></span></span>
              <small>{i === each.length - 1 ? L.today : weekday(day.from, day.to, L)}</small>
            </div>
          {/each}
        </div>
      {:else}<p class="none">{L.failed}</p>{/if}
    </section>
  {/if}

  {#if config.history}
    <section class="pane latest">
      <h2 class="title">{L.latest}</h2>
      <div class="lines" use:more>
        {#each board.latest ?? [] as line (line.id)}
          {@const text = happened(line, (grade) => rankName(board, grade), L, config.currency)}
          <div class="did" in:dissolve animate:glide><span>{short(line.at, now, L)}</span><b>{text.who}</b><p>{text.what}</p></div>
        {:else}
          <p class="none">{board.latest ? L.nothing_yet : L.failed}</p>
        {/each}
      </div>
    </section>
  {/if}

  <section class="pane crew">
    <h2 class="title">{L.on_duty}<span>{L.by_time}</span></h2>
    <div class="lines" use:more>
      {#each people as row (row.n)}
        <div class="who" in:dissolve animate:glide={{ on: people.length < 60 }}>
          <span class="tile">{initials(row.name)}</span>
          <span class="name"><b>{row.name}</b><small>{rankName(board, row.grade)}</small></span>
          <span class="time">{long(now - row.since, L)}</span>
        </div>
      {:else}
        <p class="none" in:dissolve>{L.nobody_on_duty}</p>
      {/each}
    </div>
    <footer>
      <span>{own}</span>
      {#if button}<button type="button" class="act" class:go={!on} disabled={busy} onclick={duty}><span>{on ? L.go_off : L.go_on}</span></button>{/if}
    </footer>
  </section>
</div>

<style>
  .grid {
    height: 100%;
    display: grid;
    grid-template: auto calc(330 * var(--u)) 1fr / calc(686 * var(--u)) 1fr;
    grid-template-areas: "cards cards" "chart crew" "latest crew";
    gap: calc(14 * var(--u));
  }
  .grid.nolog {
    grid-template-areas: "cards cards" "chart crew" "chart crew";
  }
  .grid.nochart {
    grid-template-areas: "cards cards" "latest crew" "latest crew";
  }
  .grid.nolog.nochart {
    grid-template-areas: "cards cards" "crew crew" "crew crew";
  }
  .cards {
    grid-area: cards;
    display: flex;
    gap: calc(10 * var(--u));
  }
  .card {
    flex: 1 1 0;
    min-width: 0;
    height: calc(88 * var(--u));
    padding: calc(12 * var(--u)) calc(20 * var(--u));
  }
  .card small,
  .who small {
    display: block;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
  }
  .card small {
    font-size: calc(15 * var(--u));
    line-height: 1.6;
    color: var(--text-2);
  }
  .card b {
    display: block;
    font: 600 calc(28 * var(--u)) / 1.4 var(--font-head);
    white-space: nowrap;
  }
  .card em {
    font-style: normal;
    font-size: calc(15 * var(--u));
    line-height: 2.4;
    color: var(--muted);
  }
  .money {
    flex-grow: 1.15;
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: calc(12 * var(--u));
  }
  .money > span {
    min-width: 0;
  }
  .money b {
    overflow: hidden;
    text-overflow: ellipsis;
  }
  .money .much {
    font-size: calc(21 * var(--u));
    line-height: 1.87;
  }
  .money .act {
    flex: none;
    max-width: 46%;
  }
  section {
    position: relative;
    min-height: 0;
    display: flex;
    flex-direction: column;
    padding: calc(18 * var(--u)) calc(22 * var(--u));
  }
  .chart {
    grid-area: chart;
  }
  .bars {
    flex: 1;
    min-height: 0;
    display: flex;
  }
  .bar {
    flex: 1;
    display: flex;
    flex-direction: column;
    align-items: center;
  }
  .room {
    flex: 1;
    min-height: 0;
    width: 100%;
    padding-top: calc(28 * var(--u));
    overflow: hidden;
    box-shadow: 0 1px 0 rgba(255, 255, 255, 0.12);
  }
  /* The bar goes down into the line, so its corners keep their shape */
  .lift {
    position: relative;
    display: block;
    width: calc(38 * var(--u));
    height: 100%;
    margin: 0 auto;
    transition: transform var(--dur) var(--ease);
  }
  .lift b {
    position: absolute;
    left: 50%;
    bottom: 100%;
    transform: translateX(-50%);
    font: 600 calc(15.5 * var(--u)) / 1.7 var(--font-head);
  }
  .lift i {
    display: block;
    height: 100%;
    border-radius: calc(10 * var(--u)) calc(10 * var(--u)) 0 0;
    background: var(--bar);
  }
  .today .lift i {
    background: var(--accent);
  }
  .bar small {
    margin-top: calc(10 * var(--u));
    font-size: calc(14.5 * var(--u));
    line-height: 1.5;
    color: var(--muted);
  }
  .today small {
    color: var(--text);
  }
  .latest {
    grid-area: latest;
    padding-bottom: 0;
  }
  .did {
    display: grid;
    grid-template-columns: calc(66 * var(--u)) calc(150 * var(--u)) 1fr;
    align-items: center;
    column-gap: calc(12 * var(--u));
    height: calc(48 * var(--u));
    border-top: 1px solid var(--line);
    font-size: calc(16 * var(--u));
    line-height: 1.5;
    color: var(--text-2);
  }
  .did > * {
    margin: 0;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
  }
  .did span {
    color: var(--muted);
  }
  .did b {
    font: 600 calc(16 * var(--u)) / 1.6 var(--font-head);
    color: var(--text);
  }
  .crew {
    grid-area: crew;
  }
  .who {
    display: flex;
    align-items: center;
    gap: calc(14 * var(--u));
    height: calc(72 * var(--u));
    margin-bottom: calc(6 * var(--u));
    padding: 0 calc(16 * var(--u));
    border-radius: calc(14 * var(--u));
    background: var(--glass-card);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.07), inset 0 calc(1 * var(--u)) 0 rgba(255, 255, 255, 0.1);
  }
  .name {
    flex: 1;
    min-width: 0;
  }
  .who b {
    display: block;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font: 600 calc(16.5 * var(--u)) / 1.5 var(--font-head);
  }
  .who small {
    font-size: calc(14 * var(--u));
    line-height: 1.5;
    color: var(--muted);
  }
  .time {
    flex: none;
    font-size: calc(16 * var(--u));
    color: var(--text-2);
  }
  footer {
    flex: none;
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: calc(16 * var(--u));
    height: calc(64 * var(--u));
    margin-bottom: calc(-4 * var(--u));
    padding-top: calc(14 * var(--u));
    border-top: 1px solid var(--line);
    font-size: calc(16 * var(--u));
    color: var(--text-2);
  }
  p {
    margin: 0;
  }
</style>
