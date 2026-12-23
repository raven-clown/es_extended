<script>
  import Face from "../Face.svelte";
  import { bank, read, t } from "../../lib/bank.svelte.js";
  import { num, when } from "../../lib/format.js";
  import { dissolve } from "../../lib/motion.js";
  import { more } from "../../lib/scroll.js";

  let { book, number } = $props();

  const now = $derived.by(() => {
    void book?.rows;
    return Date.now() / 1000;
  });

  function roll(e) {
    const node = e.currentTarget;
    if (node.scrollHeight - node.clientHeight - node.scrollTop < 240) read(number, true);
  }

  const second = (row) => [row.person ?? row.other, row.note].filter(Boolean).join(", ") || row.where || "";
</script>

<section class="history">
  <div class="row head">
    <span>{t("time")}</span><span>{t("entry")}</span><span>{t("by")}</span><span class="end">{t("moved_out")}</span><span class="end">{t("moved_in")}</span><span class="end">{t("left")}</span>
  </div>
  {#key number}
    <div class="rows" onscroll={roll} use:more in:dissolve>
      {#if !book?.ready}
        {#each { length: 8 } as _, i (i)}
          <div class="row ghost" style="--i:{i}"><i style="width:60%"></i><i style="width:72%"></i><i style="width:58%"></i><i></i><i style="width:70%"></i><i style="width:80%"></i></div>
        {/each}
      {:else if book.error && !book.rows.length}
        <p class="bad">{book.error}</p>
      {:else}
        {#each book.rows as row (row.id)}
          {@const time = when(row.at, now, bank.months, { today: t("today"), yesterday: t("yesterday") })}
          <div class="row">
            <span class="time" class:old={!time.today}>{time.today ? time.time : time.day}{#if !time.today}<em>{time.time}</em>{/if}</span>
            <span class="what"><b>{row.label}</b><em title={[second(row), row.where].filter(Boolean).join(", ")}>{second(row)}</em></span>
            <span class="by">{#if row.who}<Face name={row.who} me={row.mine} />{/if}<span>{row.who || t("script")}</span></span>
            <span class="end">{row.amount < 0 ? num(-row.amount) : ""}</span>
            <span class="end in">{row.amount >= 0 ? num(row.amount) : ""}</span>
            <span class="end left">{row.after == null ? "" : num(row.after)}</span>
          </div>
        {:else}
          <p>{t("no_history")}</p>
        {/each}
        {#if book.rows.length > 8 && !book.more}<p class="over">{t("no_more")}</p>{/if}
      {/if}
    </div>
  {/key}
</section>

<style>
  .history {
    min-width: 0;
    min-height: 0;
    display: grid;
    grid-template-rows: auto minmax(0, 1fr);
  }
  .row {
    display: grid;
    grid-template-columns: calc(84 * var(--u)) minmax(0, 1.35fr) minmax(0, 0.9fr) calc(96 * var(--u)) calc(96 * var(--u)) calc(108 * var(--u));
    align-items: center;
    column-gap: calc(10 * var(--u));
    height: calc(62 * var(--u));
    padding: 0 calc(14 * var(--u)) 0 calc(12 * var(--u));
    border-bottom: 1px solid var(--line);
    font-size: calc(14.5 * var(--u));
  }
  .head {
    height: calc(36 * var(--u));
    font-size: calc(13 * var(--u));
    color: var(--muted);
  }
  .rows {
    position: relative;
    min-height: 0;
    overflow-y: auto;
  }
  .rows:global([data-more="true"]) {
    -webkit-mask-image: linear-gradient(#000 calc(100% - 56 * var(--u)), transparent);
    mask-image: linear-gradient(#000 calc(100% - 56 * var(--u)), transparent);
  }
  .time {
    color: var(--text-2);
  }
  em {
    display: block;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font-style: normal;
    font-size: calc(12.5 * var(--u));
    line-height: 1.5;
    color: var(--muted);
  }
  .what,
  .by span {
    min-width: 0;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
  }
  .what b {
    display: block;
    overflow: hidden;
    text-overflow: ellipsis;
    font-weight: 500;
    line-height: 1.5;
  }
  .by {
    min-width: 0;
    display: flex;
    align-items: center;
    gap: calc(9 * var(--u));
  }
  .end {
    text-align: right;
    font-weight: 500;
  }
  .in {
    color: #4fd19a;
  }
  .left {
    color: var(--text-2);
  }
  .head .end {
    font-weight: 400;
    color: inherit;
  }
  p {
    margin: 0;
    padding: calc(56 * var(--u)) 0;
    text-align: center;
    font-size: calc(14.5 * var(--u));
    color: var(--muted);
  }
  .over {
    padding: calc(20 * var(--u)) 0;
    font-size: calc(13 * var(--u));
    color: var(--faint);
  }
  .bad {
    color: #ff9c9c;
  }
  .ghost i {
    height: calc(12 * var(--u));
    border-radius: calc(3 * var(--u));
    background: rgba(255, 255, 255, 0.06);
    animation: wait 1000ms ease-in-out calc(var(--i) * 60ms) infinite;
  }
  .ghost i:nth-child(n + 4) {
    justify-self: end;
  }
  @keyframes wait {
    50% {
      opacity: 0.45;
    }
  }
  @media (prefers-reduced-motion: reduce) {
    .ghost i {
      animation: none;
    }
  }
</style>
