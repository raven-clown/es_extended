<script>
  import { untrack } from "svelte";
  import Icon from "../Icon.svelte";
  import Head from "../Head.svelte";
  import History from "../History.svelte";
  import Pane from "../Pane.svelte";
  import Segmented from "../Segmented.svelte";
  import SubtleNumber from "../SubtleNumber.svelte";
  import Events from "./Events.svelte";
  import Members from "./Members.svelte";
  import Overview from "./Overview.svelte";
  import Payall from "./Payall.svelte";
  import Person from "./Person.svelte";
  import Schedules from "./Schedules.svelte";
  import Wallet from "./Wallet.svelte";
  import { bank, chosen, look, money, t, tabsOf, viewOf, want } from "../../lib/bank.svelte.js";

  let { close } = $props();

  const account = $derived(chosen());
  const offered = $derived(["deposit", "withdraw", "transfer"].filter((name) => bank.rules[name]));
  const moves = $derived(offered.filter((name) => !account?.can || account.can[name]));
  const number = $derived(account?.number);
  const book = $derived(bank.history[account?.number]);
  const members = $derived(bank.rules.members && account?.many);
  const tabs = $derived(tabsOf(account));
  const view = $derived(viewOf(account));
  const graph = $derived(view === "history" && !(book?.ready && !book.count));
  const team = $derived(bank.people[number]);

  let wanted = $state("deposit");
  let who = $state(null);
  const row = $derived(who === null ? null : (typeof who === "string" ? team?.grades.find((entry) => `g${entry.grade}` === who) : team?.rows.find((entry) => entry.uid === who)) ?? null);
  const paying = $derived(view === "members" && bank.features.payAll && bank.rules.transfer && account.job && account.can.people && account.can.transfer);
  const settle = $derived(bank.rules.settings || members);
  const forms = $derived([...moves, settle && "settings", bank.kinds.length && "create", view === "members" && account.invite && "invite", view === "members" && row && "person", paying && "payall"].filter(Boolean));
  const mode = $derived(forms.includes(wanted) ? wanted : (moves[0] ?? null));
  const columns = $derived([302, tabs.length && 520, (offered.length || mode) && 348].filter(Boolean).map((wide) => `calc(${wide} * var(--u))`).join(" "));

  $effect(() => {
    want(number);
  });

  $effect(() => {
    void number;
    void view;
    untrack(look);
  });

  function choose(number) {
    bank.chosen = number;
    who = null;
    if (!offered.includes(wanted)) wanted = offered[0];
  }

  function turn(name) {
    bank.view = name;
    who = null;
    if (wanted === "invite" || wanted === "person" || wanted === "payall") wanted = offered[0];
  }

  function pick(entry) {
    who = entry.grade !== undefined ? `g${entry.grade}` : entry.uid;
    wanted = "person";
  }

  const back = () => {
    who = null;
    wanted = offered[0];
  };
</script>

<div class="frame r-win r-lit">
  <Head icon="bank" title={bank.title} {close}>{t("cash")} <b><SubtleNumber value={bank.cash} format={money} /></b></Head>
  <div class="body" style="grid-template-columns:{columns}">
    <Wallet {choose} creating={mode === "create"} create={() => (wanted = "create")} edit={() => (wanted = "settings")} />
    {#if tabs.length}
      <div class="middle" class:whole={!graph}>
        {#if graph}<Overview {book} {account} />{/if}
        <section class="pane">
          <div class="head">
            {#if tabs.length > 1}<Segmented small items={tabs.map((name) => ({ name, label: t(name) }))} value={view} onchange={turn} />{:else}<h2>{t(view)}</h2>{/if}
            {#if view === "members" && account.invite}<button type="button" class="act add" class:on={mode === "invite"} onclick={() => ((who = null), (wanted = "invite"))}><Icon name="plus" size={14} />{t("invite")}</button>{/if}
          </div>
          {#if view === "members"}<Members {account} book={team} chosen={mode === "person" ? who : null} choose={pick} pay={paying ? () => ((who = null), (wanted = "payall")) : null} paying={mode === "payall"} />
          {:else if view === "events"}<Events {account} book={bank.events[number]} />
          {:else if view === "schedules"}<Schedules {account} book={bank.schedules[number]} />
          {:else}<History {book} number={account?.number} />{/if}
        </section>
      </div>
    {/if}
    {#if offered.length || mode}
      <section class="pane">
        {#if moves.includes(mode)}
          <Segmented items={moves.map((name) => ({ name, label: t(name), icon: name }))} value={mode} onchange={(name) => (wanted = name)} />
        {/if}
        {#if mode === "invite" || mode === "person"}
          <Person {account} who={mode === "person" ? row : null} give={team?.give ?? null} leave={back} />
        {:else if mode === "payall"}
          <Payall {account} leave={back} />
        {:else if mode}
          <Pane {mode} {account} leave={moves.length ? back : null} />
        {:else}
          <p>{account?.why ?? t("look_only")}</p>
        {/if}
      </section>
    {/if}
  </div>
</div>

<style>
  .body {
    height: calc(676 * var(--u));
    display: grid;
    grid-template-rows: minmax(0, 1fr);
    gap: calc(12 * var(--u));
  }
  .middle {
    min-width: 0;
    display: grid;
    grid-template-rows: calc(362 * var(--u)) minmax(0, 1fr);
    gap: calc(12 * var(--u));
  }
  .add {
    height: calc(32 * var(--u));
    padding: 0 calc(13 * var(--u));
    font-size: calc(12.5 * var(--u));
  }
  .add.on {
    background: rgba(var(--accent-rgb), 0.24);
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--accent);
  }
  p {
    margin: auto;
    max-width: calc(240 * var(--u));
    text-align: center;
    font-size: calc(13.5 * var(--u));
    line-height: 1.6;
    color: var(--muted);
  }
  .middle.whole {
    grid-template-rows: minmax(0, 1fr);
  }
</style>
