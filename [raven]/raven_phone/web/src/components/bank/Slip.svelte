<script>
  import Icon from "../Icon.svelte";
  import { account, byNumber, money, nameOf } from "../../lib/bank.svelte.js";
  import { print } from "../../lib/motion.js";
  import { band, rosette } from "../../lib/money.js";
  import { phone, t } from "../../lib/phone.svelte.js";

  // row = { id, at, kind, amount, after, note, number, person, fee, place }, the way it is in the history. own is the account it belongs to
  let { row, own, waiting = false, fresh = false } = $props();
  const mine = $derived(byNumber(own));
  const came = $derived(row.amount > 0);
  const date = $derived(new Date(row.at * 1000).toLocaleString(t("date_locale"), { day: "numeric", month: "short", year: "numeric", hour: "2-digit", minute: "2-digit", hour12: phone.settings?.hour24 === false }));
  const title = $derived(row.kind === "transfer" ? t(waiting ? "bank_waiting" : came ? "bank_got" : "bank_sent") : t(`bank_kind_${row.kind}`));
  const ownLine = $derived({ name: mine ? nameOf(mine) : "", number: account(own) });
  const other = $derived(row.person || row.number ? { name: row.person || "", number: row.number ? account(row.number) : "" } : null);
  const ends = $derived([came ? other : ownLine, came ? ownLine : other]);
</script>

<div class="paper">
<article class="slip" style:--c={mine?.color || "#0aaffb"} in:print={{}}>
  <svg class="lines" viewBox="0 0 408 150" preserveAspectRatio="none" aria-hidden="true"><path d={band(own, 408, 150)} /></svg>
  <div class="seal">
    <svg viewBox="-1 -1 90 90" aria-hidden="true"><path d={rosette(own, 44)} /></svg>
    <i class="rnd"><Icon name={waiting ? "clock" : came ? "in" : fresh || row.kind === "transfer" ? "check" : "out"} size={24} width={2.6} /></i>
  </div>
  <h3>{title}</h3>
  <strong>{money(row.amount)}</strong>
  <time>{date}</time>
  {#if waiting}<p>{t("bank_checking")}</p>{/if}
  <dl>
    {#each ends as end, i (i)}
      {#if end}<div class="end"><dt>{t(i ? "bank_to" : "bank_from")}</dt><dd><b>{end.name || end.number}</b>{#if end.name && end.number}<small>{end.number}</small>{/if}</dd></div>{/if}
    {/each}
  </dl>
  <dl class="more">
    {#if row.note}<div><dt>{t("bank_note")}</dt><dd>{row.note}</dd></div>{/if}
    {#if !came && row.kind === "transfer" && row.fee != null}<div><dt>{t("bank_fee")}</dt><dd>{row.fee ? money(row.fee) : t("bank_free")}</dd></div>{/if}
    {#if row.place}<div><dt>{t("bank_place")}</dt><dd>{row.place}</dd></div>{/if}
    {#if row.after != null}<div><dt>{t("bank_after")}</dt><dd>{phone.settings?.cover ? "•••••" : money(row.after)}</dd></div>{/if}
    {#if !waiting}<div><dt>{t("bank_ref")}</dt><dd>{row.id}</dd></div>{/if}
  </dl>
</article>
</div>

<style>
  .paper {
    filter: drop-shadow(0 1px 1px rgba(16, 26, 44, 0.14)) drop-shadow(0 12px 16px rgba(16, 26, 44, 0.16));
  }
  .slip {
    --ink: #17202e;
    --soft: #5b6779;
    position: relative;
    display: grid;
    justify-items: center;
    padding: 26px 24px 38px;
    border-radius: 20px 20px 0 0;
    color: var(--ink);
    background: linear-gradient(#ffffff, #f1f4f8);
    -webkit-mask: radial-gradient(circle at 50% 100%, transparent 6.5px, #000 7px) 0 0 / 20.4px 100%;
    mask: radial-gradient(circle at 50% 100%, transparent 6.5px, #000 7px) 0 0 / 20.4px 100%;
  }
  .lines {
    position: absolute;
    left: 0;
    top: 0;
    width: 100%;
    height: 150px;
    fill: none;
    stroke: var(--c);
    stroke-width: 0.8;
    opacity: 0.34;
    -webkit-mask: linear-gradient(#000 30%, transparent);
    mask: linear-gradient(#000 30%, transparent);
  }
  .seal {
    position: relative;
    display: grid;
    place-items: center;
    width: 92px;
    height: 92px;
  }
  .seal svg {
    position: absolute;
    inset: 0;
    border-radius: 50%;
    fill: none;
    stroke: var(--c);
    stroke-width: 0.8;
    background: rgba(255, 255, 255, 0.82);
  }
  .seal i {
    position: relative;
    width: 46px;
    height: 46px;
    color: #fff;
    background: linear-gradient(rgba(6, 10, 20, 0.12), rgba(6, 10, 20, 0.34)), var(--c);
    box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.4), 0 5px 10px -4px rgba(10, 20, 40, 0.5);
  }
  h3 {
    position: relative;
    margin-top: 10px;
    font: 600 calc(16.5px * var(--t)) / 1.5 var(--head);
  }
  strong {
    font: 600 43px / 1.3 var(--head);
    letter-spacing: -1px;
  }
  time,
  p {
    font-size: calc(14px * var(--t));
    color: var(--soft);
  }
  p {
    margin-top: 10px;
    text-align: center;
  }
  dl {
    width: 100%;
    margin: 18px 0 0;
    padding-top: 14px;
    border-top: 1.5px dashed #c9d1dc;
  }
  dl div {
    display: flex;
    justify-content: space-between;
    gap: 18px;
    padding: 5px 0;
  }
  dt {
    flex: none;
    color: var(--soft);
  }
  dd {
    margin: 0;
    min-width: 0;
    text-align: right;
    overflow-wrap: anywhere;
  }
  b {
    display: block;
    font-weight: 600;
  }
  small {
    display: block;
    font-size: calc(13.5px * var(--t));
    color: var(--soft);
  }
  .more {
    margin-top: 12px;
    font-size: calc(15px * var(--t));
  }
</style>
