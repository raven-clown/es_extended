<script>
  import { ask, read, win } from "../lib/agency.svelte.js";
  import { below, may, ranks } from "../lib/board.js";
  import { date, fill, initials, long, when } from "../lib/format.js";
  import { dissolve } from "../lib/motion.js";
  import { more } from "../lib/scroll.js";

  // The right side of the members: one of them, their rank and what can be done
  let { config, row, shown, onsure } = $props();

  const L = $derived(config.locale);
  const board = $derived(read.board);
  const own = $derived(row !== null && row.n === board.me?.n);
  const lower = $derived(row !== null && below(board, row));
  const promotes = $derived(config.rank && lower && may(board, "rank"));
  const kicks = $derived(config.kick && lower && may(board, "kick"));
  const steps = $derived(row ? ranks(board, row) : []);

  // The rank that was clicked, only good for who it was clicked for and the rank they had
  let wish = $state.raw(null);
  const wanted = $derived(promotes && wish?.n === row.n && wish.from === row.grade ? wish.grade : null);
  const at = $derived(steps.findIndex((step) => step.grade === (wanted ?? row?.grade)));
  const target = $derived(steps[at]);
  let busy = $state(false);

  // { [n] = what the server knows about them } so somebody who was looked at before is there at once
  let known = $state.raw(new Map());
  const about = $derived(row ? known.get(row.n) : undefined);
  let asked = false;

  async function load(n) {
    const turn = win.turn;
    const answer = await ask("member", { n });
    if (turn === win.turn) known = new Map(known).set(n, { ...(answer ?? {}), at: win.now, from: read.board.rows.get(n)?.from ?? 0 });
  }

  $effect(() => {
    void win.turn;
    known = new Map();
  });

  $effect(() => {
    // Again when their rank or their time on duty changed
    void [win.turn, row?.grade, row?.from];
    const n = row?.n;
    if (!shown || n === undefined) return undefined;
    // Whoever is only passed on the way to somebody else is not asked for
    const timer = setTimeout(() => load(n), asked ? 160 : 0);
    asked = true;
    return () => clearTimeout(timer);
  });

  // Goes on while they are on duty
  const running = (seconds) => (typeof seconds === "number" ? long(seconds + (about.from > 0 && about.from === row.from ? Math.max(0, win.now - about.at) : 0), L) : "");

  async function change() {
    busy = true;
    await ask("rank", { n: row.n, grade: wanted });
    busy = false;
  }

  function side(step) {
    if (step.now) return own ? L.rank_yours : L.rank_now;
    if (step.over === 0) return L.rank_yours;
    if (step.over > 0) return L.rank_above;
    if (step.grade === wanted) return fill(step.steps > 0 ? L.rank_up : L.rank_down, { n: Math.abs(step.steps) });
    return "";
  }
</script>

