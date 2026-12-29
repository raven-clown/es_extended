<script>
  import { untrack } from "svelte";
  import SubtleNumber from "../SubtleNumber.svelte";
  import Pick from "./Pick.svelte";
  import { bill, brief, listOf, money, named, placed, remains } from "../../lib/charge.js";
  import { desk, page } from "../../lib/desk.svelte.js";
  import { birth, clock, fill, letters, when } from "../../lib/format.js";
  import { more } from "../../lib/scroll.js";

  let { person, config, me, onchange } = $props();

  const L = $derived(config.locale);
  const about = $derived(person.person);
  const totals = $derived(person.totals);
  const wanted = $derived(listOf(person.wanted));
  const has = (kind) => wanted.some((entry) => entry.kind === kind);

  let rows = $state.raw([]);
  let further = $state(false);
  let loading = false;
  let list;
  let opened = $state(null);
  // The kind that is written right now, 0 for none
  let writing = $state(0);
  // Keeps the button as it is while the form goes away
  let last = $state(1);
  let reason = $state("");
  let days = $state(untrack(() => config.wanted?.usual ?? 1));
  let busy = $state(false);

  $effect(() => {
    rows = person.rows;
    further = person.more;
  });

  async function older() {
    const last = rows.at(-1);
    if (!further || loading || !last || list.scrollHeight - list.clientHeight - list.scrollTop > 400) return;
    loading = true;
    const { key } = person;
    const answer = await page("person", { who: person.who, before: last.id });
    loading = false;
    if (!answer || key !== person.key) return;
    rows = [...rows, ...answer.rows];
    further = answer.more;
  }

  const line = $derived([L[about.sex] ?? about.sex, birth(about.birth, L), about.job, about.phone].filter(Boolean).join(", "));
  const long = (count) => (!count ? L.endless : count === 1 ? L.day : fill(L.days, { n: count }));
  const good = $derived(!busy && [...reason.trim()].length >= (config.wanted?.reason ?? 0));

  function press(kind) {
    if (has(kind)) act("lift", { kind });
    else {
      writing = last = kind;
      reason = "";
    }
  }

  async function act(name, more) {
    if (busy) return;
    busy = true;
    const answer = await page(name, { who: person.who, ...more });
    busy = false;
    if (!answer) return;
    writing = 0;
    onchange();
  }

  const send = () => good && act("warrant", { kind: writing, reason: reason.trim(), days });

  function key(e) {
    if (e.key === "Enter" && e.target.tagName === "INPUT") send();
    if (e.key !== "Escape") return;
    e.stopPropagation();
    writing = 0;
  }

  const focus = (node) => node.focus({ preventScroll: true });

  // 1 is a charge, 2 less time, 3 let out early
  const title = (row) => (row.kind === 1 ? brief(row.charges, config.charges, L) || row.note || L.no_charge : fill(row.kind === 2 ? L.was_shorter : L.was_free, { text: row.note ?? "" }));
  const paid = (row) => {
    const state = bill(row);
    if (state === "part") return fill(L.part, { n: money(row.owed, L) });
    return state === "cash" && row.paid < row.fine ? `${L.cash} ${money(row.paid, L)}` : state ? L[state] : "";
  };
  const detail = (row) => [listOf(row.charges).map((charge) => named(charge, config.charges)).join(", "), placed(row.place, config.prisons), row.kind === 1 ? row.note : ""].filter(Boolean).join(". ");
</script>

