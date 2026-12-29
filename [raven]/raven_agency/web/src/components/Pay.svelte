<script>
  import { untrack } from "svelte";
  import PayRules from "./PayRules.svelte";
  import Segmented from "./Segmented.svelte";
  import Slip from "./Slip.svelte";
  import SubtleNumber from "./SubtleNumber.svelte";
  import { ask, loadMembers, read, win } from "../lib/agency.svelte.js";
  import { below, may, rankName } from "../lib/board.js";
  import { date, fill, hours, num, when } from "../lib/format.js";
  import { dissolve, glide } from "../lib/motion.js";
  import { byPay, other, stays, sums } from "../lib/pay.js";
  import { more } from "../lib/scroll.js";

  let { config, shown, onsure } = $props();

  const PART = 40;
  const MOVE = 60;
  const KINDS = ["extra", "rules", "paid"];

  const L = $derived(config.locale);
  const board = $derived(read.board);
  const work = $derived(board.setup?.work === true);
  let run = $state("now");
  // The run on the page. The one before stays until the answer is here
  let view = $state("now");
  // { now, last } what the server said of each, so both are there at once when they are looked at again
  let pages = $state.raw({});
  let failed = $state.raw({});
  let part = $state(PART);
  // Of the member whose pay is looked at
  let picked = $state(null);
  let version = $state(0);
  let list = $state();
  let turns = { now: 0, last: 0 };
  let timer = 0;
  let agency = "";

  const last = $derived(view === "last");
  const page = $derived(pages[view]);
  const leads = $derived(may(board, "pay"));
  const all = $derived(byPay(page?.rows));
  const rows = $derived(all.slice(0, part));
  const sum = $derived(sums(all));
  const strange = $derived(all.some((row) => other(row) !== 0));
  const row = $derived(all.find((entry) => entry.n === picked) ?? null);
  // Keeps the slip that slides out
  let slip = $state.raw(null);
  $effect(() => {
    if (row) slip = row;
  });
  const mine = $derived(all.find((entry) => entry.n === board.me?.n) ?? null);
  const adds = $derived(Boolean(config.pay.extras && leads && !last && slip && board.rows.has(slip.n) && below(board, board.rows.get(slip.n))));

  async function load(which) {
    const turn = (turns[which] += 1);
    const answer = await ask("pay", { last: which === "last" });
    if (turn !== turns[which]) return;
    failed = { ...failed, [which]: !answer };
    if (answer) {
      const { rules, coming } = answer;
      pages = { ...Object.fromEntries(Object.entries(pages).map(([name, old]) => [name, { ...old, rules, coming }])), [which]: answer };
      version += 1;
    }
    if (which === run) view = which;
    clearTimeout(timer);
    // The money is still on its way
    if (shown && answer && which === "last" && answer.from && !answer.over) timer = setTimeout(() => load("last"), 2500);
  }

  $effect(() => {
    void win.turn;
    const which = run;
    untrack(() => {
      if (agency === board.setup?.label) return;
      agency = board.setup?.label;
      turns = { now: turns.now + 1, last: turns.last + 1 };
      pages = {};
      failed = {};
    });
    if (untrack(() => pages[which])) view = which;
    if (shown) untrack(() => load(which));
    return () => clearTimeout(timer);
  });

  $effect(() => {
    void [view, win.turn];
    picked = null;
    part = PART;
    list?.scrollTo(0, 0);
  });

  $effect(() => {
    const { lines } = read;
    if (shown && lines.some((line) => KINDS.includes(line.kind))) untrack(() => load(run));
  });

  // A bonus is only for lower ranks
  $effect(() => {
    if (shown && picked !== null && leads && config.pay.extras && board.stale) untrack(loadMembers);
  });

  function scrolled() {
    if (part < all.length && list.scrollHeight - list.clientHeight - list.scrollTop < 800) part += PART;
  }

  const span = $derived.by(() => {
    if (!page) return "";
    if (!page.from) return L.no_run;
    const days = fill(L.run_span, { from: date(page.from, win.now, L), to: date(last ? page.till : (page.due ?? win.now), win.now, L) });
    const at = (key, value) => `${days}, ${fill(key, { when: when(value, win.now, L), name: page.by ?? "" })}`;
    if (!last) return page.due ? at(L.run_due, page.due) : `${days}, ${L.run_open}`;
    if (!page.over) return `${days}, ${L.run_paying}`;
    return at(!page.bank ? L.run_shown : page.by ? L.run_paid_by : L.run_paid, page.over);
  });

  const cards = $derived.by(() => {
    if (!page) return [0, 1, 2, 3].map((i) => ({ label: "", key: `none${i}` }));
    const money = (label, value) => ({ key: label, label, value, format: num, money: true });
    const time = { key: L.card_hours, label: L.card_hours, value: sum.seconds, format: hours };
    if (!page.all) return [money(last && page.bank ? L.card_mine_last : L.card_mine, mine?.pay ?? 0), time, ...(work ? [{ key: L.card_cases, label: L.card_cases, value: sum.cases, format: num }] : []), money(L.card_fund, sum.cut)];
    const left = stays(page.income, all);
    const pay = money(last && page.bank ? L.card_paid : L.card_pay, sum.pay);
    return work
      ? [money(L.card_income, page.income ?? 0), pay, money(left < 0 ? L.card_taken : L.card_stays, Math.abs(left)), { key: L.card_cases, label: L.card_cases, value: page.cases ?? 0, format: num }]
      : [time, pay, money(L.card_fund, sum.cut), { key: L.card_people, label: L.card_people, value: all.length, format: num }];
  });

  const COLS = $derived(`1.5fr${work ? " .55fr .9fr .9fr" : " .8fr"} .9fr .9fr${strange ? " .9fr" : ""} 1.1fr`);

  function pay() {
    const some = all.filter((entry) => entry.pay > 0).length;
    onsure({
      kind: "pay", title: page.bank ? L.pay_title : L.close_run, text: page.bank ? fill(L.pay_text, { n: num(some), money: config.currency + num(sum.pay) }) : L.close_text, yes: page.bank ? L.pay_now : L.close_run,
      done: () => (run = "last"),
    });
  }
