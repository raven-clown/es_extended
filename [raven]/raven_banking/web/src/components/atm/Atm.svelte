<script>
  import { bank, call, chosen, money, read, send, sumOf, t, whyText } from "../../lib/bank.svelte.js";
  import { digits, fill, num, shape, when } from "../../lib/format.js";
  import { dissolve } from "../../lib/motion.js";

  let { close } = $props();

  const HISTORY = 5;

  let page = $state("home");
  let action = $state(null);
  let typed = $state("");
  let to = $state(null);
  let list = $state([]);
  let from = $state(0);
  let error = $state("");
  let done = $state(null);
  let working = $state(false);
  let notes = $state(null);

  const account = $derived(chosen());
  const rule = $derived(bank.rules[action] || {});
  const amount = $derived(Number(typed) || 0);
  const sum = $derived(action ? sumOf(action, amount, account) : null);
  const book = $derived(bank.history[account?.number]);
  const rows = $derived((book?.rows ?? []).slice(from, from + HISTORY));
  const further = $derived(book ? book.rows.length > from + HISTORY || book.more : false);
  const inputs = $derived(!working && (page === "amount" || page === "to"));
  const locked = $derived(page === "to" ? typed.length === 10 : false);

  function go(next, keep = false) {
    page = next;
    error = "";
    from = 0;
    if (!keep) typed = "";
  }

  function start(name) {
    action = name;
    to = null;
    if (name !== "transfer") return go(name === "withdraw" || name === "deposit" ? "quick" : "amount");
    go("to");
    list = [];
    call("people").then((answer) => {
      const own = bank.accounts.filter((a) => a.number !== account?.number).map((a) => ({ number: a.number, text: a.text, name: a.name }));
      const seen = new Set();
      list = [...(answer?.nearby?.length ? answer.nearby : []), ...own, ...(answer?.recent?.length ? answer.recent : [])].filter((p) => !seen.has(p.number) && seen.add(p.number));
    });
  }

  function balance() {
    go("balance");
    read(account.number);
  }

  function later() {
    from += HISTORY;
    if (book.rows.length < from + HISTORY && book.more) read(account.number, true);
  }

  async function find() {
    if (Number(typed) === account?.number) return void (error = t("same"));
    working = true;
    const answer = await call("number", { number: typed });
    working = false;
    if (!answer?.ok) return void (error = answer?.text ?? "");
    to = { number: answer.number, text: answer.text, name: answer.name };
    go("amount");
  }

  function person(row) {
    to = row;
    go("amount");
  }

  async function run(value) {
    const check = sumOf(action, value, account);
    if (check.why) {
      error = whyText(check);
      return;
    }
    working = true;
    error = "";
    const answer = await send(action, { number: account.number, amount: value, to: to?.number });
    working = false;
    if (!answer.ok) return void (error = answer.text ?? "");
    done = { text: answer.text, take: action === "withdraw" && !answer.pending };
    notes = action === "withdraw" ? "out" : action === "deposit" ? "in" : null;
    go("done");
  }

  function leave() {
    notes = null;
    done = null;
    action = null;
    go("home");
  }

  const back = $derived({ label: t("back"), act: leave });
  const exit = $derived({ label: t("atm_exit"), act: () => close() });

  const options = $derived.by(() => {
    const out = Array(8).fill(null);
    if (working) return out;
    if (page === "home") {
      const left = ["withdraw", "deposit", "transfer"].filter((name) => bank.rules[name]).map((name) => ({ label: t(`atm_${name}`), act: () => start(name) }));
      if (bank.rules.history) left.push({ label: t("atm_balance"), act: balance });
      left.forEach((option, i) => (out[i] = option));
      if (bank.accounts.length > 1) out[6] = { label: t("atm_account"), act: () => go("accounts") };
      out[7] = exit;
    } else if (page === "quick") {
      bank.quick.slice(0, 5).forEach((value, i) => (out[i] = { label: num(value), act: () => run(value), off: Boolean(sumOf(action, value, account).why) }));
      out[5] = { label: t("atm_other"), act: () => go("amount") };
      if (bank.accounts.length > 1) out[6] = { label: t("atm_account"), act: () => go("accounts") };
      out[7] = back;
    } else if (page === "amount") {
      out[4] = { label: t("most"), act: () => ((typed = String(sum.most || "")), (error = "")) };
      out[5] = { label: t("atm_clear"), act: () => ((typed = ""), (error = "")), off: !typed };
      out[6] = { label: t("atm_confirm"), act: () => run(amount), off: Boolean(sum.why), main: true };
      out[7] = back;
    } else if (page === "to") {
      list.slice(from, from + 4).forEach((row, i) => (out[i] = { label: row.name || row.text, under: row.name ? row.text : "", act: () => person(row) }));
      if (list.length > 4) out[4] = { label: t("atm_more"), act: () => (from = from + 4 >= list.length ? 0 : from + 4) };
      out[5] = { label: t("atm_clear"), act: () => ((typed = ""), (error = "")), off: !typed };
      out[6] = { label: t("atm_confirm"), act: find, off: !locked, main: true };
      out[7] = back;
    } else if (page === "accounts") {
      const room = bank.accounts.length > 7 ? 6 : 7;
      bank.accounts.slice(from, from + room).forEach((a, i) => (out[i] = { label: a.name, under: money(a.balance), act: () => ((bank.chosen = a.number), action ? go("quick") : go("home")), on: a.number === account.number }));
      if (room === 6) out[6] = { label: t("atm_more"), act: () => (from = from + room >= bank.accounts.length ? 0 : from + room) };
      out[7] = back;
    } else if (page === "balance") {
      if (from > 0) out[5] = { label: t("back"), act: () => (from -= HISTORY) };
      if (further) out[6] = { label: t("atm_more"), act: later };
      out[7] = { label: t("atm_done"), act: leave };
    } else if (page === "done") {
      out[6] = { label: t("back"), act: leave };
      out[7] = exit;
    }
    return out;
  });

  const heading = $derived(
    page === "home" ? t("atm_choose") : page === "accounts" ? t("atm_account") : page === "balance" ? t("atm_balance") : page === "done" ? t(done?.take ? "atm_take" : "atm_done") : t(`atm_${action}`),
  );
  const limit = $derived(page === "quick" || page === "amount" ? (rule.most ? fill(t("atm_most"), money(rule.most)) : rule.day ? fill(t("atm_day"), money(rule.day)) : action === "deposit" ? `${t("cash")} ${money(bank.cash)}` : "") : "");

  function press(option) {
    if (option && !option.off) option.act();
  }

  function onkey(e) {
    if (!inputs || e.ctrlKey || e.altKey || e.metaKey) return;
    if (/^\d$/.test(e.key)) typed = page === "to" ? (typed + e.key).slice(0, 10) : digits(typed + e.key);
    else if (e.key === "Backspace") typed = typed.slice(0, -1);
    else if (e.key === "Enter") return e.preventDefault(), press(options[6]);
    else return;
    e.preventDefault();
    error = "";
  }

  const message = $derived(error || (page === "amount" ? whyText(sum) : ""));
  const clock = $derived.by(() => {
    void book?.rows;
    return Date.now() / 1000;
  });
