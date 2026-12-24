<script>
  import { onMount } from "svelte";
  import Avatar from "../Avatar.svelte";
  import Confirm from "../Confirm.svelte";
  import Empty from "../Empty.svelte";
  import Page from "../Page.svelte";
  import Row from "../Row.svelte";
  import Sheet from "../Sheet.svelte";
  import Skeleton from "../Skeleton.svelte";
  import { account, bank, byNumber, dateOf, money, nameOf, repeatsOf, stopRepeat, whyText } from "../../lib/bank.svelte.js";
  import { fade, fold } from "../../lib/motion.js";
  import { say, t } from "../../lib/phone.svelte.js";

  let { onclose } = $props();
  let rows = $state(null);
  let failed = $state("");
  let open = $state(null);
  let sure = $state(null);
  const own = byNumber(bank.at);

  onMount(async () => {
    const got = await repeatsOf(own.number);
    failed = got.why || "";
    rows = got.rows || [];
  });
  async function stop(row) {
    open = null;
    const { why, extra } = await stopRepeat(row.id);
    if (why && why !== "bank_schedule_gone") return say(whyText(why, extra), true);
    rows = rows.filter((r) => r.id !== row.id);
    say(t("repeat_ended"));
  }
  const nameOfRow = (r) => r.person || account(r.number);
</script>

<Page title={t("repeats")} onback={onclose}>
  <p class="hint from">{t("repeats_from", nameOf(own), account(own.number))}</p>
  {#if !rows}<Skeleton rows={3} height={61.5} />
  {:else}
    <div class="over">
      <div class="group">
        {#each rows as r (r.id)}
          <div out:fold={{}}><Row label={nameOfRow(r)} text={`${t(`repeat_${r.every}`)}  ${t("repeat_next", dateOf(r.due))}`} value={money(r.amount)} go onclick={() => (open = r)}>{#snippet lead()}<Avatar name={r.person || ""} icon="bank" size={42} />{/snippet}</Row></div>
        {/each}
      </div>
      {#if failed}<Empty icon="repeat" title={failed} />
      {:else if !rows.length}<div in:fade={{}}><Empty icon="repeat" title={t("repeats_none")} text={t("repeats_none_text")} /></div>{/if}
    </div>
  {/if}
</Page>

{#if open}
  <Sheet onclose={() => (open = null)}>
    <div class="head"><p>{t("bank_to_person", nameOfRow(open))}</p><strong>{money(open.amount)}</strong><p>{t(`repeat_${open.every}`)}</p></div>
    <div class="group">
      <Row label={t("repeat_due")} value={dateOf(open.due)} />
      <Row label={t("repeat_left")} value={open.times ? t("repeat_count", open.times) : t("repeat_always")} />
      <Row label={t("bank_to")} value={account(open.number)} />
      {#if open.note}<Row label={t("bank_note")} value={open.note} />{/if}
      {#if open.who}<Row label={t("repeat_by")} value={open.who} />{/if}
      {#if open.misses}<Row label={t("repeat_missed")} value={t("repeat_count", open.misses)} />{/if}
    </div>
    {#if open.mine}<button class="btn bad press" onclick={() => (sure = open)}>{t("repeat_end")}</button>{/if}
  </Sheet>
{/if}
{#if sure}<Confirm text={t("repeat_end_text", nameOfRow(sure))} yes={t("repeat_end")} onyes={() => stop(sure)} onclose={() => (sure = null)} />{/if}

<style>
  .from {
    margin: 0 8px 12px;
  }
  .over {
    display: grid;
    align-items: start;
  }
  .over > :global(*) {
    grid-area: 1 / 1;
    min-width: 0;
  }
  .group > div + div {
    border-top: 1px solid var(--line);
  }
  .head {
    padding: 4px 10px 16px;
    text-align: center;
    color: var(--tx2);
  }
  strong {
    display: block;
    font: 600 46px / 1.3 var(--head);
    letter-spacing: -1px;
    color: var(--tx);
  }
  .btn {
    width: 100%;
    margin-top: 16px;
  }
</style>
