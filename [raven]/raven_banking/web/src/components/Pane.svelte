<script>
  import { tick, untrack } from "svelte";
  import Amount from "./Amount.svelte";
  import Code from "./branch/Code.svelte";
  import Digits from "./Digits.svelte";
  import Hold from "./Hold.svelte";
  import Said from "./Said.svelte";
  import Sure from "./Sure.svelte";
  import Card from "./Card.svelte";
  import Icon from "./Icon.svelte";
  import Look from "./Look.svelte";
  import Recipient from "./Recipient.svelte";
  import Segmented from "./Segmented.svelte";
  import { bank, call, chosen, dateOf, money, readPeople, send, sumOf, t, whyText } from "../lib/bank.svelte.js";
  import { fill, num } from "../lib/format.js";
  import { dissolve } from "../lib/motion.js";
  import { more } from "../lib/scroll.js";
  import { has } from "../lib/people.js";
  import { counted, isFull, sureWay, touched } from "../lib/rules.js";

  let { mode, account, brief = false, leave = null, payee = null, done = null } = $props();

  let typed = $state("");
  let to = $state(null);
  let note = $state("");
  let name = $state("");
  let color = $state(1);
  let every = $state(0);
  let times = $state(0);
  let kindIndex = $state(null);
  let asking = $state(null);
  let notice = $state(0);
  let aim = $state(0);
  let ask = $state(null);
  let envelope = $state(null);
  let forced = $state(null);
  let typing = $state(false);
  let code = $state("");
  let asked = null;
  let was = {};
  let said = $state(null);
  let field = $state();
  let timer = 0;

  const number = $derived(account?.number);
  const moves = $derived(["deposit", "withdraw", "transfer"].includes(mode));
  const repeats = $derived(mode === "transfer" && !brief && !payee && bank.features.schedule);
  const again = $derived(repeats && every > 0);
  const set = $derived(payee?.amount ?? null);
  const goal = $derived(payee ?? to);
  const amount = $derived(set ?? (Number(typed) || 0));
  const sum = $derived(moves ? sumOf(mode, amount, account) : null);
  const why = $derived(moves ? whyText(sum, account) : "");
  const owns = $derived(!account?.role || account.role === "owner" || account.role === "partner");
  const change = $derived(bank.rules.settings && (!account?.can || account.can.settings));
  const mayClose = $derived(bank.rules.close && !account?.main && (account?.job ? account.can.people : owns));
  const mayLeave = $derived(bank.rules.members && (account?.role === "member" || account?.role === "partner"));
  const people = $derived(bank.people[account?.number]);
  const known = $derived(Boolean(people?.ready && !people.error));
  const pair = $derived(Boolean(account?.equal && (account.role === "partner" || account.closing || (known && people.rows.some((row) => row.role === "partner")))));
  const maybe = $derived(Boolean(account?.equal && (account.both || account.split) && !pair && !known));
  const both = $derived(Boolean(account?.both && pair && !account.closing));

  $effect(() => {
    if (mode === "settings" && account?.equal && bank.rules.members) untrack(() => readPeople(account.number));
  });
  const kind = $derived(bank.kinds.find((k) => k.index === kindIndex) ?? bank.kinds[0]);
  const full = $derived(mode === "create" && isFull(bank.accounts, kind));
  const poor = $derived(mode === "create" && kind?.price && (kind.price.cash ? bank.cash : (bank.accounts.find((a) => a.main)?.balance ?? Infinity)) < kind.price.count);
  const saves = $derived(mode === "settings" && account?.goal !== undefined);
  const hears = $derived(mode === "settings" && account?.ask);
  const changed = $derived(name.trim() !== account?.own || color !== account?.color || notice !== (account?.notice ?? 0) || (saves && aim !== account.goal) || (hears && (ask !== account.ask || envelope !== account.envelope)));
  const ready = $derived(!bank.busy && (moves ? !sum.why && (mode !== "transfer" || (goal && goal.number !== account?.number)) : mode === "create" ? kind && !full && !poor : changed));
  const isMine = (number) => bank.accounts.some((a) => a.number === number && (!a.role || a.role === "owner"));
  const between = $derived(isMine(number) && isMine(goal?.number));
  const way = $derived(mode === "transfer" ? (forced ?? sureWay(bank.features.confirm, amount, between, account?.lock === "has")) : null);
  const order = $derived(`${mode}:${number}:${goal?.number}:${amount}:${every}`);
  const pinSize = $derived(bank.features.pin?.digits ?? 4);
  const amounts = $derived(moves ? bank.quick.slice(0, 5) : []);
  const face = $derived(
    mode === "create"
      ? { name: name.trim() || kind?.label, color, balance: 0, text: bank.format.replaceAll("#", "0") }
      : { ...account, name: name.trim() || account?.label, color, goal: saves ? aim : undefined },
  );
  const rule = $derived(bank.rules[mode] || {});
  const own = $derived(mode === "deposit" ? {} : { once: account?.once, day: account?.day });
  const atOnce = $derived(Math.min(rule.most || Infinity, own.once || Infinity));
  const aDay = $derived(Math.min(rule.day || Infinity, own.day || Infinity));
  const limit = $derived(moves && atOnce < Infinity ? fill(t("most_once"), money(atOnce)) : moves && aDay < Infinity ? fill(t("most_day"), money(aDay)) : "");
  const line = $derived(said ?? (why ? { text: why, bad: true } : full ? { text: t("full"), bad: true } : poor ? { text: t(kind.price.cash ? "no_cash" : "no_money"), bad: true } : null));

  $effect(() => {
    const editing = mode === "settings";
    void number;
    untrack(() => {
      typed = "";
      every = times = 0;
      asking = null;
      said = null;
      notice = editing ? (chosen()?.notice ?? 0) : 0;
      aim = editing ? (chosen()?.goal ?? 0) : 0;
      ask = chosen()?.ask ?? null;
      envelope = chosen()?.envelope ?? null;
      name = editing ? (chosen()?.own ?? "") : "";
      color = editing ? (chosen()?.color ?? 1) : (bank.kinds[0]?.color ?? 1);
    });
  });

  // What nobody touched here follows the account, somebody else may change it meanwhile
  $effect(() => {
    const now = { goal: account?.goal, ask: account?.ask, envelope: account?.envelope };
    untrack(() => {
      if (mode === "settings") {
        if (aim === (was.goal ?? 0)) aim = now.goal ?? 0;
        if (ask === (was.ask ?? null)) ask = now.ask ?? null;
        if (envelope === (was.envelope ?? null)) envelope = now.envelope ?? null;
      }
      was = now;
    });
  });

  $effect(() => {
    void order;
    forced = null;
    typing = false;
    code = "";
  });

  $effect(() => {
    if (mode === "deposit" || mode === "withdraw" || (payee && set === null)) tick().then(() => field?.focus());
  });

  function put(value) {
    typed = value > 0 ? String(value) : "";
    said = null;
    field?.focus();
  }

  function say(answer) {
    clearTimeout(timer);
    said = answer.text ? { text: answer.text, bad: !answer.ok && !answer.ask, waits: answer.asked || answer.ask } : null;
    timer = setTimeout(() => (said = null), 6000);
  }

  const wish = (confirm) => ({ number, amount, to: goal?.number, note: note.trim() || undefined, every: again ? every : undefined, times: (again && times) || undefined, confirm });

  function begin() {
    const mine = order;
    if (asked?.order === mine) return asked.answer;
    const own = number;
    const target = goal?.number;
    const count = amount;
    const answer = call(again ? "schedule" : "transfer", wish(false)).then((back) => {
      if (asked?.order === mine) asked = null;
      if (back?.ask === "hold") return true;
      if (back?.ask) forced = back.ask;
      settle(back?.asked ? { ...back, ok: true } : (back ?? { ok: false }), "transfer", own, target, count);
      return false;
    });
    asked = { order: mine, answer };
    return answer;
  }

  const hint = () => say({ ok: false, ask: "hold", text: t("hold_hint") });

  function submit(e) {
    e?.preventDefault();
    if (!ready) return;
    if (way === "hold") return hint();
    if (way === "pin") {
      if (!typing) {
        typing = true;
        said = null;
        return;
      }
      if (code.length !== pinSize) return;
      const value = code;
      code = "";
      return go(value);
    }
    return go();
  }

  async function go(confirm) {
    const own = number;
    const did = mode;
    const target = goal?.number;
    const count = amount;
    let answer;
    if (mode === "transfer") answer = await send(again ? "schedule" : "transfer", wish(confirm));
    else if (moves) answer = await send(mode, { number: own, amount });
    else if (mode === "create") answer = await send("create", { kind: kind.index, color, name: name.trim() || undefined });
    else answer = await send("settings", { number: own, color, name: name.trim() || undefined, notice: account.many ? notice : undefined, goal: saves ? touched(aim, account.goal) : undefined, ask: hears ? touched(ask, account.ask) : undefined, envelope: hears ? touched(envelope, account.envelope) : undefined });
    if (answer.ask) forced = answer.ask;
    settle(answer, did, own, target, count);
  }

  function settle(answer, did, own, target, count) {
    if (answer.ok && did === "transfer" && to?.number === target) {
      to = null;
      note = "";
      every = times = 0;
    }
    if (answer.ok && did === mode && (did === "create" || own === number)) {
      if (did === "create") name = "";
      typed = "";
      if (did === "deposit" || did === "withdraw") tick().then(() => field?.focus());
    }
    say(answer);
    if (answer.ok && !answer.asked) done?.(answer, count);
  }

  async function run(name) {
    const answer = await send(name, { number: account.number });
    asking = null;
    say(answer);
  }

  const closeText = $derived(
    both ? t(account.split ? "ask_split" : "ask_both") : maybe ? t(account.both ? "ask_maybe" : "close_empty") : pair && account.split && account.balance > 0 ? t("close_split") : account?.balance > 0 ? fill(t("close_sure"), money(account.balance)) : t("close_empty"),
  );

  const WHO = ["all", "known", "none"];
  const whos = $derived(WHO.map((name) => ({ name, label: t(`write_${name}`) })));
  const focus = (node) => node.focus();

  const button = $derived(
    typing ? t("confirm") : way === "hold" ? fill(t(payee ? "hold_pay" : again ? "hold_schedule" : "hold_transfer"), money(amount)) : moves ? fill(t(payee ? "do_pay" : again ? "do_schedule" : `do_${mode}`), amount > 0 ? money(amount) : "").trim() : t(mode === "create" ? "do_open" : "save"),
  );
