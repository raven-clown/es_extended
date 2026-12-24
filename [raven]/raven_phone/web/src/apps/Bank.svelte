<script>
  import { untrack } from "svelte";
  import Avatar from "../components/Avatar.svelte";
  import Empty from "../components/Empty.svelte";
  import Icon from "../components/Icon.svelte";
  import Page from "../components/Page.svelte";
  import Row from "../components/Row.svelte";
  import Sheet from "../components/Sheet.svelte";
  import Skeleton from "../components/Skeleton.svelte";
  import Share from "../components/share/Share.svelte";
  import Pay from "../components/bank/Pay.svelte";
  import Repeats from "../components/bank/Repeats.svelte";
  import Waits from "../components/bank/Waits.svelte";
  import Dues from "../components/due/Dues.svelte";
  import Shops from "../components/bank/Shops.svelte";
  import Slip from "../components/bank/Slip.svelte";
  import Stack from "../components/bank/Stack.svelte";
  import Ways from "../components/bank/Ways.svelte";
  import { account, bank, books, byNumber, canPay, dateOf, loadBank, money, nameOf, readBook, reopen } from "../lib/bank.svelte.js";
  import { copyText } from "../lib/copy.js";
  import { dues, openSum, reopenDues } from "../lib/dues.svelte.js";
  import { byDay } from "../lib/money.js";
  import { fold, ms } from "../lib/motion.js";
  import { can, change, number, phone, say, t } from "../lib/phone.svelte.js";
  import { clockOf } from "../lib/rules.js";
  import { canShop } from "../lib/shops.svelte.js";

  let { active } = $props();
  let picking = $state(false);
  let to = $state(null);
  let slip = $state(null);
  let sharing = $state(false);
  let listing = $state(false);
  let judging = $state(false);
  let shopping = $state(false);
  let owing = $state(null);

  const here = $derived(active && phone.shown && !phone.locked);
  const book = $derived(bank.at ? books[bank.at] : null);
  const waiting = $derived((can("approvals") && bank.waits?.length) || 0);
  const days = $derived(byDay(book?.rows || []));

  let seen = false;
  $effect(() => {
    const stale = bank.stale;
    if (!here) seen = false;
    else if (!seen) {
      seen = true;
      untrack(reopen);
      untrack(reopenDues);
    } else if (stale) untrack(loadBank);
  });
  $effect(() => {
    if (owing && !phone.dues) owing = null;
    else if (here && dues.stale && !owing) untrack(reopenDues);
  });
  $effect(() => {
    if (here && bank.at && (!book || book.stale)) readBook(bank.at);
  });
  $effect(() => {
    if (phone.go?.id !== "bank" || phone.go.page !== "dues") return;
    owing = { at: phone.go.data?.id || null, seq: phone.go.seq };
    phone.go = null;
  });
  $effect(() => {
    if (phone.go?.id !== "bank" || phone.go.page === "dues" || !bank.accounts) return;
    const { page, data } = $state.snapshot(phone.go);
    phone.go = null;
    slip = null;
    picking = false;
    to = page !== "pay" || !canPay() ? null
      : data?.account ? { by: "account", value: data.account, name: data.name, picture: data.picture, amount: data.amount }
      : data?.number && bank.phones ? { by: "phone", value: data.number, name: data.name, picture: data.picture } : null;
    shopping = page === "shops" && canShop();
    if (page === "account" && byNumber(data?.number)) {
      bank.at = data.number;
      if (books[bank.at]) books[bank.at].stale = true;
    }
  });

  // The next rows come before the end of the list is reached
  function further(node) {
    const eye = new IntersectionObserver((list) => list[0].isIntersecting && readBook(bank.at, true), { root: node.closest(".scroll"), rootMargin: "300px" });
    eye.observe(node);
    return { destroy: () => eye.disconnect() };
  }

  function dayText(at) {
    const gone = Math.round((new Date(phone.now).setHours(0, 0, 0, 0) - at) / 86400000);
    if (gone === 0) return t("today");
    if (gone === 1) return t("yesterday");
    return new Date(at).toLocaleDateString(t("date_locale"), { weekday: "short", day: "numeric", month: "short" });
  }
  const titleOf = (r) => (r.kind === "transfer" ? r.person || (r.number ? account(r.number) : "") : "") || (r.kind === "script" && r.note) || t(`bank_kind_${r.kind}`);
  const subOf = (r) => [clockOf(r.at * 1000, phone.settings.hour24 !== false), r.kind === "script" ? null : r.note || r.place].filter(Boolean).join("  ");
  const covered = $derived(phone.settings?.cover);

  // The page of what was done covers the way there, which leaves unseen
  function leaveWay() {
    const was = to;
    setTimeout(() => {
      if (to !== was) return;
      to = null;
      picking = false;
    }, ms("page"));
  }
  function done(value) {
    leaveWay();
    if (value.repeats) {
      say(value.waiting ? t("bank_waiting") : value.next ? t("repeat_set", dateOf(value.next)) : t("bank_sent"));
      bank.at = value.own;
      listing = value.next > 0;
    } else if (can("slip")) slip = { ...value, fresh: true };
    else say(t(value.waiting ? "bank_waiting" : "bank_sent"));
  }
  function again() {
    const { row } = slip;
    slip = null;
    to = { by: "account", value: row.number, name: row.person };
  }
  function copy(value) {
    copyText(value);
    say(t("copied"));
  }