</script>

<svelte:window onkeydown={onkey} />

<div class="machine">
  <div class="keys">
    {#each [0, 1, 2, 3] as i (i)}<button type="button" tabindex="-1" aria-hidden="true" onclick={() => press(options[i])}></button>{/each}
  </div>
  <div class="bezel">
    <div class="screen">
      <div class="top">
        <div>
          <h1>{heading}</h1>
          {#if page !== "accounts"}<p>{account?.name} {account?.text}</p>{/if}
        </div>
        {#if page !== "accounts"}
          <div class="end">
            <b>{money(account?.balance ?? 0)}</b>
            <p>{limit}</p>
          </div>
        {/if}
      </div>
      {#key `${page}${working}`}
        <div class="page" in:dissolve>
          <div class="options">
            {#each options as option, i (i)}
              {#if option}
                <button type="button" class:right={i > 3} class:on={option.on} class:go={option.main} style="grid-area:{(i % 4) + 1} / {i > 3 ? 3 : 1}" disabled={option.off} onclick={() => press(option)}>
                  <span>{option.label}</span>
                  {#if option.under}<em>{option.under}</em>{/if}
                </button>
              {/if}
            {/each}
          </div>
          {#if working}
            <div class="big quiet">{t("atm_wait")}</div>
          {:else if page === "amount" || page === "to"}
            <div class="entry" class:short={page === "to" && list.length}>
              <span class="ask">{page === "to" ? t("number_hint") : to ? to.name || to.text : t("amount")}</span>
              <span class="typed">{page === "to" ? shape(typed, bank.format) || bank.format.replaceAll("#", "_") : `${bank.currency}${num(amount)}`}</span>
              {#if message}<span class="note">{message}</span>{:else if page === "amount" && sum.fee > 0}<span class="note">{t("fee")} {money(sum.fee)}</span>{/if}
            </div>
          {:else if page === "quick" && error}
            <div class="note low">{error}</div>
          {:else if page === "balance"}
            <div class="rows">
              {#if book?.ready}
                {#each rows as row (row.id)}
                  {@const time = when(row.at, clock, bank.months, { today: t("today"), yesterday: t("yesterday") })}
                  <div><span class="time">{time.today ? time.time : time.day}</span><span class="what">{row.label}{row.person ? ` ${row.person}` : ""}</span><b>{row.amount > 0 ? "+" : ""}{num(row.amount)}</b></div>
                {:else}
                  <p>{book.error || t("no_history")}</p>
                {/each}
              {/if}
            </div>
          {:else if page === "done"}
            <div class="big">{done?.text ?? ""}</div>
          {/if}
        </div>
      {/key}
    </div>
  </div>
  <div class="keys">
    {#each [4, 5, 6, 7] as i (i)}<button type="button" tabindex="-1" aria-hidden="true" onclick={() => press(options[i])}></button>{/each}
  </div>
  <div class="foot">
    <div class="slot">
      <div class="mouth">
        {#if notes}{#key notes}<div class="cash {notes}"><i></i><i></i><i></i></div>{/key}{/if}
      </div>
    </div>
    <div class="card" class:busy={working}></div>
  </div>
</div>

<style>
  .machine {
    --row: calc(66 * var(--u));
    --gap: calc(20 * var(--u));
    --top: calc(104 * var(--u));
    position: relative;
    width: calc(1010 * var(--u));
    height: calc(638 * var(--u));
    display: grid;
    grid-template-columns: calc(112 * var(--u)) minmax(0, 1fr) calc(112 * var(--u));
    grid-template-rows: calc(512 * var(--u)) minmax(0, 1fr);
    border-radius: calc(14 * var(--u)) calc(14 * var(--u)) calc(10 * var(--u)) calc(10 * var(--u));
    background:
      linear-gradient(90deg, rgba(0, 0, 0, 0.28), rgba(0, 0, 0, 0) 9%, rgba(0, 0, 0, 0) 91%, rgba(0, 0, 0, 0.28)),
      linear-gradient(180deg, #6b7078 0%, #50555d 6%, #3f444c 46%, #2b2f37 100%);
    box-shadow:
      inset 0 calc(2 * var(--u)) 0 rgba(255, 255, 255, 0.2),
      inset 0 calc(-3 * var(--u)) 0 rgba(0, 0, 0, 0.35);
  }
  .keys {
    display: grid;
    grid-template-rows: repeat(4, var(--row));
    row-gap: var(--gap);
    justify-content: center;
    align-items: center;
    padding-top: calc(var(--top) + 32 * var(--u));
  }
  .keys button {
    width: calc(68 * var(--u));
    height: calc(48 * var(--u));
    border: 0;
    border-radius: calc(6 * var(--u));
    background: linear-gradient(180deg, #d5d8dd 0%, #a9adb5 55%, #8b9099 100%);
    box-shadow:
      inset 0 calc(1.500 * var(--u)) 0 rgba(255, 255, 255, 0.75),
      0 calc(3 * var(--u)) 0 #1f2229,
      0 0 0 calc(2 * var(--u)) rgba(0, 0, 0, 0.32);
    cursor: pointer;
    transition:
      transform 90ms var(--ease),
      filter var(--dur-fast) var(--ease);
  }
  .keys button:hover {
    filter: brightness(1.08);
  }
  .keys button:active {
    transform: translateY(calc(2 * var(--u)));
  }
  .bezel {
    margin-top: calc(24 * var(--u));
    padding: calc(8 * var(--u));
    border-radius: calc(10 * var(--u));
    background: #0b0d11;
    box-shadow:
      inset 0 calc(2 * var(--u)) calc(5 * var(--u)) rgba(0, 0, 0, 0.9),
      0 calc(1 * var(--u)) 0 rgba(255, 255, 255, 0.16);
  }
  .screen {
    position: relative;
    height: 100%;
    display: grid;
    grid-template-rows: var(--top) minmax(0, 1fr);
    border-radius: calc(4 * var(--u));
    background: var(--atm-screen);
    color: #f1fbf7;
    overflow: hidden;
  }
  .screen::after {
    content: "";
    position: absolute;
    inset: 0;
    background: linear-gradient(115deg, rgba(255, 255, 255, 0.075) 0%, rgba(255, 255, 255, 0.02) 32%, rgba(255, 255, 255, 0) 32.300%);
    pointer-events: none;
  }
  .top {
    display: flex;
    justify-content: space-between;
    gap: calc(24 * var(--u));
    padding: calc(20 * var(--u)) calc(28 * var(--u)) 0;
  }
  .top > div {
    min-width: 0;
  }
  h1,
  .top b {
    display: block;
    margin: 0;
    font-family: var(--font-head);
    font-size: calc(26 * var(--u));
    font-weight: 600;
    line-height: 1.4;
    white-space: nowrap;
  }
  .top p {
    margin: 0;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font-size: calc(15 * var(--u));
    line-height: 1.6;
    color: rgba(241, 251, 247, 0.74);
  }
  .end {
    flex-shrink: 0;
    text-align: right;
  }
  .page {
    position: relative;
    min-height: 0;
  }
  .options {
    display: grid;
    grid-template-columns: calc(286 * var(--u)) minmax(0, 1fr) calc(286 * var(--u));
    grid-template-rows: repeat(4, var(--row));
    row-gap: var(--gap);
  }
  .options button {
    display: flex;
    flex-direction: column;
    justify-content: center;
    min-width: 0;
    padding: 0 calc(26 * var(--u));
    border: 0;
    background: rgba(255, 255, 255, 0.13);
    color: inherit;
    font-family: var(--font-head);
    font-size: calc(23 * var(--u));
    font-weight: 600;
    line-height: 1.35;
    text-align: left;
    border-radius: 0 calc(5 * var(--u)) calc(5 * var(--u)) 0;
    cursor: pointer;
    transition:
      background-color var(--dur-fast) var(--ease),
      opacity var(--dur-fast) var(--ease);
  }
  .options .right {
    text-align: right;
    border-radius: calc(5 * var(--u)) 0 0 calc(5 * var(--u));
  }
  .options button:hover:not(:disabled),
  .options .on {
    background: rgba(255, 255, 255, 0.24);
  }
  .options .go:not(:disabled) {
    background: rgba(241, 251, 247, 0.92);
    color: #07382d;
  }
  .options button:disabled {
    opacity: 0.38;
    cursor: default;
  }
  .options span,
  .options em {
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
  }
  .options em {
    font-family: var(--font-body);
    font-style: normal;
    font-size: calc(14 * var(--u));
    font-weight: 400;
    color: rgba(241, 251, 247, 0.74);
  }
  .entry {
    position: absolute;
    left: calc(28 * var(--u));
    top: calc(8 * var(--u));
    width: calc(430 * var(--u));
    display: grid;
    gap: calc(4 * var(--u));
    pointer-events: none;
  }
  .entry.short {
    left: calc(290 * var(--u));
    right: calc(290 * var(--u));
    width: auto;
    text-align: center;
  }
  .ask {
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font-size: calc(17 * var(--u));
    color: rgba(241, 251, 247, 0.74);
  }
  .typed {
    font-family: var(--font-head);
    font-size: calc(58 * var(--u));
    font-weight: 600;
    line-height: 1.2;
    letter-spacing: -0.02em;
    white-space: nowrap;
  }
  .short .typed {
    font-size: calc(24 * var(--u));
    letter-spacing: 0;
  }
  .note {
    font-size: calc(16 * var(--u));
    line-height: 1.5;
    color: #ffe2a3;
  }
  .low {
    position: absolute;
    left: calc(300 * var(--u));
    right: calc(300 * var(--u));
    top: 0;
    text-align: center;
  }
  .big {
    position: absolute;
    left: calc(28 * var(--u));
    top: calc(24 * var(--u));
    width: calc(440 * var(--u));
    font-family: var(--font-head);
    font-size: calc(32 * var(--u));
    font-weight: 600;
    line-height: 1.45;
  }
  .quiet {
    left: 0;
    right: 0;
    top: calc(120 * var(--u));
    width: auto;
    text-align: center;
    opacity: 0.85;
  }
  .rows {
    position: absolute;
    left: calc(28 * var(--u));
    top: 0;
    width: calc(420 * var(--u));
  }
  .rows > div {
    display: grid;
    grid-template-columns: calc(74 * var(--u)) minmax(0, 1fr) auto;
    align-items: center;
    column-gap: calc(12 * var(--u));
    height: calc(64 * var(--u));
    border-bottom: 1px solid rgba(255, 255, 255, 0.14);
    font-size: calc(17 * var(--u));
  }
  .rows b {
    font-family: var(--font-head);
    font-size: calc(20 * var(--u));
    font-weight: 600;
  }
  .rows p {
    margin: calc(20 * var(--u)) 0;
    font-size: calc(18 * var(--u));
  }
  .time {
    color: rgba(241, 251, 247, 0.7);
  }
  .what {
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
  }
  .foot {
    grid-column: 1 / -1;
    display: flex;
    align-items: center;
    justify-content: center;
    gap: calc(60 * var(--u));
  }
  .slot {
    width: calc(436 * var(--u));
    padding: calc(9 * var(--u));
    border-radius: calc(12 * var(--u));
    background: linear-gradient(180deg, #8d929b, #b4b8bf);
    box-shadow: 0 calc(1 * var(--u)) 0 rgba(255, 255, 255, 0.14);
  }
  .mouth {
    position: relative;
    height: calc(22 * var(--u));
    border-radius: calc(5 * var(--u));
    background: #07080b;
    box-shadow: inset 0 calc(3 * var(--u)) calc(6 * var(--u)) #000;
  }
  .cash {
    position: absolute;
    left: calc(110 * var(--u));
    right: calc(110 * var(--u));
    top: calc(8 * var(--u));
    height: calc(62 * var(--u));
    overflow: hidden;
    pointer-events: none;
  }
  .cash i {
    position: absolute;
    inset: 0 calc(6 * var(--u)) calc(8 * var(--u));
    border-radius: 0 0 calc(3 * var(--u)) calc(3 * var(--u));
    background:
      radial-gradient(circle at 50% 100%, rgba(24, 66, 48, 0.55) 0 calc(19 * var(--u)), rgba(24, 66, 48, 0) calc(19.500 * var(--u))),
      linear-gradient(180deg, rgba(0, 0, 0, 0.55), rgba(0, 0, 0, 0) 40%),
      linear-gradient(90deg, #6f9c80, #a5c6ab 50%, #6f9c80);
    box-shadow: inset 0 0 0 calc(3 * var(--u)) rgba(24, 66, 48, 0.35);
    transform: translateY(-100%);
  }
  .cash i:nth-child(2) {
    inset: 0 calc(3 * var(--u)) calc(4 * var(--u)) calc(9 * var(--u));
  }
  .cash i:nth-child(3) {
    inset: 0 calc(9 * var(--u)) 0 calc(3 * var(--u));
  }
  .cash.out i {
    animation: come 700ms var(--ease) both;
  }
  .cash.in i {
    animation: come 700ms var(--ease) reverse both;
  }
  .cash i:nth-child(2) {
    animation-delay: 60ms;
  }
  .cash i:nth-child(3) {
    animation-delay: 120ms;
  }
  @keyframes come {
    from {
      transform: translateY(-104%);
    }
    to {
      transform: translateY(0);
    }
  }
  .card {
    width: calc(150 * var(--u));
    height: calc(24 * var(--u));
    border-radius: calc(12 * var(--u));
    border: calc(7 * var(--u)) solid var(--accent);
    background: #06080c;
    box-shadow:
      0 0 calc(18 * var(--u)) rgba(var(--accent-rgb), 0.55),
      inset 0 0 calc(6 * var(--u)) rgba(var(--accent-rgb), 0.6);
  }
  .card.busy {
    animation: wait 900ms ease-in-out infinite;
  }
  @keyframes wait {
    50% {
      opacity: 0.45;
    }
  }
  @media (prefers-reduced-motion: reduce) {
    .cash i,
    .card.busy {
      animation-duration: 1ms !important;
      animation-iteration-count: 1 !important;
    }
    .keys button,
    .options button {
      transition: none;
    }
  }
</style>
