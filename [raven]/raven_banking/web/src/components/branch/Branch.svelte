<script>
  import Icon from "../Icon.svelte";
  import SubtleNumber from "../SubtleNumber.svelte";
  import Accounts from "./Accounts.svelte";
  import History from "./History.svelte";
  import Pane from "./Pane.svelte";
  import { bank, chosen, money, read, t } from "../../lib/bank.svelte.js";
  import { rgb } from "../../lib/format.js";

  let { close } = $props();

  const modes = $derived(["deposit", "withdraw", "transfer", "settings"].filter((name) => bank.rules[name]));
  const account = $derived(chosen());
  const book = $derived(bank.history[account?.number]);
  const tone = $derived(rgb(bank.colors[(account?.color ?? 1) - 1]?.hex));

  let wanted = $state("transfer");
  let copied = $state(false);
  const mode = $derived(wanted === "create" && bank.kinds.length ? "create" : modes.includes(wanted) ? wanted : (modes[0] ?? null));

  $effect(() => {
    const number = account?.number;
    copied = false;
    if (number && !bank.history[number]) read(number);
  });

  function choose(number) {
    bank.chosen = number;
    if (wanted === "create") wanted = modes.includes("transfer") ? "transfer" : modes[0];
  }

  function copy() {
    const field = document.createElement("textarea");
    field.value = account.text;
    document.body.append(field);
    field.select();
    document.execCommand("copy");
    field.remove();
    copied = true;
  }
</script>

<div class="frame" style="--tone:{tone}">
  <div class="window">
    <Accounts {choose} creating={mode === "create"} create={() => (wanted = "create")} />
    <section class="desk">
      <header>
        <div class="who">
          <div class="name">
            <span class="title">{account?.name ?? ""}</span>
            <button type="button" class="number" onclick={copy} aria-label={t("copy")}>
              {account?.text ?? ""}
              <Icon name={copied ? "check" : "copy"} size={13} />
            </button>
          </div>
          <div class="sum">{#key account?.number}<SubtleNumber value={account?.balance ?? 0} format={money} />{/key}</div>
          <div class="month" class:in={book?.ready && book.into !== null && !book.error}>
            <span>{t("in_month")} <b>{money(book?.into ?? 0)}</b></span>
            <span>{t("out_month")} <b>{money(book?.out ?? 0)}</b></span>
          </div>
        </div>
        <nav>
          {#each modes as name (name)}
            <button type="button" class="act" class:main={mode === name} aria-pressed={mode === name} onclick={() => (wanted = name)}><Icon {name} />{t(name)}</button>
          {/each}
          <button type="button" class="act shut" onclick={() => close()} aria-label={t("close")}><Icon name="x" /></button>
        </nav>
      </header>
      <div class="body">
        {#if bank.rules.history}<History {book} number={account?.number} />{:else}<div></div>{/if}
        {#if mode}<Pane {mode} {account} />{/if}
      </div>
    </section>
  </div>
</div>

<style>
  .frame {
    padding: calc(6 * var(--u));
    border-radius: calc(9 * var(--u));
    background: var(--frame);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--frame-ring);
  }
  .window {
    width: calc(1390 * var(--u));
    height: calc(800 * var(--u));
    display: grid;
    grid-template-columns: calc(302 * var(--u)) minmax(0, 1fr);
    grid-template-rows: minmax(0, 1fr);
    border-radius: calc(5 * var(--u));
    background: linear-gradient(180deg, #131722, #0e111a);
    overflow: hidden;
  }
  .desk {
    min-width: 0;
    display: grid;
    grid-template-rows: calc(174 * var(--u)) minmax(0, 1fr);
  }
  header {
    position: relative;
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: calc(24 * var(--u));
    padding: 0 calc(24 * var(--u)) 0 calc(28 * var(--u));
    background: linear-gradient(100deg, rgba(var(--tone), 0.46) 0%, rgba(var(--tone), 0.2) 45%, rgba(var(--tone), 0) 100%);
  }
  .who {
    min-width: 0;
  }
  .name {
    display: flex;
    align-items: center;
    gap: calc(12 * var(--u));
  }
  .title {
    max-width: calc(280 * var(--u));
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font-size: calc(16 * var(--u));
    line-height: 1.6;
    color: var(--text);
  }
  .number {
    display: inline-flex;
    align-items: center;
    gap: calc(7 * var(--u));
    height: calc(26 * var(--u));
    padding: 0 calc(9 * var(--u));
    border: 0;
    border-radius: calc(4 * var(--u));
    background: rgba(0, 0, 0, 0.2);
    font-size: calc(13 * var(--u));
    color: rgba(255, 255, 255, 0.76);
    cursor: pointer;
    transition: background-color var(--dur-fast) var(--ease);
  }
  .number:hover {
    background: rgba(0, 0, 0, 0.34);
  }
  .sum {
    font-family: var(--font-head);
    font-size: calc(48 * var(--u));
    font-weight: 600;
    line-height: 1.25;
    letter-spacing: -0.02em;
    white-space: nowrap;
  }
  .month {
    display: flex;
    gap: calc(18 * var(--u));
    font-size: calc(13.5 * var(--u));
    color: rgba(255, 255, 255, 0.68);
    opacity: 0;
    transition: opacity var(--dur) var(--ease);
  }
  .month.in {
    opacity: 1;
  }
  .month b {
    font-weight: 500;
    color: var(--text);
  }
  nav {
    flex-shrink: 0;
    display: flex;
    gap: calc(9 * var(--u));
  }
  .shut {
    width: calc(44 * var(--u));
    padding: 0;
    color: var(--text-2);
  }
  .body {
    min-height: 0;
    display: grid;
    grid-template-columns: minmax(0, 1fr) calc(314 * var(--u));
    grid-template-rows: minmax(0, 1fr);
    gap: calc(18 * var(--u));
    padding: calc(18 * var(--u)) calc(20 * var(--u)) calc(20 * var(--u)) calc(16 * var(--u));
  }
  @media (prefers-reduced-motion: reduce) {
    .month,
    .number {
      transition: none;
    }
  }
</style>