</script>

{#snippet bills()}<Row icon="due" label={t("dues")} text={dues.list?.length ? t("dues_open", dues.list.length) : dues.list ? t("dues_none") : " "} value={openSum() ? (covered ? "•••" : money(openSum())) : ""} go onclick={() => (owing = { at: null })} />{/snippet}
<Page title={t("app_bank")}>
  {#snippet right()}{#if bank.accounts}<button class="rnd bar press" style="width:46px;height:46px" onclick={() => change({ cover: !covered })} aria-label={t(covered ? "bank_uncover" : "bank_cover")}><Icon name={covered ? "hidden" : "eye"} size={23} /></button>{/if}{/snippet}

  {#if !bank.accounts}
    {#if bank.failed}<Empty icon="bank" title={t("bank_closed")} text={bank.failed}><button class="btn main press" onclick={() => { bank.failed = null; loadBank(); }}>{t("try_again")}</button></Empty>{#if can("billing") && phone.dues}<div class="group">{@render bills()}</div>{/if}
    {:else}<Skeleton rows={1} height={206} /><Skeleton rows={6} height={63} top={143} />{/if}
  {:else if !bank.accounts.length}<Empty icon="bank" title={t("bank_none")} />{#if can("billing") && phone.dues}<div class="group">{@render bills()}</div>{/if}
  {:else}
    <Stack />
    <div class="do" class:one={!canPay()}>
      {#if canPay()}<button class="btn main press" onclick={() => (picking = true)}><Icon name="send" size={21} />{t("bank_send")}</button>{/if}
      <button class="btn press" onclick={() => (sharing = true)}><Icon name="in" size={21} />{t("bank_get")}</button>
    </div>
    {#if (can("billing") && phone.dues) || (can("approvals") && bank.waits) || (canPay() && can("schedules") && bank.schedule)}
      <div class="group extra">
        {#if can("billing") && phone.dues}<div>{@render bills()}</div>{/if}
        {#if waiting}<div transition:fold={{}}><Row icon="people" label={t("waits")} text={t("waits_text")} value={waiting} go onclick={() => (judging = true)} /></div>{/if}
        {#if canPay() && can("schedules") && bank.schedule}<div><Row icon="repeat" label={t("repeats")} go onclick={() => (listing = true)} /></div>{/if}
      </div>
    {/if}
    {#key bank.at}
      {#if book?.failed && !book.rows}<p class="hint">{book.failed}</p>
      {:else if !book?.rows}<Skeleton rows={6} height={63} top={57} />
      {:else if !days.length}<Empty icon="note" title={t("bank_nothing")} text={t("bank_nothing_text")} />
      {:else}
        {#each days as day (day.day)}
          <p class="lead">{dayText(day.day)}</p>
          <div class="group">
            {#each day.rows as r (r.id)}
              <button class="row" disabled={!can("slip")} onclick={() => (slip = { own: bank.at, row: r })}>
                {#if r.kind === "transfer"}<Avatar name={r.person || ""} icon="bank" size={42} />{:else}<i class="rnd"><Icon name={r.amount > 0 ? "in" : "out"} size={20} width={2.1} /></i>{/if}
                <span><b class="cut">{titleOf(r)}</b><small class="cut">{subOf(r)}</small></span>
                <em class:in={r.amount > 0}>{covered ? "•••" : `${r.amount > 0 ? "+" : "-"}${money(r.amount)}`}</em>
              </button>
            {/each}
          </div>
        {/each}
        {#if book.more}{#key book.rows.length}<div class="further" use:further></div>{/key}{/if}
      {/if}
    {/key}
  {/if}
</Page>

{#if picking && bank.accounts}<Ways onclose={() => (picking = false)} onpick={(value) => (to = value)} />{/if}
{#if to && bank.accounts}<Pay {to} onclose={() => (to = null)} ondone={done} />{/if}
{#if listing && byNumber(bank.at)}<Repeats onclose={() => (listing = false)} />{/if}
{#if judging && bank.accounts}<Waits onclose={() => (judging = false)} />{/if}
{#if shopping && bank.accounts?.length}<Shops onclose={() => (shopping = false)} />{/if}
{#if owing}<Dues at={owing.at} seq={owing.seq} {here} onback={() => (owing = null)} />{/if}
{#if slip}
  <Page title={t("bank_slip")} onback={() => (slip = null)}>
    <Slip row={slip.row} own={slip.own} waiting={slip.waiting} fresh={slip.fresh} />
    <div class="after">
      {#if slip.fresh}<button class="btn main press" onclick={() => (slip = null)}>{t("done")}</button>
      {:else if canPay() && slip.row.kind === "transfer" && slip.row.number && !byNumber(slip.row.number)}<button class="btn press" onclick={again}><Icon name="send" size={20} />{t(slip.row.amount > 0 ? "bank_back" : "bank_again")}</button>{/if}
    </div>
  </Page>
{/if}

{#if sharing}
  {@const mine = byNumber(bank.at)}
  {#snippet copies()}
    <div class="group">
      {#if canShop()}<Row icon="shop" label={t("shop_setup")} text={t("shop_row_text")} go onclick={() => { sharing = false; shopping = true; }} />{/if}
      <Row icon="bank" label={account(mine.number)} text={nameOf(mine)} onclick={() => copy(account(mine.number))} />
      {#if bank.phones}<Row icon="phone" label={number(phone.me.number)} text={t("bank_get_phone")} onclick={() => copy(number(phone.me.number))} />{/if}
    </div>
    <p class="hint">{t("bank_get_text")}</p>
  {/snippet}
  {#if can("shareAccount") && (can("codes") || can("near"))}<Share what="account" value={mine.number} title={t("bank_get")} name={phone.me.name} picture={phone.me.picture} onclose={() => (sharing = false)}><p class="lead">{t("bank_get_copy")}</p>{@render copies()}</Share>
  {:else}<Sheet title={t("bank_get")} onclose={() => (sharing = false)}>{@render copies()}</Sheet>{/if}
{/if}

<style>
  .do {
    display: grid;
    grid-template-columns: 1.25fr 1fr;
    gap: 10px;
    margin: 18px 0 6px;
  }
  .do .btn:not(.main) {
    background: var(--card);
    box-shadow: var(--card-hi);
  }
  .extra {
    margin-top: 14px;
  }
  .extra > div + div {
    border-top: 1px solid var(--line);
  }
  .one {
    grid-template-columns: 1fr;
  }
  .row:disabled {
    opacity: 1;
    cursor: default;
  }
  .row {
    position: relative;
    display: flex;
    align-items: center;
    gap: 13px;
    width: 100%;
    padding: 10px 16px;
    transition: background-color var(--dur-fast) var(--ease);
  }
  .row:not(:disabled):hover {
    background: var(--line);
  }
  .row:focus-visible {
    outline-offset: -3px;
    border-radius: 18px;
  }
  .row + .row::before {
    content: "";
    position: absolute;
    left: 71px;
    right: 16px;
    top: 0;
    height: 1px;
    background: var(--line);
  }
  .row i {
    width: 42px;
    height: 42px;
    color: var(--tx2);
    background: var(--card2);
  }
  .row span {
    flex: 1;
    min-width: 0;
  }
  b {
    display: block;
    font-weight: 500;
    font-size: calc(16.5px * var(--t));
  }
  small {
    display: block;
    font-size: calc(13.5px * var(--t));
    color: var(--tx2);
    white-space: pre;
  }
  em {
    flex: none;
    font: 600 calc(16.5px * var(--t)) / 1.4 var(--head);
  }
  .in {
    color: var(--ok);
  }
  .further {
    height: 60px;
  }
  .after {
    display: grid;
    margin-top: 18px;
  }
</style>
