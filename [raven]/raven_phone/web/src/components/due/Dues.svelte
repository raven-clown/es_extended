<script>
  import { onDestroy, untrack } from "svelte";
  import Empty from "../Empty.svelte";
  import Icon from "../Icon.svelte";
  import Page from "../Page.svelte";
  import Skeleton from "../Skeleton.svelte";
  import One from "./One.svelte";
  import PayDue from "./PayDue.svelte";
  import { money } from "../../lib/bank.svelte.js";
  import { isMoving, isPayable, isSoon } from "../../lib/due.js";
  import { aboutText, dues, fromText, leftText, loadDues, loadPast, openSum, payDue, reopenDues } from "../../lib/dues.svelte.js";
  import { byDay } from "../../lib/money.js";
  import { fade, fold } from "../../lib/motion.js";
  import { can, phone, say, t } from "../../lib/phone.svelte.js";

  // at is the bill to open first, seq is new with every wish to open one
  let { at = null, seq = 0, here, onback = null, title = t("dues") } = $props();
  let one = $state(null);
  let all = $state(false);

  const list = $derived(dues.list || []);
  const payable = $derived(list.filter(isPayable));
  const days = $derived(byDay(dues.past || []));

  let seen = false;
  $effect(() => {
    const stale = dues.stale;
    dues.seen = here;
    if (!here) seen = false;
    else if (!seen) {
      seen = true;
      untrack(reopenDues);
    } else if (stale) untrack(reopenDues);
  });
  onDestroy(() => (dues.seen = false));
  $effect(() => {
    if (here && dues.list && can("billingHistory") && !dues.past) untrack(() => loadPast());
  });
  // Bills that are just starting are there in a moment
  $effect(() => {
    if (!here || !dues.later || dues.list) return;
    const timer = setTimeout(loadDues, 3000);
    return () => clearTimeout(timer);
  });
  let opened = -1;
  $effect(() => {
    if (!at || seq === opened || !dues.list || dues.stale || dues.loading) return;
    opened = seq;
    const wanted = dues.list.find((bill) => bill.id === at);
    if (wanted) one = wanted;
  });
  // Paid or taken back somewhere else, and nobody told
  $effect(() => {
    if (one && dues.list && (one.state === "open" || one.state === "asked") && !dues.list.some((bill) => bill.id === one.id)) one = null;
  });

  function further(node) {
    const eye = new IntersectionObserver((seenNow) => seenNow[0].isIntersecting && loadPast(true), { root: node.closest(".scroll"), rootMargin: "300px" });
    eye.observe(node);
    return { destroy: () => eye.disconnect() };
  }
  function dayText(day) {
    const gone = Math.round((new Date(phone.now).setHours(0, 0, 0, 0) - day) / 86400000);
    if (gone === 0) return t("today");
    if (gone === 1) return t("yesterday");
    return new Date(day).toLocaleDateString(t("date_locale"), { day: "numeric", month: "short", year: "numeric" });
  }
  function paid(value) {
    all = false;
    say(value.waits ? t("due_waits") : t("due_paid", money(value.paid)));
  }
</script>

