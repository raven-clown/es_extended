<script>
  import { tick, untrack } from "svelte";
  import Icon from "../Icon.svelte";
  import Look from "./Look.svelte";
  import Recipient from "./Recipient.svelte";
  import { bank, chosen, money, send, sumOf, t, whyText } from "../../lib/bank.svelte.js";
  import { digits, fill, num } from "../../lib/format.js";
  import { dissolve } from "../../lib/motion.js";
  import { counted } from "../../lib/rules.js";

  let { mode, account } = $props();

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
  const line = $derived(said ?? (why ? { text: why, bad: true } : poor ? { text: t(kind.price.cash ? "no_cash" : "no_money"), bad: true } : null));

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
    let answer;
    if (moves) answer = await send(mode, { number: own, amount, to: to?.number, note: note.trim() || undefined });
    else if (mode === "create") answer = await send("create", { kind: kind.index, color, name: name.trim() || undefined });
    else answer = await send("settings", { number: own, color, name: name.trim() || undefined });
    if (answer.ok && moves) {
      typed = "";
      if (mode === "transfer") {
        to = null;
        note = "";
      }
    }
    if (answer.ok && mode === "create") name = "";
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

<form class="pane" onsubmit={submit} autocomplete="off">
  {#key mode}
    <div class="inner" in:dissolve>
      <h3>{t(mode === "create" ? "new" : mode)}</h3>
      {#if moves}
        {#if mode === "transfer"}<Recipient bind:to {account} onpick={() => field?.focus()} />{/if}
        {#if mode !== "transfer" || to}
          <label class="cap" for="amount">{t("amount")}</label>
          <div class="amount" class:bad={why}>
            <span>{bank.currency}</span>
            <input id="amount" bind:this={field} inputmode="numeric" maxlength="16" placeholder="0" value={typed ? num(typed) : ""} oninput={type} />
            <button type="button" onclick={() => ((typed = String(sum.most || "")), (said = null))}>{t("most")}</button>
          </div>
          {#if mode === "transfer"}
            <label class="cap" for="note">{t("note")}<em>{t("optional")}</em></label>
            <input id="note" class="field" maxlength={bank.noteMost} placeholder={t("note_hint")} bind:value={note} />
          {/if}
          <dl>
            {#if mode === "deposit"}<div><dt>{t("cash")}</dt><dd>{money(bank.cash)}</dd></div>{/if}
            <div><dt>{t("fee")}</dt><dd>{sum.fee > 0 ? money(sum.fee) : t("no_fee")}</dd></div>
            <div><dt>{t("after")}</dt><dd>{money(sum.why ? (account?.balance ?? 0) : sum.after)}</dd></div>
          </dl>
        {/if}
      {:else}
        {#if mode === "create" && bank.kinds.length > 1}
          <span class="cap">{t("kind")}</span>
          <div class="kinds">
            {#each bank.kinds as entry (entry.index)}
              <button type="button" class="act" class:main={kind === entry} onclick={() => ((kindIndex = entry.index), (color = entry.color))}>{entry.label}</button>
            {/each}
          </div>
        {/if}
        <Look bind:name bind:color label={mode === "create" ? kind?.label : account?.label} />
        {#if mode === "create"}
          <dl>
            <div><dt>{t("price")}</dt><dd>{kind?.price ? money(kind.price.count) : t("free")}{#if kind?.price}<em>{t(kind.price.cash ? "from_cash" : "from_bank")}</em>{/if}</dd></div>
            {#if kind?.most > 0}<div><dt>{kind.label}</dt><dd>{fill(t("new_count"), counted(bank.accounts, kind.index), kind.most)}</dd></div>{/if}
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
      {#if mode !== "transfer" || to}<button type="submit" class="act main go" disabled={!ready}>{button}</button>{/if}
    {/if}
  </footer>
</form>

<style>
  .pane {
    min-height: 0;
    display: flex;
    flex-direction: column;
    padding: calc(16 * var(--u)) calc(18 * var(--u)) calc(18 * var(--u));
    border-radius: calc(5 * var(--u));
    background: rgba(255, 255, 255, 0.045);
    box-shadow: var(--hi);
  }
  .inner {
    flex: 1 1 0;
    min-height: 0;
    display: flex;
    flex-direction: column;
  }
  h3 {
    margin: 0;
    font-family: var(--font-head);
    font-size: calc(20 * var(--u));
    font-weight: 600;
    line-height: 1.5;
  }
  .pane :global(.cap) {
    display: flex;
    justify-content: space-between;
    margin: calc(14 * var(--u)) 0 calc(6 * var(--u));
    font-size: calc(13.5 * var(--u));
    color: var(--muted);
  }
  em {
    font-style: normal;
    color: var(--faint);
  }
  .amount {
    display: flex;
    align-items: center;
    height: calc(58 * var(--u));
    padding: 0 calc(8 * var(--u)) 0 calc(14 * var(--u));
    border-radius: calc(4 * var(--u));
    background: rgba(4, 6, 11, 0.6);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--line);
    font-family: var(--font-head);
    font-size: calc(28 * var(--u));
    font-weight: 600;
    transition: box-shadow var(--dur-fast) var(--ease);
  }
  .amount:focus-within {
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--accent);
  }
  .amount.bad {
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) rgba(var(--red-rgb), 0.75);
  }
  .amount input {
    flex: 1 1 0;
    min-width: 0;
    padding: 0;
    border: 0;
    background: none;
    color: var(--text);
    font: inherit;
    font-variant-numeric: tabular-nums;
    letter-spacing: -0.01em;
    user-select: text;
  }
  .amount input::placeholder {
    color: var(--faint);
  }
  .amount button {
    height: calc(36 * var(--u));
    padding: 0 calc(12 * var(--u));
    border: 0;
    border-radius: calc(4 * var(--u));
    background: rgba(255, 255, 255, 0.08);
    color: var(--text-2);
    font-size: calc(13 * var(--u));
    cursor: pointer;
    transition: background-color var(--dur-fast) var(--ease);
  }
  .amount button:hover {
    background: rgba(255, 255, 255, 0.14);
  }
  dl {
    margin: calc(16 * var(--u)) 0 0;
    font-size: calc(14 * var(--u));
  }
  dl div {
    display: flex;
    justify-content: space-between;
    gap: calc(12 * var(--u));
    line-height: 1.95;
  }
  dt {
    color: var(--muted);
  }
  dd {
    margin: 0;
    font-weight: 500;
    text-align: right;
  }
  dd em {
    display: block;
    font-weight: 400;
    font-size: calc(12.5 * var(--u));
    line-height: 1.4;
    color: var(--muted);
  }
  .kinds {
    display: grid;
    gap: calc(6 * var(--u));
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
    font-size: calc(13.5 * var(--u));
    line-height: 1.5;
    color: #4fd19a;
    opacity: 0;
    transition: opacity var(--dur) var(--ease);
  }
  p :global(svg) {
    margin-top: calc(2 * var(--u));
  }
  p.in {
    opacity: 1;
    padding-bottom: calc(4 * var(--u));
  }
  p.bad {
    color: #ff9c9c;
  }
  .sure {
    display: grid;
    gap: calc(8 * var(--u));
    font-size: calc(13.5 * var(--u));
    line-height: 1.55;
    color: var(--text-2);
  }
  .sure span {
    padding-bottom: calc(4 * var(--u));
  }
  .go {
    height: calc(52 * var(--u));
    font-size: calc(16.5 * var(--u));
  }
  @media (prefers-reduced-motion: reduce) {
    .amount,
    p {
      transition: none;
    }
  }
</style>