</script>

<div class="grid">
  <div class="top">
    <Segmented items={[{ name: "now", label: L.run_now }, { name: "last", label: L.run_last }]} value={run} onchange={(name) => (run = name)} />
    <span class="span">{span}</span>
  </div>
  <div class="cards">
    {#each cards as card, i (i)}
      <div class="pane card"><small>{card.label}</small><b>{#if card.format}{card.money ? config.currency : ""}<SubtleNumber value={card.value} format={card.format} />{/if}</b></div>
    {/each}
  </div>

  <section class="left">
    {#if page && !page.all}
      <div class="pane own">
        {#if mine}<Slip {config} row={mine} {work} {last} adds={false} {version} />{:else}<p class="none">{page.from ? L.nothing_earned : L.no_run}</p>{/if}
      </div>
    {:else}
      <div class="table" style="--cols:{COLS}">
        <div class="names">
          <span>{L.col_name}</span>
          {#if work}<span class="end">{L.col_cases}</span><span class="end">{L.col_share}</span><span class="end">{L.col_bonus}</span>{:else}<span class="end">{L.card_hours}</span>{/if}
          <span class="end">{L.col_salary}</span><span class="end">{L.col_cut}</span>{#if strange}<span class="end">{L.col_other}</span>{/if}<span class="end">{last && page?.bank ? L.col_got : L.col_gets}</span>
        </div>
        <div class="lines" bind:this={list} onscroll={scrolled} use:more>
          {#if page}
            {#each rows as entry (entry.n)}
              <button type="button" class="line" class:picked={entry.n === picked} onclick={() => (picked = picked === entry.n ? null : entry.n)} in:dissolve animate:glide={{ on: rows.length <= MOVE }}>
                <b>{entry.name}</b>
                {#if work}<span class="end">{num(entry.cases)}</span><span class="end">{num(entry.share)}</span><span class="end">{num(entry.bonus)}</span>{:else}<span class="end">{hours(entry.seconds)}</span>{/if}
                <span class="end">{num(entry.salary)}</span><span class="end cut">{num(entry.cut)}</span>{#if strange}<span class="end">{other(entry) ? num(other(entry)) : ""}</span>{/if}<b class="end gets">{num(entry.pay)}</b>
              </button>
            {:else}
              <p class="none" in:dissolve>{page.from ? L.nobody_paid : L.no_run}</p>
            {/each}
          {:else if failed[view]}
            <p class="none">{L.failed}</p>
          {:else if shown}
            <div class="ghosts">{#each { length: 7 } as _, i (i)}<i></i>{/each}</div>
          {/if}
        </div>
        {#if page?.part !== undefined}<p class="short" in:dissolve>{fill(L.pay_short, { n: page.part })}</p>{/if}
      </div>
    {/if}
  </section>

  <aside class="pane">
    {#if page}
      <div class="side" class:away={row !== null} inert={row !== null}>
        <PayRules {config} {page} {work} rank={(grade) => rankName(board, grade)} {leads} {last} some={all.length > 0} onpay={pay} onchanged={() => load(run)} />
      </div>
      <div class="side slip" class:away={row === null} inert={row === null}>
        <Slip {config} row={slip} {work} {last} {adds} {version} onback={() => (picked = null)} onchanged={() => load(run)} />
      </div>
    {/if}
  </aside>
</div>

<style>
  .grid {
    height: 100%;
    display: grid;
    grid-template: auto auto minmax(0, 1fr) / minmax(0, 1fr) calc(360 * var(--u));
    grid-template-areas: "top top" "cards cards" "left side";
    gap: calc(14 * var(--u)) calc(20 * var(--u));
  }
  .top {
    grid-area: top;
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: calc(24 * var(--u));
  }
  .span {
    min-width: 0;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font-size: calc(16 * var(--u));
    color: var(--text-2);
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
  .card small {
    display: block;
    height: calc(24 * var(--u));
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font-size: calc(15 * var(--u));
    line-height: 1.6;
    color: var(--text-2);
  }
  .card b {
    display: block;
    overflow: hidden;
    text-overflow: ellipsis;
    font: 600 calc(28 * var(--u)) / 1.4 var(--font-head);
    white-space: nowrap;
  }
  .left {
    grid-area: left;
    min-width: 0;
    min-height: 0;
  }
  .table {
    height: 100%;
    display: flex;
    flex-direction: column;
  }
  .names {
    margin-top: 0;
  }
  .own {
    position: relative;
    height: 100%;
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
  .line .cut {
    color: var(--muted);
  }
  .line .gets {
    font-size: calc(18 * var(--u));
  }
  p {
    margin: 0;
  }
  .short {
    flex: none;
    padding: calc(12 * var(--u)) calc(18 * var(--u)) 0;
    font-size: calc(15.5 * var(--u));
    line-height: 1.5;
    color: var(--red-text);
  }
  aside {
    grid-area: side;
    position: relative;
    min-height: 0;
    overflow: hidden;
  }
  .side {
    position: absolute;
    inset: 0;
    transition: opacity 250ms var(--ease), transform 250ms var(--ease);
  }
  .side.away {
    opacity: 0;
    visibility: hidden;
    transform: translateX(calc(-14 * var(--u)));
    transition: opacity 150ms var(--ease), transform 250ms var(--ease), visibility 0s 150ms;
  }
  .side.slip.away {
    transform: translateX(calc(14 * var(--u)));
  }
</style>