<Page {title} {onback}>
  {#if !dues.list}
    {#if dues.failed}<Empty icon="due" title={dues.failed}><button class="btn main press" onclick={() => { dues.failed = null; loadDues(); }}>{t("try_again")}</button></Empty>
    {:else}<Skeleton rows={1} height={70} /><Skeleton rows={3} height={106} top={86} />{/if}
  {:else}
    {#if payable.length}
      <div class="sum" transition:fold={{}}>
        <span><small>{t("dues_total")}</small><strong>{money(openSum())}</strong></span>
        {#if dues.can.all && payable.length > 1}<button class="btn main press" transition:fade={{}} onclick={() => (all = true)}>{t("dues_all")}</button>{/if}
      </div>
    {/if}
    {#if !list.length}<Empty icon="due" title={t("dues_none")} text={t("dues_none_text")} />{/if}
    {#each list as bill (bill.id)}
      <div class="hold" out:fold={{}}>
        <button class="ticket press" onclick={() => (one = bill)}>
          <span class="stub" class:soon={isSoon(bill, phone.now)}>
            {#if bill.state === "asked"}<Icon name="bell" size={22} /><small>{t("dues_asks")}</small>
            {:else if isMoving(bill)}<Icon name="clock" size={22} /><small>{t("due_moving")}</small>
            {:else if bill.until !== null}<Icon name="clock" size={22} /><small>{leftText(bill.until)}</small>
            {:else}<Icon name="due" size={26} />{/if}
          </span>
          <span class="what"><b class="cut">{fromText(bill)}</b><small class="cut">{aboutText(bill)}</small><strong>{money(bill.owed || bill.amount)}</strong></span>
          <Icon name="next1" size={18} width={2.1} />
        </button>
      </div>
    {/each}
    {#if dues.past}<div in:fade={{}}>{#each days as day (day.day)}
      <p class="lead">{dayText(day.day)}</p>
      <div class="group">
        {#each day.rows as bill (bill.id)}
          <button class="row" onclick={() => (one = bill)}>
            <span class="what"><b class="cut">{fromText(bill)}</b><small class="cut">{aboutText(bill)}</small></span>
            <span class="end"><b>{money(bill.amount)}</b><small class:ok={bill.state === "paid"}>{t(`due_state_${bill.state}`)}</small></span>
          </button>
        {/each}
      </div>
    {/each}</div>{/if}
    {#if dues.more}{#key dues.past.length}<div class="further" use:further></div>{/key}{/if}
  {/if}
</Page>

{#if one}<One bill={one} onback={() => (one = null)} />{/if}
{#if all}<PayDue title={t("dues_all")} text={t("dues_open", payable.length)} owed={openSum()} run={(amount, from, ref) => payDue(null, null, from, ref)} ondone={paid} onclose={() => (all = false)} />{/if}

<style>
  .sum {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 14px;
    padding: 2px 6px 16px;
  }
  .sum strong {
    display: block;
    font: 600 36px / 1.25 var(--head);
    letter-spacing: -0.8px;
  }
  small {
    display: block;
    font-size: calc(14px * var(--t));
    color: var(--tx2);
  }
  .hold {
    padding-bottom: 10px;
    --stub: var(--card2);
  }
  :global(.screen.light) .hold {
    --stub: #f6f8fb;
    filter: drop-shadow(0 1px 1px rgba(20, 28, 48, 0.08)) drop-shadow(0 8px 9px rgba(20, 28, 48, 0.07));
  }
  .ticket {
    --cut: radial-gradient(circle at 92px 0, transparent 7.5px, #000 8px) top / 100% 51% no-repeat, radial-gradient(circle at 92px 100%, transparent 7.5px, #000 8px) bottom / 100% 51% no-repeat;
    position: relative;
    display: grid;
    grid-template-columns: 92px 1fr auto;
    align-items: center;
    width: 100%;
    height: 106px;
    padding-right: 14px;
    border-radius: 16px;
    color: var(--tx3);
    background: linear-gradient(90deg, var(--stub) 92px, var(--card) 92px);
    -webkit-mask: var(--cut);
    mask: var(--cut);
  }
  .ticket::before {
    content: "";
    position: absolute;
    left: 91px;
    top: 14px;
    bottom: 14px;
    border-left: 2px dashed var(--bg);
  }
  .stub {
    display: grid;
    justify-items: center;
    align-content: center;
    gap: 6px;
    padding: 0 8px;
    text-align: center;
    color: var(--tx2);
  }
  .stub small {
    font-weight: 500;
    line-height: 1.35;
  }
  .soon,
  .soon small {
    color: var(--red);
  }
  .what {
    min-width: 0;
    padding: 0 10px 0 18px;
    color: var(--tx);
  }
  .what b {
    display: block;
    font-weight: 600;
    font-size: calc(16.5px * var(--t));
  }
  .what strong {
    display: block;
    font: 600 calc(22px * var(--t)) / 1.4 var(--head);
  }
  .row {
    position: relative;
    display: flex;
    align-items: center;
    gap: 14px;
    width: 100%;
    padding: 11px 16px;
    transition: background-color var(--dur-fast) var(--ease);
  }
  .row:hover {
    background: var(--line);
  }
  .row:focus-visible {
    outline-offset: -3px;
    border-radius: 18px;
  }
  .row + .row::before {
    content: "";
    position: absolute;
    left: 16px;
    right: 16px;
    top: 0;
    height: 1px;
    background: var(--line);
  }
  .row .what {
    flex: 1;
    padding: 0;
  }
  .row .what b {
    font-weight: 500;
  }
  .end {
    flex: none;
    text-align: right;
  }
  .end b {
    font: 600 calc(16.5px * var(--t)) / 1.4 var(--head);
  }
  .ok {
    color: var(--ok);
  }
  .further {
    height: 60px;
  }
</style>
