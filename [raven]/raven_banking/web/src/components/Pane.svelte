<script>
  import { tick, untrack } from "svelte";
  import Icon from "./Icon.svelte";
  import Card from "./Card.svelte";
  import Look from "./Look.svelte";
  import Recipient from "./Recipient.svelte";
  import { bank, chosen, money, send, sumOf, t, whyText } from "../lib/bank.svelte.js";
  import { digits, fill, num } from "../lib/format.js";
  import { dissolve } from "../lib/motion.js";
  import { counted } from "../lib/rules.js";

  let { mode, account, brief = false, leave = null } = $props();

  let typed = $state("");
  let to = $state(null);
  let note = $state("");
  let name = $state("");
  let color = $state(1);
  let kindIndex = $state(null);
  let closing = $state(false);
  let said = $state(null);
  let field = $state();
  let timer = 0;

  const number = $derived(account?.number);
  const moves = $derived(["deposit", "withdraw", "transfer"].includes(mode));
  const amount = $derived(Number(typed) || 0);
  const sum = $derived(moves ? sumOf(mode, amount, account) : null);
  const why = $derived(moves ? whyText(sum) : "");
  const kind = $derived(bank.kinds.find((k) => k.index === kindIndex) ?? bank.kinds[0]);
  const full = $derived(mode === "create" && kind && kind.most > 0 && counted(bank.accounts, kind.index) >= kind.most);
  const poor = $derived(mode === "create" && kind?.price && (kind.price.cash ? bank.cash : (bank.accounts.find((a) => a.main)?.balance ?? Infinity)) < kind.price.count);
  const ready = $derived(!bank.busy && (moves ? !sum.why && (mode !== "transfer" || (to && to.number !== account?.number)) : mode === "create" ? kind && !full && !poor : name.trim() !== account?.own || color !== account?.color));
  const amounts = $derived(moves ? bank.quick.slice(0, 5) : []);
  const face = $derived(
    mode === "create"
      ? { name: name.trim() || kind?.label, color, balance: 0, text: bank.format.replaceAll("#", "0") }
      : { ...account, name: name.trim() || account?.label, color },
  );
  const rule = $derived(bank.rules[mode] || {});
  const limit = $derived(moves && rule.most ? fill(t("most_once"), money(rule.most)) : moves && rule.day ? fill(t("most_day"), money(rule.day)) : "");
  const line = $derived(said ?? (why ? { text: why, bad: true } : full ? { text: t("full"), bad: true } : poor ? { text: t(kind.price.cash ? "no_cash" : "no_money"), bad: true } : null));

  $effect(() => {
    const editing = mode === "settings";
    void number;
    untrack(() => {
      typed = "";
      closing = false;
      said = null;
      name = editing ? (chosen()?.own ?? "") : "";
      color = editing ? (chosen()?.color ?? 1) : (bank.kinds[0]?.color ?? 1);
    });
  });

  $effect(() => {
    if (mode === "deposit" || mode === "withdraw") tick().then(() => field?.focus());
  });

  function put(value) {
    typed = value > 0 ? String(value) : "";
    said = null;
    field?.focus();
  }

  function say(answer) {
    clearTimeout(timer);
    said = answer.text ? { text: answer.text, bad: !answer.ok } : null;
    timer = setTimeout(() => (said = null), 6000);
  }

  function type(e) {
    const node = e.currentTarget;
    const after = node.value.slice(node.selectionEnd).replace(/\D/g, "").length;
    typed = digits(node.value);
    said = null;
    const text = typed ? num(typed) : "";
    node.value = text;
    let place = text.length;
    for (let left = after; left > 0 && place > 0; place -= 1) if (/\d/.test(text[place - 1])) left -= 1;
    node.setSelectionRange(place, place);
  }

  async function submit(e) {
    e?.preventDefault();
    if (!ready) return;
    const own = number;
    const did = mode;
    const target = to?.number;
    let answer;
    if (moves) answer = await send(mode, { number: own, amount, to: to?.number, note: note.trim() || undefined });
    else if (mode === "create") answer = await send("create", { kind: kind.index, color, name: name.trim() || undefined });
    else answer = await send("settings", { number: own, color, name: name.trim() || undefined });
    if (answer.ok && did === "transfer" && to?.number === target) {
      to = null;
      note = "";
    }
    if (answer.ok && did === mode && (did === "create" || own === number)) {
      if (did === "create") name = "";
      typed = "";
      if (did === "deposit" || did === "withdraw") tick().then(() => field?.focus());
    }
    say(answer);
  }

  async function shut() {
    const answer = await send("closeAccount", { number: account.number });
    closing = false;
    say(answer);
  }

  const button = $derived(
    moves ? fill(t(`do_${mode}`), amount > 0 ? money(amount) : "").trim() : t(mode === "create" ? "do_open" : "save"),
  );
