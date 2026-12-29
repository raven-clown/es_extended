<script>
  import { untrack } from "svelte";
  import Ask from "./Ask.svelte";
  import Member from "./Member.svelte";
  import Pick from "./Pick.svelte";
  import Sign from "./Sign.svelte";
  import { loadMembers, read, win } from "../lib/agency.svelte.js";
  import { may, members, rankName, week } from "../lib/board.js";
  import { clock, when } from "../lib/format.js";
  import { dissolve, glide } from "../lib/motion.js";
  import { more } from "../lib/scroll.js";

  let { config, shown, onsure } = $props();

  // Rows that are built at once, and more of them near the end of the list
  const PART = 40;
  const MOVE = 60;

  const L = $derived(config.locale);
  const board = $derived(read.board);
  const sees = $derived(config.shifts && may(board, "hours"));
  // Not while the phone is not running
  const phone = $derived(config.phone && board.phone);
  let search = $state("");
  let sort = $state("rank");
  let part = $state(PART);
  let failed = $state(false);
  let list;

  const found = $derived(members(board, { search, sort }, win.now));
  const rows = $derived(found.slice(0, part));
  const picked = $derived(board.rows.get(win.picked) ?? board.rows.get(board.me?.n) ?? null);

  let loading = false;
  async function load() {
    if (loading) return;
    loading = true;
    // The window may have been closed and opened again meanwhile, that answer does not count
    do failed = !(await loadMembers());
    while (shown && !failed && read.board.stale);
    loading = false;
  }

  // Again with every opening, and when somebody came who is not known yet
  $effect(() => {
    void win.turn;
    if (shown && board.stale) untrack(load);
  });

  $effect(() => {
    void [search, sort];
    part = PART;
    list?.scrollTo(0, 0);
  });

  function scrolled() {
    if (part < found.length && list.scrollHeight - list.clientHeight - list.scrollTop < 800) part += PART;
  }

  const sorts = $derived([{ value: "rank", label: L.sort_rank }, { value: "name", label: L.sort_name }, ...(sees ? [{ value: "hours", label: L.sort_hours }] : []), ...(config.shifts ? [{ value: "last", label: L.sort_last }] : [])]);
  const last = (row) => (row.since > 0 ? L.state_on : !config.shifts ? "" : row.last > 0 ? when(row.last, win.now, L) : L.never);
</script>

<div class="grid">
  <div class="table" style="--cols:1.25fr 1.15fr{phone ? ' .85fr' : ''}{sees ? ' .75fr' : ''} 1fr">
    <div class="tools">
      <label class="find"><Sign name="find" size={20} /><input class="field" type="text" maxlength="40" placeholder={phone ? L.search : L.search_name} bind:value={search} /></label>
      <div class="sort"><Pick end value={sort} items={sorts} onpick={(value) => (sort = value)} /></div>
      {#if config.invite && may(board, "invite")}<Ask {config} />{/if}
    </div>
    <div class="names">
      <span>{L.col_name}</span><span>{L.col_rank}</span>{#if phone}<span>{L.col_phone}</span>{/if}{#if sees}<span class="end">{L.col_week}</span>{/if}<span class="end">{config.shifts ? L.col_last : ""}</span>
    </div>
    <div class="lines" bind:this={list} onscroll={scrolled} use:more>
      {#if board.listed}
        {#each rows as row (row.n)}
          {@const seconds = sees ? week(board, row, win.now) : null}
          <button type="button" class="line" class:picked={picked?.n === row.n} onclick={() => (win.picked = row.n)} in:dissolve animate:glide={{ on: rows.length <= MOVE }}>
            <b>{row.name}</b><span>{rankName(board, row.grade)}</span>
            {#if phone}<span>{row.phone ?? ""}</span>{/if}
            {#if sees}<span class="end hours">{seconds === null ? "" : clock(seconds, L)}</span>{/if}
            <span class="end last" class:on={row.since > 0}>{last(row)}</span>
          </button>
        {:else}
          <p class="none" in:dissolve>{L.nobody_found}</p>
        {/each}
      {:else if failed}
        <p class="none" in:dissolve>{L.failed}</p>
      {:else if shown}
        <div class="ghosts">{#each { length: 9 } as _, i (i)}<i></i>{/each}</div>
      {/if}
    </div>
  </div>
  <Member {config} row={picked} {shown} {onsure} />
</div>

<style>
  .grid {
    height: 100%;
    display: grid;
    grid-template-columns: 1fr calc(400 * var(--u));
    gap: calc(20 * var(--u));
  }
  .table {
    min-width: 0;
    min-height: 0;
    display: flex;
    flex-direction: column;
  }
  .tools {
    flex: none;
    display: flex;
    gap: calc(10 * var(--u));
  }
  .find {
    position: relative;
    flex: 1;
    min-width: 0;
    color: var(--muted);
  }
  .find > :global(svg) {
    position: absolute;
    top: calc(13 * var(--u));
    left: calc(18 * var(--u));
    pointer-events: none;
  }
  .find .field {
    padding-left: calc(48 * var(--u));
  }
  .sort {
    flex: none;
    width: calc(176 * var(--u));
  }
  .line {
    cursor: pointer;
    transition: background-color var(--dur-fast) var(--ease), box-shadow var(--dur-fast) var(--ease);
  }
  .line:hover {
    background-color: rgba(255, 255, 255, 0.075);
  }
  .line.picked {
    background-color: rgba(var(--accent-rgb), 0.24);
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--accent);
  }
  .hours {
    color: var(--text);
  }
  .last {
    color: var(--muted);
    transition: color var(--dur) var(--ease);
  }
  .last.on {
    color: var(--ok);
  }
  p {
    margin: 0;
  }
</style>