</script>

<form onsubmit={submit} autocomplete="off">
  {#key mode}
    <div class="inner" class:tall={!moves} use:more in:dissolve>
      {#if moves}
        {#if mode === "transfer" && !payee}<Recipient bind:to {account} {say} onpick={() => field?.focus()} />{/if}
        {#if set !== null}
          <div class="amount set" class:bad={why}><span>{t("amount")}</span><span class="big"><span>{money(set)}</span></span><em></em></div>
        {:else if mode !== "transfer" || goal}
          <Amount bind:typed bind:field limit={why ? "" : limit} bad={why !== ""} oninput={() => (said = null)} />
          <div class="quick" class:tall={brief && mode !== "transfer"}>
            {#each amounts as value (value)}
              <button type="button" class:on={amount === value} disabled={Boolean(sumOf(mode, value, account).why)} onclick={() => put(value)}>{num(value)}</button>
            {/each}
            <button type="button" class:on={amount > 0 && amount === sum.most} disabled={!(sum.most > 0)} onclick={() => put(sum.most)}>{t("most")}</button>
          </div>
          {#if mode === "transfer" && !brief}
            <input class="field" maxlength={bank.noteMost} placeholder={t("note")} aria-label={t("note")} bind:value={note} />
          {/if}
          {#if repeats}
            <Segmented small items={[{ name: 0, label: t("never") }, ...bank.features.schedule.every.map((entry) => ({ name: entry.index, label: t(entry.name) }))]} value={every} onchange={(next) => (every = next)} />
            {#if again}<Digits bind:value={times} label="{t('times')}, {t('first_now')}" hint={t("times_hint")} top={1000} />{/if}
          {/if}
        {/if}
        {#if mode !== "transfer" || goal}
          <dl>
            <div><dt>{t("fee")}</dt><dd>{sum.fee > 0 ? money(sum.fee) : t("no_fee")}</dd></div>
            {#if account?.balance != null}<div><dt>{t("after")}</dt><dd>{money(sum.why ? account.balance : sum.after)}</dd></div>{/if}
          </dl>
        {/if}
      {:else}
        <h2>{t(mode === "create" ? "new" : change ? "settings" : "about")}</h2>
        <Card account={face} plain />
        {#if mode === "create" && bank.kinds.length > 1}
          <div class="kinds">
            {#each bank.kinds as entry (entry.index)}
              <button type="button" class="act" class:on={kind === entry} onclick={() => ((kindIndex = entry.index), (color = entry.color))}>{entry.label}</button>
            {/each}
          </div>
        {/if}
        {#if mode === "create" || change}<Look bind:name bind:color label={mode === "create" ? kind?.label : account?.label} />{/if}
        {#if mode === "settings"}
          {#if change && account?.many && bank.features.notice}<Digits bind:value={notice} label={t("notice")} hint={t("notice_never")} top={bank.most} money />{/if}
          {#if change && saves}<Digits bind:value={aim} label={t("goal")} hint={t("goal_none")} top={bank.most} money />{/if}
          {#if change && hears}
            <div class="hears">
              <span>{t("ask_me")}</span>
              <Segmented small items={whos} value={ask} onchange={(next) => (ask = next)} />
              <span>{t("send_me")}</span>
              <Segmented small items={whos} value={envelope} onchange={(next) => (envelope = next)} />
              <span class="faint">{t("known_text")}</span>
            </div>
          {/if}
          {#if change && bank.features.pin}<Code {account} {say} />{/if}
          {#if account?.role && account.role !== "owner" && !account.equal}
            <dl class="mine">
              <div><dt>{t("belongs")}</dt><dd>{account.person}</dd></div>
              <div><dt>{t("my_rights")}</dt><dd class="long">{bank.rights.list.filter((right) => has(account.rights, right.bit)).map((right) => right.label).join(", ")}</dd></div>
              {#if account.once}<div><dt>{t("once")}</dt><dd>{money(account.once)}</dd></div>{/if}
              {#if account.day}<div><dt>{t("a_day")}</dt><dd>{money(account.day)}</dd></div>{/if}
              {#if account.till}<div><dt>{t("until_day")}</dt><dd>{dateOf(account.till)}</dd></div>{/if}
            </dl>
          {/if}
          {#if account?.closing === "mine" || account?.closing === "ready"}<span class="wait">{t(account.closing === "ready" ? "closing_ready" : "closing_mine")}</span>{/if}
        {/if}
        {#if mode === "create"}
          <dl>
            {#if kind?.job}<div><dt>{t("for_job")}</dt></div>{:else if kind?.people}<div><dt>{fill(t("up_to"), kind.people)}</dt></div>{/if}
            {#if kind?.most > 0}<div><dt>{kind.label}</dt><dd>{fill(t("new_count"), counted(bank.accounts, kind.index), kind.most)}</dd></div>{/if}
            <div><dt>{t("price")}{#if kind?.price}<em>{t(kind.price.cash ? "from_cash" : "from_bank")}</em>{/if}</dt><dd>{kind?.price ? money(kind.price.count) : t("free")}</dd></div>
          </dl>
        {/if}
      {/if}
    </div>
  {/key}
  <footer>
    <Said {line} />
    {#if asking === "close"}
      <Sure text={closeText} yes={t(both ? "do_ask" : "do_close")} no={t("keep")} run={() => run("closeAccount")} back={() => (asking = null)} />
    {:else if asking === "leave"}
      <Sure text={t("leave_sure")} yes={t("do_leave")} run={() => run("leave")} back={() => (asking = null)} />
    {:else}
      {#if mode === "settings"}
        {#if bank.rules.close && (account?.closing === "mine" || account?.closing === "ready")}<button type="button" class="act" disabled={bank.busy} onclick={() => run("keep")}>{t("stay")}</button>{/if}
        {#if mayLeave}<button type="button" class="act" onclick={() => ((asking = "leave"), (said = null))}>{t("leave")}</button>{/if}
        {#if mayClose && account.closing !== "mine"}<button type="button" class="act" onclick={() => ((asking = "close"), (said = null))}>{t("close_account")}</button>{/if}
      {/if}
      {#if mode !== "transfer" || goal}
        <div class="last">
          {#if !moves && leave}<button type="button" class="act" class:wide={mode === "settings" && !change} onclick={leave}>{t("back")}</button>{/if}
          {#if way === "hold"}
            <Hold label={button} seconds={bank.features.confirm?.seconds ?? 1.2} disabled={!ready} {begin} finish={() => go(true)} early={hint} />
          {:else if mode !== "settings" || change}
            {#if typing}
              <button type="button" class="act back" aria-label={t("back")} onclick={() => ((typing = false), (code = ""))}><Icon name="left" size={16} /></button>
              <input class="field code" type="password" inputmode="numeric" autocomplete="off" placeholder={t("pin")} aria-label={t("pin_ask")} value={code} use:focus in:dissolve oninput={(e) => (code = e.currentTarget.value = e.currentTarget.value.replace(/\D/g, "").slice(0, pinSize))} />
            {/if}
            <button type="submit" class="act go" disabled={!ready || (typing && code.length !== pinSize)}>{button}</button>
          {/if}
        </div>
      {/if}
    {/if}
  </footer>
</form>

<style>
  form {
    flex: 1 1 0;
    min-height: 0;
    display: flex;
    flex-direction: column;
  }
  .inner {
    flex: 1 1 0;
    min-height: 0;
    display: flex;
    flex-direction: column;
    gap: calc(10 * var(--u));
  }
  .inner.tall {
    position: relative;
    margin: 0 calc(-4 * var(--u)) calc(8 * var(--u));
    padding: 0 calc(4 * var(--u));
    overflow-y: auto;
  }
  .inner.tall > :global(*) {
    flex-shrink: 0;
  }
  .inner.tall:global([data-more="true"]) {
    -webkit-mask-image: linear-gradient(#000 calc(100% - 44 * var(--u)), transparent);
    mask-image: linear-gradient(#000 calc(100% - 44 * var(--u)), transparent);
  }
  .quick {
    display: grid;
    grid-template-columns: repeat(3, 1fr);
    gap: calc(8 * var(--u));
  }
  .quick button {
    height: calc(44 * var(--u));
    border: 0;
    border-radius: 999px;
    background: var(--glass-card);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.07), inset 0 calc(1 * var(--u)) 0 rgba(255, 255, 255, 0.1);
    font-family: var(--font-head);
    font-size: calc(14 * var(--u));
    font-weight: 600;
    color: var(--text);
    cursor: pointer;
    transition:
      box-shadow var(--dur-fast) var(--ease),
      background-color var(--dur-fast) var(--ease),
      opacity var(--dur-fast) var(--ease);
  }
  .quick.tall button {
    height: calc(62 * var(--u));
    font-size: calc(15.5 * var(--u));
  }
  .quick button:hover:not(:disabled):not(.on) {
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(var(--accent-rgb), 0.55);
  }
  .quick button.on {
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--accent);
    background: rgba(var(--accent-rgb), 0.24);
  }
  .quick button:disabled {
    opacity: 0.38;
    cursor: default;
  }
  dl {
    margin: auto calc(2 * var(--u)) 0;
    font-size: calc(13 * var(--u));
  }
  dl div {
    display: flex;
    justify-content: space-between;
    gap: calc(12 * var(--u));
    line-height: 1.9;
  }
  dt {
    color: var(--muted);
  }
  dt em {
    margin-left: calc(6 * var(--u));
    font-style: normal;
    color: var(--faint);
  }
  dd {
    margin: 0;
    font-family: var(--font-head);
    font-weight: 600;
  }
  .kinds {
    display: grid;
    grid-template-columns: repeat(auto-fit, minmax(calc(120 * var(--u)), 1fr));
    gap: calc(6 * var(--u));
  }
  .kinds .on {
    background: rgba(var(--accent-rgb), 0.24);
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--accent);
  }
  footer {
    flex-shrink: 0;
    display: grid;
    gap: calc(8 * var(--u));
  }
  dl.mine {
    margin-top: 0;
  }
  dl.mine dt {
    flex-shrink: 0;
  }
  .long {
    text-align: right;
    font-size: calc(12.5 * var(--u));
    line-height: 1.6;
    padding-top: calc(2 * var(--u));
  }
  .wait {
    font-size: calc(13 * var(--u));
    line-height: 1.6;
    color: var(--text-2);
  }
  .last {
    display: flex;
    gap: calc(8 * var(--u));
  }
  .go {
    flex: 1 1 0;
    height: calc(46 * var(--u));
    font-size: calc(15 * var(--u));
  }
  .wide {
    flex: 1 1 0;
  }
  .last .act:not(.go) {
    height: calc(46 * var(--u));
  }
  .last .back {
    width: calc(46 * var(--u));
    padding: 0;
  }
  .code {
    flex: 1.4 1 0;
    min-width: 0;
    height: calc(46 * var(--u));
  }
  .hears {
    display: grid;
    gap: calc(6 * var(--u));
    font-size: calc(12 * var(--u));
    line-height: 1.5;
    color: var(--muted);
  }
  .hears .faint {
    color: var(--muted);
  }
  @media (prefers-reduced-motion: reduce) {
    .quick button {
      transition: none;
    }
  }
</style>