<div class="person">
  <div class="head" class:writes={writing}>
    <span class="face">{letters(about.name)}</span>
    <div class="who">
      <h1><span class="cut">{about.name}</span>{#each wanted as entry (entry.kind)}<em class="chip" class:bad={entry.kind === 1}>{entry.kind === 1 ? L.warrant : L.watch}</em>{/each}</h1>
      <div class="stack">
        <div class="text" inert={writing > 0}>
          <p class="cut">{line}</p>
          {#if about.left}<p class="cut inside">{fill(L.now_inside, { time: clock(about.left) })}</p>{/if}
          {#each wanted as entry (entry.kind)}<p class="cut soft">{[entry.reason, entry.by && fill(L.by_on, { name: entry.by, time: when(entry.at, desk.now, L) }), remains(entry.till, desk.now, L)].filter(Boolean).join(", ")}</p>{/each}
        </div>
        <!-- svelte-ignore a11y_no_static_element_interactions -->
        <div class="form" inert={!writing} onkeydown={key}>
          {#if writing}<label class="field"><input use:focus bind:value={reason} maxlength="100" placeholder={L.reason} aria-label={L.reason} /></label>{:else}<span class="field"></span>{/if}
          <div class="days"><Pick end value={days} items={listOf(config.wanted?.days).map((count, i) => ({ value: i + 1, label: long(count) }))} onpick={(value) => (days = value)} /></div>
          <button type="button" class="act go" disabled={!good} onclick={send}>{last === 2 ? L.give_watch : L.give_warrant}</button>
          <button type="button" class="act" onclick={() => (writing = 0)}>{L.cancel}</button>
        </div>
      </div>
    </div>
    {#if me.wanted}
      <div class="acts" inert={writing > 0}>
        <button type="button" class="act" class:go={!has(1)} disabled={busy} onclick={() => press(1)}>{has(1) ? L.end_warrant : L.give_warrant}</button>
        {#if config.wanted?.watch || has(2)}<button type="button" class="act" disabled={busy} onclick={() => press(2)}>{has(2) ? L.end_watch : L.give_watch}</button>{/if}
      </div>
    {/if}
  </div>
  <div class="totals">
    <div><small>{L.sum_times}</small><strong><SubtleNumber value={totals.times} /></strong></div>
    <div><small>{L.sum_jailed}</small><strong><SubtleNumber value={totals.jailed} /></strong></div>
    <div><small>{L.sum_fines}</small><strong><SubtleNumber value={totals.fines} format={(n) => money(n, L)} /></strong></div>
    <div><small>{L.sum_owed}</small><strong class:owed={totals.owed > 0}><SubtleNumber value={totals.owed} format={(n) => money(n, L)} /></strong></div>
  </div>
  <div class="cells titles"><span>{L.col_time}</span><span>{L.col_charges}</span><span class="right">{L.col_fine}</span><span class="right">{L.col_jail}</span><span>{L.col_bill}</span><span>{L.col_who}</span></div>
  <div class="list" bind:this={list} onscroll={older} use:more>
    {#each rows as row (row.id)}
      <article class="t-acc" data-open={opened === row.id}>
        <button type="button" class="cells" aria-expanded={opened === row.id} disabled={!detail(row)} onclick={() => (opened = opened === row.id ? null : row.id)}>
          <span class="cut">{when(row.at, desk.now, L)}</span>
          <b class="cut">{title(row)}</b>
          <span class="right fine">{row.fine ? money(row.fine, L) : ""}</span>
          <span class="right">{row.minutes ? fill(L.minutes, { n: row.minutes }) : ""}</span>
          <span class="cut {bill(row) ?? ''}">{paid(row)}</span>
          <span class="cut">{row.by ?? ""}</span>
        </button>
        <div class="t-acc-panel"><div class="t-acc-panel-inner"><p>{detail(row)}</p></div></div>
      </article>
    {:else}
      <div class="none all"><b>{L.no_records}</b></div>
    {/each}
  </div>
</div>

<style>
  .person {
    display: flex;
    flex-direction: column;
    height: 100%;
  }
  .head {
    position: relative;
    z-index: 2;
    flex: none;
    display: flex;
    align-items: center;
    gap: calc(20 * var(--u));
    height: calc(146 * var(--u));
    padding: 0 calc(24 * var(--u));
    border-radius: calc(18 * var(--u));
    background: var(--glass-panel);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--edge), inset 0 calc(14 * var(--u)) calc(28 * var(--u)) calc(-18 * var(--u)) rgba(0, 0, 0, 0.9);
  }
  .face {
    flex: none;
    display: grid;
    place-items: center;
    width: calc(92 * var(--u));
    height: calc(92 * var(--u));
    border-radius: 50%;
    background: radial-gradient(circle at 50% 0, #1b202c, #05070c 75%);
    font: 600 calc(28 * var(--u)) / 1 var(--font-head);
    color: var(--text);
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) rgba(var(--accent-rgb), 0.75), 0 0 calc(12 * var(--u)) rgba(var(--accent-rgb), 0.22);
  }
  .who {
    flex: 1;
    min-width: 0;
    align-self: stretch;
    padding-top: calc(16 * var(--u));
  }
  h1 {
    display: flex;
    align-items: center;
    gap: calc(9 * var(--u));
    margin: 0;
    font: 600 calc(24 * var(--u)) / 1.45 var(--font-head);
  }
  em {
    font-style: normal;
  }
  p {
    margin: 0;
    font-size: calc(15 * var(--u));
    line-height: calc(24 * var(--u));
  }
  .soft {
    color: var(--muted);
  }
  .inside {
    color: var(--accent);
  }
  .stack {
    position: relative;
  }
  .text,
  .acts {
    transition: opacity 250ms var(--ease);
  }
  .writes .text,
  .writes .acts {
    opacity: 0;
    transition-duration: 150ms;
  }
  .text {
    height: calc(76 * var(--u));
    overflow: hidden;
  }
  .form {
    position: absolute;
    left: 0;
    top: calc(14 * var(--u));
    display: flex;
    gap: calc(8 * var(--u));
    width: calc(798 * var(--u));
    opacity: 0;
    visibility: hidden;
    transform: translateX(calc(14 * var(--u)));
    transition: opacity 150ms var(--ease), transform 250ms var(--ease), visibility 0s 150ms;
  }
  .writes .form {
    opacity: 1;
    visibility: visible;
    transform: none;
    transition: opacity 250ms var(--ease), transform 250ms var(--ease);
  }
  .field {
    flex: 1;
    min-width: 0;
    height: calc(44 * var(--u));
  }
  .field input {
    width: 100%;
    height: 100%;
    padding: 0 calc(14 * var(--u));
    border: 0;
    outline: none;
    background: none;
    color: var(--text);
    font: 500 calc(15.5 * var(--u)) / 1.5 var(--font-body);
  }
  .field input::placeholder {
    color: var(--muted);
  }
  .days {
    width: calc(170 * var(--u));
  }
  .form :global(.act) {
    height: calc(44 * var(--u));
  }
  .acts {
    flex: none;
    display: grid;
    gap: calc(8 * var(--u));
    min-width: calc(150 * var(--u));
  }
  .acts .act {
    height: calc(46 * var(--u));
  }
  .totals {
    flex: none;
    display: grid;
    grid-template-columns: repeat(4, 1fr);
    gap: calc(10 * var(--u));
    margin-top: calc(12 * var(--u));
  }
  .totals > div {
    height: calc(88 * var(--u));
    padding: calc(12 * var(--u)) calc(20 * var(--u));
    border-radius: calc(16 * var(--u));
    background: linear-gradient(180deg, rgba(50, 58, 76, 0.62), rgba(14, 17, 25, 0.8) 62%, rgba(7, 9, 14, 0.9));
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.07), inset 0 calc(1 * var(--u)) 0 rgba(255, 255, 255, 0.1);
  }
  small {
    display: block;
    font-size: calc(15 * var(--u));
    line-height: 1.5;
    color: var(--text-2);
  }
  strong {
    display: block;
    font: 600 calc(26 * var(--u)) / 1.45 var(--font-head);
    transition: color var(--dur) var(--ease);
  }
  .owed {
    color: var(--warn);
  }
  .cells {
    display: grid;
    grid-template-columns: calc(118 * var(--u)) minmax(0, 1fr) calc(98 * var(--u)) calc(74 * var(--u)) calc(134 * var(--u)) calc(116 * var(--u));
    align-items: center;
    column-gap: calc(24 * var(--u));
    width: 100%;
    height: calc(52 * var(--u));
    padding: 0 calc(18 * var(--u));
    border: 0;
    background: none;
    color: var(--text-2);
    font: 400 calc(15.5 * var(--u)) / 1.5 var(--font-body);
    text-align: left;
    cursor: pointer;
    transition: background-color var(--dur-fast) var(--ease);
  }
  .cells:disabled,
  .titles {
    cursor: default;
  }
  button.cells:hover:not(:disabled) {
    background: rgba(255, 255, 255, 0.03);
  }
  .titles {
    flex: none;
    height: calc(52 * var(--u));
    font-size: calc(14.5 * var(--u));
    color: var(--muted);
  }
  .right {
    text-align: right;
  }
  .cells b {
    font: 600 calc(15.5 * var(--u)) / 1.5 var(--font-head);
    color: var(--text);
  }
  .fine {
    color: var(--text);
  }
  .list .paid,
  .list .cash {
    color: var(--ok);
  }
  .list .owed,
  .list .part {
    color: var(--warn);
  }
  .list {
    position: relative;
    flex: 1;
    min-height: 0;
    padding-bottom: calc(18 * var(--u));
    overflow-y: auto;
  }
  article {
    background: rgba(255, 255, 255, 0.035);
    border-radius: calc(14 * var(--u));
    margin-bottom: calc(5 * var(--u));
  }
  article p {
    padding: 0 calc(18 * var(--u)) calc(16 * var(--u)) calc(160 * var(--u));
    color: var(--text-2);
  }
  .all {
    height: calc(200 * var(--u));
  }
</style>
