<script>
  import { untrack } from "svelte";
  import Face from "../Face.svelte";
  import Icon from "../Icon.svelte";
  import Digits from "../Digits.svelte";
  import Recipient from "../Recipient.svelte";
  import Said from "../Said.svelte";
  import Sure from "../Sure.svelte";
  import Rights from "./Rights.svelte";
  import { bank, dateOf, send, t } from "../../lib/bank.svelte.js";
  import { fill } from "../../lib/format.js";
  import { dissolve } from "../../lib/motion.js";
  import { limitWrong, mayGive, startOf } from "../../lib/people.js";
  import { more } from "../../lib/scroll.js";

  let { account, who = null, give = null, leave } = $props();

  let to = $state(null);
  let mask = $state(0);
  let once = $state(0);
  let day = $state(0);
  let days = $state(0);
  let endless = $state(false);
  let asking = $state(null);
  let said = $state(null);
  let timer = 0;

  const grade = $derived(who?.grade !== undefined);
  const key = $derived(`${account?.number}-${grade ? `g${who.grade}` : (who?.uid ?? "new")}`);
  const can = $derived(mayGive(account, bank.rights, give));
  const invited = $derived(who?.role === "invited");
  const wrong = $derived(!account?.equal && limitWrong(account, bank.rights, mask, once, day));
  const ends = $derived(who?.till && !days && !endless ? fill("%s %s", t("until_day"), dateOf(who.till)) : t("ends_never"));
  const same = $derived(who && mask === (who.rights ?? 0) && once === (who.once ?? 0) && day === (who.day ?? 0) && !days && !endless);
  const ready = $derived(!bank.busy && !same && !wrong && (grade || account?.equal || mask > 0) && (who || to));

  $effect(() => {
    void key;
    untrack(() => {
      const start = who ? { rights: who.rights ?? 0, once: who.once ?? 0, day: who.day ?? 0 } : startOf(account, bank.rights, give);
      ({ rights: mask, once, day } = start);
      days = 0;
      endless = false;
      to = null;
      asking = null;
      said = null;
    });
  });

  function say(answer) {
    clearTimeout(timer);
    said = answer.text ? { text: answer.text, bad: !answer.ok } : null;
    timer = setTimeout(() => (said = null), 6000);
  }

  async function submit(e) {
    e.preventDefault();
    if (!ready) return;
    const limits = { rights: mask, once, day };
    const mine = key;
    let answer;
    if (grade) answer = await send("grade", { number: account.number, grade: who.grade, ...limits });
    else if (who) answer = await send("member", { number: account.number, uid: who.uid, ...limits, days: days || (endless ? 0 : undefined) });
    else answer = await send("invite", { number: account.number, to: to.number, ...(account.equal ? {} : { ...limits, days }) });
    if (mine !== key) return;
    if (answer.ok) {
      days = 0;
      endless = false;
      if (!who) to = null;
    }
    say(answer);
  }

  async function run(name) {
    const mine = key;
    const answer = await send(name, { number: account.number, uid: who.uid });
    if (mine !== key) return;
    asking = null;
    if (answer.ok) leave();
    else say(answer);
  }
</script>

<form onsubmit={submit} autocomplete="off">
  {#key key}
    <div class="inner" use:more in:dissolve>
      {#if grade}
        <div class="top"><span class="ic"><Icon name="badge" size={18} /></span><span class="both"><b>{who.name}</b><em>{account.label}</em></span></div>
      {:else if who}
        <div class="top"><Face name={who.person} size={38} /><span class="both"><b>{who.person}</b><em>{invited ? t("role_invited") : who.till ? fill("%s %s", t("until_day"), dateOf(who.till)) : account.name}</em></span></div>
      {:else}
        <h2>{t("invite")}</h2>
        <Recipient bind:to {account} own={false} onpick={() => {}} />
      {/if}
      {#if who || to}
        {#if account.equal}
          <span class="hint">{t("invite_equal")}</span>
        {:else}
          <Rights bind:mask bind:once bind:day {can} bad={wrong} />
          {#if !grade}<Digits bind:value={days} label={t("ends")} hint={ends} most={3} top={365} />{/if}
          {#if who?.till && !days}<button type="button" class="act" class:on={endless} aria-pressed={endless} onclick={() => (endless = !endless)}>{t("no_end")}</button>{/if}
        {/if}
      {/if}
    </div>
  {/key}
  <footer>
    <Said line={said ?? (wrong ? { text: t("too_much_money"), bad: true } : null)} />
    {#if asking === "remove"}
      <Sure text={fill(t("remove_sure"), who.person)} yes={t(invited ? "take_back" : "remove")} run={() => run("remove")} back={() => (asking = null)} />
    {:else if asking === "owner"}
      <Sure text={fill(t("owner_sure"), who.person)} yes={t("do_owner")} run={() => run("owner")} back={() => (asking = null)} />
    {:else}
      {#if who && !grade}
        <div class="pair">
          <button type="button" class="act" onclick={() => (asking = "remove")}>{t(invited ? "take_back" : "remove")}</button>
          {#if !invited && account.role === "owner" && !account.job && !account.equal}<button type="button" class="act" onclick={() => (asking = "owner")}>{t("make_owner")}</button>{/if}
        </div>
      {/if}
      {#if (who && !account.equal) || to}
        <div class="last">
          <button type="button" class="act" onclick={() => (who ? leave() : (to = null))}>{t("back")}</button>
          <button type="submit" class="act go" disabled={!ready}>{t(who ? "save" : "do_invite")}</button>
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
    gap: calc(8 * var(--u));
  }
  .inner {
    flex: 1 1 0;
    min-height: 0;
    display: flex;
    flex-direction: column;
    gap: calc(12 * var(--u));
    margin: 0 calc(-2 * var(--u));
    padding: 0 calc(2 * var(--u)) calc(2 * var(--u));
    overflow-y: auto;
  }
  .inner > :global(*) {
    flex-shrink: 0;
  }
  .inner > :global(.people) {
    flex-shrink: 1;
  }
  .inner:global([data-more="true"]) {
    -webkit-mask-image: linear-gradient(#000 calc(100% - 30 * var(--u)), transparent);
    mask-image: linear-gradient(#000 calc(100% - 30 * var(--u)), transparent);
  }
  .top {
    display: flex;
    align-items: center;
    gap: calc(11 * var(--u));
    height: calc(42 * var(--u));
  }
  .ic {
    width: calc(38 * var(--u));
    height: calc(38 * var(--u));
    display: grid;
    place-items: center;
    border-radius: calc(10 * var(--u));
    background: rgba(255, 255, 255, 0.07);
    color: var(--text-2);
  }
  .both {
    flex: 1 1 0;
    min-width: 0;
  }
  b,
  em {
    display: block;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    line-height: 1.5;
  }
  b {
    font-family: var(--font-head);
    font-size: calc(15 * var(--u));
    font-weight: 600;
  }
  em {
    font-style: normal;
    font-size: calc(12 * var(--u));
    color: var(--muted);
  }
  .hint {
    font-size: calc(13 * var(--u));
    line-height: 1.6;
    color: var(--text-2);
  }
  footer {
    flex-shrink: 0;
    display: grid;
    gap: calc(8 * var(--u));
  }
  .pair {
    display: grid;
    grid-auto-flow: column;
    grid-auto-columns: 1fr;
    gap: calc(8 * var(--u));
  }
  .last {
    display: flex;
    gap: calc(8 * var(--u));
  }
  .last .act {
    height: calc(46 * var(--u));
  }
  .go {
    flex: 1 1 0;
    font-size: calc(15 * var(--u));
  }
</style>