<aside class="pane">
  {#if row}
    <div class="head">
      <span class="tile">{initials(row.name)}</span>
      <div><b>{row.name}</b><small>{about?.joined ? fill(L.joined_on, { date: date(about.joined, win.now, L) }) : ""}</small></div>
    </div>
    <h3>{L.ranks}</h3>
    <div class="ranks" use:more>
      <div class="steps" style:height="calc({steps.length * 44} * var(--u))">
        <i class="mark" class:wish={wanted !== null} style:transform="translateY(calc({at * 44} * var(--u)))"></i>
        {#each steps as step (step.grade)}
          <button type="button" class:chosen={step === target} class:off={!step.now && step.over >= 0} disabled={!promotes || step.over >= 0} onclick={() => (wish = { n: row.n, from: row.grade, grade: step.now ? null : step.grade })}>
            <span>{step.label}</span><em class:wish={step.grade === wanted}>{side(step)}</em>
          </button>
        {/each}
      </div>
    </div>
    <dl>
      {#if config.shifts && (own || may(board, "hours"))}
        <div><dt>{L.month}</dt><dd>{running(about?.month)}</dd></div>
        <div><dt>{L.total}</dt><dd>{running(about?.total)}</dd></div>
      {/if}
      {#if about?.rank}<div in:dissolve><dt>{L.last_rank}</dt><dd>{when(about.rank, win.now, L)}</dd></div>{/if}
    </dl>
    <div class="doing">
      {#if promotes}
        <button type="button" class="act wide" class:go={wanted !== null} disabled={wanted === null || busy} onclick={change}><span>{wanted === null ? L.choose_rank : fill(target.steps > 0 ? L.promote : L.demote, { rank: target.label })}</span></button>
      {/if}
      {#if kicks}<button type="button" class="act bad" class:wide={!promotes} disabled={busy} onclick={() => onsure({ kind: "kick", row })}><span>{L.kick}</span></button>{/if}
      {#if own && config.quit}<button type="button" class="act bad wide" onclick={() => onsure({ kind: "quit", row })}><span>{L.quit}</span></button>{/if}
    </div>
  {:else}
    <p class="none">{board.listed ? L.pick_member : ""}</p>
  {/if}
</aside>

<style>
  aside {
    position: relative;
    min-height: 0;
    display: flex;
    flex-direction: column;
    padding: calc(24 * var(--u));
  }
  .head {
    flex: none;
    display: flex;
    align-items: center;
    gap: calc(16 * var(--u));
    height: calc(60 * var(--u));
  }
  .head .tile {
    width: calc(60 * var(--u));
    height: calc(60 * var(--u));
    font-size: calc(21 * var(--u));
  }
  .head div {
    min-width: 0;
  }
  .head b,
  .head small {
    display: block;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
  }
  .head b {
    font: 600 calc(21 * var(--u)) / 1.5 var(--font-head);
  }
  .head small {
    min-height: calc(24 * var(--u));
    font-size: calc(15.5 * var(--u));
    line-height: 1.55;
    color: var(--text-2);
  }
  h3 {
    flex: none;
    margin: calc(18 * var(--u)) 0 calc(6 * var(--u));
    font: 400 calc(15 * var(--u)) / 1.6 var(--font-body);
    color: var(--muted);
  }
  .ranks {
    flex: 0 1 auto;
    min-height: calc(132 * var(--u));
    margin: 0 calc(-2 * var(--u));
    overflow-y: auto;
  }
  .steps {
    position: relative;
  }
  .mark {
    position: absolute;
    inset: calc(1 * var(--u)) calc(2 * var(--u)) auto;
    height: calc(42 * var(--u));
    border-radius: 999px;
    background: linear-gradient(180deg, #232a3a, #141925);
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) rgba(var(--accent-rgb), 0.5);
    overflow: hidden;
    transition: transform var(--dur) var(--ease);
  }
  .mark::after {
    content: "";
    position: absolute;
    inset: 0;
    border-radius: inherit;
    background: linear-gradient(180deg, rgba(var(--accent-rgb), 0.26), rgba(var(--accent-rgb), 0.5));
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--accent);
    opacity: 0;
    transition: opacity var(--dur) var(--ease);
  }
  .mark.wish::after {
    opacity: 1;
  }
  .steps button {
    position: relative;
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: calc(14 * var(--u));
    width: 100%;
    height: calc(44 * var(--u));
    padding: 0 calc(18 * var(--u));
    border: 0;
    border-radius: 999px;
    background: none;
    color: var(--text-2);
    font: 400 calc(16 * var(--u)) / 1.6 var(--font-body);
    text-align: left;
    cursor: pointer;
    transition: color var(--dur-fast) var(--ease);
  }
  .steps button:disabled {
    cursor: default;
  }
  .steps button:hover:not(:disabled),
  .steps .chosen {
    color: var(--text);
  }
  .steps .off {
    color: #636a7c;
  }
  .steps span {
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
  }
  em {
    flex: none;
    font-style: normal;
    color: var(--muted);
  }
  .off em {
    color: inherit;
  }
  em.wish {
    font: 600 calc(16 * var(--u)) / 1.6 var(--font-head);
    color: var(--lit);
  }
  dl {
    flex: none;
    margin: calc(16 * var(--u)) 0 0;
  }
  dl div {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: calc(12 * var(--u));
    height: calc(46 * var(--u));
    border-top: 1px solid var(--line);
    font-size: calc(15.5 * var(--u));
  }
  dt {
    color: var(--muted);
  }
  dd {
    margin: 0;
    font: 600 calc(16 * var(--u)) / 1.6 var(--font-head);
  }
  .doing {
    flex: none;
    display: flex;
    gap: calc(10 * var(--u));
    margin-top: auto;
    padding-top: calc(16 * var(--u));
  }
  .wide {
    flex: 1;
  }
  .bad {
    flex-shrink: 0;
  }
  p {
    margin: 0;
  }
</style>