</script>

<form onsubmit={submit} autocomplete="off">
  {#key mode}
    <div class="inner" in:dissolve>
      {#if moves}
        {#if mode === "transfer"}<Recipient bind:to {account} onpick={() => field?.focus()} />{/if}
        {#if mode !== "transfer" || to}
          <label class="amount" class:bad={why} style="--fit:{typed.length > 10 ? 25 : typed.length > 7 ? 31 : 38}">
            <span>{t("amount")}</span>
            <span class="big"><i class:on={typed}>{bank.currency}</i><span class="fit"><u>{typed ? num(typed) : "0"}</u><input bind:this={field} inputmode="numeric" maxlength="16" placeholder="0" aria-label={t("amount")} value={typed ? num(typed) : ""} oninput={type} /></span></span>
            <em>{why ? "" : limit}</em>
          </label>
          <div class="quick" class:tall={brief && mode !== "transfer"}>
            {#each amounts as value (value)}
              <button type="button" class:on={amount === value} disabled={Boolean(sumOf(mode, value, account).why)} onclick={() => put(value)}>{num(value)}</button>
            {/each}
            <button type="button" class:on={amount > 0 && amount === sum.most} disabled={!(sum.most > 0)} onclick={() => put(sum.most)}>{t("most")}</button>
          </div>
          {#if mode === "transfer" && !brief}
            <input class="field" maxlength={bank.noteMost} placeholder={t("note")} aria-label={t("note")} bind:value={note} />
          {/if}
          <dl>
            <div><dt>{t("fee")}</dt><dd>{sum.fee > 0 ? money(sum.fee) : t("no_fee")}</dd></div>
            <div><dt>{t("after")}</dt><dd>{money(sum.why ? (account?.balance ?? 0) : sum.after)}</dd></div>
          </dl>
        {/if}
      {:else}
        <h2>{t(mode === "create" ? "new" : "settings")}</h2>
        <Card account={face} plain />
        {#if mode === "create" && bank.kinds.length > 1}
          <div class="kinds">
            {#each bank.kinds as entry (entry.index)}
              <button type="button" class="act" class:on={kind === entry} onclick={() => ((kindIndex = entry.index), (color = entry.color))}>{entry.label}</button>
            {/each}
          </div>
        {/if}
        <Look bind:name bind:color label={mode === "create" ? kind?.label : account?.label} />
        {#if mode === "create"}
          <dl>
            {#if kind?.most > 0}<div><dt>{kind.label}</dt><dd>{fill(t("new_count"), counted(bank.accounts, kind.index), kind.most)}</dd></div>{/if}
            <div><dt>{t("price")}{#if kind?.price}<em>{t(kind.price.cash ? "from_cash" : "from_bank")}</em>{/if}</dt><dd>{kind?.price ? money(kind.price.count) : t("free")}</dd></div>
          </dl>
        {/if}
      {/if}
    </div>
  {/key}
  <footer>
    <p class:bad={line?.bad} class:in={line} role="status">{#if line}<Icon name={line.bad ? "alert" : "check"} size={16} /><span>{line.text}</span>{/if}</p>
    {#if closing}
      <div class="sure" in:dissolve>
        <span>{account.balance > 0 ? fill(t("close_sure"), money(account.balance)) : t("close_empty")}</span>
        <button type="button" class="act bad" disabled={bank.busy} onclick={shut}>{t("do_close")}</button>
        <button type="button" class="act" onclick={() => (closing = false)}>{t("keep")}</button>
      </div>
    {:else}
      {#if mode === "settings" && bank.rules.close && !account?.main}
        <button type="button" class="act" onclick={() => ((closing = true), (said = null))}>{t("close_account")}</button>
      {/if}
      {#if mode !== "transfer" || to}
        <div class="last">
          {#if !moves && leave}<button type="button" class="act" onclick={leave}>{t("back")}</button>{/if}
          <button type="submit" class="act go" disabled={!ready}>{button}</button>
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
  .amount {
    display: grid;
    justify-items: center;
    padding: calc(12 * var(--u)) calc(10 * var(--u)) calc(9 * var(--u));
    border-radius: calc(10 * var(--u));
    background: var(--glass-card);
    box-shadow: var(--hi), 0 0 0 calc(1 * var(--u)) var(--line);
    font-size: calc(12.5 * var(--u));
    line-height: 1.5;
    color: var(--muted);
    cursor: text;
    transition: box-shadow var(--dur-fast) var(--ease);
  }
  .amount:focus-within {
    box-shadow: var(--hi), 0 0 0 calc(1 * var(--u)) var(--accent-line);
  }
  .amount.bad {
    box-shadow: var(--hi), 0 0 0 calc(1 * var(--u)) rgba(var(--red-rgb), 0.5);
  }
  .amount em {
    min-height: 1.5em;
    font-style: normal;
    font-size: calc(12 * var(--u));
  }
  .big {
    display: flex;
    align-items: center;
    justify-content: center;
    height: calc(52 * var(--u));
    font-family: var(--font-head);
    font-size: calc(var(--fit) * var(--u));
    font-weight: 600;
    letter-spacing: -0.015em;
  }
  .big i {
    font-style: normal;
    color: var(--faint);
  }
  .big i.on {
    color: var(--text);
  }
  .fit {
    position: relative;
  }
  .fit u {
    visibility: hidden;
    text-decoration: none;
    font-variant-numeric: tabular-nums;
  }
  .fit input {
    position: absolute;
    left: 0;
    top: 0;
    width: calc(100% + 8 * var(--u));
    height: 100%;
    padding: 0;
    border: 0;
    background: none;
    color: var(--text);
    font: inherit;
    letter-spacing: inherit;
    font-variant-numeric: tabular-nums;
    caret-color: var(--accent);
    user-select: text;
  }
  .fit input::placeholder {
    color: var(--faint);
  }
  .quick {
    display: grid;
    grid-template-columns: repeat(3, 1fr);
    gap: calc(8 * var(--u));
  }
  .quick button {
    height: calc(44 * var(--u));
    border: 0;
    border-radius: calc(10 * var(--u));
    background: var(--glass-card);
    box-shadow: var(--hi), 0 0 0 calc(1 * var(--u)) var(--line);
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
    background-color: rgba(255, 255, 255, 0.05);
    box-shadow: var(--hi), 0 0 0 calc(1 * var(--u)) var(--line-strong);
  }
  .quick button.on {
    background-color: var(--accent-soft);
    box-shadow: var(--hi), 0 0 0 calc(1 * var(--u)) var(--accent-line);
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
    background: var(--accent-soft);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--accent-line);
  }
  footer {
    flex-shrink: 0;
    display: grid;
    gap: calc(8 * var(--u));
  }
  p {
    display: flex;
    gap: calc(8 * var(--u));
    margin: 0;
    font-size: calc(13 * var(--u));
    line-height: 1.5;
    color: var(--money);
    opacity: 0;
    transition: opacity var(--dur) var(--ease);
  }
  p :global(svg) {
    margin-top: calc(2 * var(--u));
  }
  p.in {
    opacity: 1;
  }
  p.bad {
    color: #ff9c9c;
  }
  .sure {
    display: grid;
    gap: calc(8 * var(--u));
    font-size: calc(13 * var(--u));
    line-height: 1.55;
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
  .last .act:not(.go) {
    height: calc(46 * var(--u));
  }
  @media (prefers-reduced-motion: reduce) {
    .amount,
    .quick button,
    p {
      transition: none;
    }
  }
</style>
