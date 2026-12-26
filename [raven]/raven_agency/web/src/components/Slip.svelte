<script>
  import { ask, win } from "../lib/agency.svelte.js";
  import { list } from "../lib/board.js";
  import { fill, initials, long, num } from "../lib/format.js";
  import { dissolve } from "../lib/motion.js";
  import { STATE } from "../lib/pay.js";
  import { more } from "../lib/scroll.js";

  // How the pay of one member came together, and what a leader puts on top. onback is missing where it is all somebody may see
  let { config, row, work, last, adds, version, onback, onchanged } = $props();

  const L = $derived(config.locale);
  let known = $state.raw({ of: "", rows: [] });
  let amount = $state("");
  let reason = $state("");
  let busy = $state(false);

  let turn = 0;

  const who = $derived(row?.n ?? null);
  const of = $derived(row ? `${row.n} ${last}` : "");
  const extras = $derived(known.of === of ? known.rows : []);

  $effect(() => {
    void [version, row?.extra, win.turn];
    const now = of;
    if (!row || (!row.extra && known.of !== now)) return;
    const mine = (turn += 1);
    ask("slip", { n: row.n, last }).then((answer) => {
      if (answer && now === of && mine === turn) known = { of: now, rows: list(answer.rows) };
    });
  });

  $effect(() => {
    void [who, win.turn];
    amount = reason = "";
  });

  const sum = $derived(Number(amount));
  const ready = $derived(sum > 0 && [...reason.trim()].length >= config.least);
  const state = $derived(!last ? "" : row?.state === STATE.open ? L.slip_open : row?.state === STATE.short ? L.slip_short : row?.state === STATE.lost ? L.slip_lost : "");

  async function add(sign) {
    if (busy || !ready) return;
    busy = true;
    const done = await ask("extra", { n: row.n, amount: sign * sum, reason: reason.trim() });
    busy = false;
    if (!done) return;
    amount = reason = "";
    onchanged();
  }

  const signed = (n) => (n > 0 ? `+${num(n)}` : num(n));
</script>

{#if row}
  <form onsubmit={(e) => (e.preventDefault(), add(1))}>
    <div class="head">
      <span class="tile">{initials(row.name)}</span>
      <div><b>{row.name}</b><small>{state}</small></div>
      <strong>{config.currency}{num(row.pay)}</strong>
    </div>
    <dl use:more>
      {#if work}
        <div><dt>{row.cases ? fill(L.slip_cases, { n: num(row.cases) }) : L.slip_share}</dt><dd>{num(row.share)}</dd></div>
        <div><dt>{L.slip_bonus}</dt><dd>{num(row.bonus)}</dd></div>
      {/if}
      <div><dt>{fill(L.slip_salary, { time: long(row.seconds, L) })}</dt><dd>{num(row.salary)}</dd></div>
      <div><dt>{L.slip_cut}</dt><dd>{num(-row.cut || 0)}</dd></div>
      {#if row.carried}<div><dt>{row.carried > 0 ? L.slip_carried : L.slip_owed}</dt><dd>{signed(row.carried)}</dd></div>{/if}
      {#each extras as extra (`${extra.at} ${extra.amount} ${extra.reason}`)}
        <div class="extra" in:dissolve><dt>{extra.reason || (extra.amount > 0 ? L.slip_extra : L.slip_less)}<small>{extra.by ?? ""}</small></dt><dd class:minus={extra.amount < 0}>{signed(extra.amount)}</dd></div>
      {:else}
        {#if row.extra}<div class="extra"><dt>{row.extra > 0 ? L.slip_extra : L.slip_less}</dt><dd class:minus={row.extra < 0}>{signed(row.extra)}</dd></div>{/if}
      {/each}
      {#if row.total !== row.pay}<div class="total"><dt>{L.slip_total}</dt><dd>{num(row.total)}</dd></div>{/if}
    </dl>
    {#if adds}
      <div class="fields">
        <input class="field sum" type="text" inputmode="numeric" maxlength="9" placeholder={L.extra_amount} value={amount} oninput={(e) => (amount = e.target.value = e.target.value.replace(/\D/g, ""))} />
        <input class="field" type="text" maxlength={config.most} placeholder={L.reason} bind:value={reason} />
      </div>
      <div class="two">
        <button type="submit" class="act go" disabled={busy || !ready}><span>{L.extra_add}</span></button>
        <button type="button" class="act bad" disabled={busy || !ready} onclick={() => add(-1)}><span>{L.extra_take}</span></button>
      </div>
    {/if}
    {#if onback}<button type="button" class="act back" onclick={onback}><span>{L.slip_back}</span></button>{/if}
  </form>
{/if}

<style>
  form {
    height: 100%;
    display: flex;
    flex-direction: column;
    padding: calc(20 * var(--u)) calc(22 * var(--u));
  }
  .head {
    flex: none;
    display: flex;
    align-items: center;
    gap: calc(12 * var(--u));
    height: calc(46 * var(--u));
    margin-bottom: calc(14 * var(--u));
  }
  .head div {
    flex: 1;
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
    font: 600 calc(17 * var(--u)) / 1.5 var(--font-head);
  }
  .head small {
    font-size: calc(14 * var(--u));
    line-height: 1.5;
    color: var(--muted);
  }
  .head small:empty {
    display: none;
  }
  strong {
    flex: none;
    font: 600 calc(21 * var(--u)) / 1.5 var(--font-head);
  }
  dl {
    flex: 1;
    min-height: 0;
    margin: 0;
    overflow-y: auto;
  }
  dl div {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: calc(14 * var(--u));
    height: calc(44 * var(--u));
    border-top: 1px solid var(--line);
    font-size: calc(15.5 * var(--u));
  }
  dl .extra {
    height: calc(54 * var(--u));
  }
  dt {
    min-width: 0;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    color: var(--muted);
  }
  .extra dt {
    color: var(--text-2);
  }
  dt small {
    display: block;
    overflow: hidden;
    text-overflow: ellipsis;
    font-size: calc(14 * var(--u));
    line-height: 1.4;
    color: var(--muted);
  }
  dt small:empty {
    display: none;
  }
  dd {
    flex: none;
    margin: 0;
    font: 600 calc(16 * var(--u)) / 1.6 var(--font-head);
  }
  .minus {
    color: var(--red-text);
  }
  .total dt {
    color: var(--text);
  }
  .fields,
  .two {
    flex: none;
    display: flex;
    gap: calc(8 * var(--u));
    margin-top: calc(8 * var(--u));
  }
  .fields {
    padding-top: calc(8 * var(--u));
  }
  .sum {
    flex: none;
    width: calc(118 * var(--u));
  }
  .two .act {
    flex: 1;
  }
  .back {
    flex: none;
    margin-top: calc(8 * var(--u));
  }
</style>
