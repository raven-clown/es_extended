<script>
  import Icon from "./Icon.svelte";
  import { phone, t } from "../lib/phone.svelte.js";
  import { dayKey, monthDays } from "../lib/plan.js";

  // picked and onpick are days, marks says which colours a day has
  let { picked, onpick, marks = () => [], view = $bindable(null), head = true } = $props();
  if (!view) view = { y: picked.getFullYear(), m: picked.getMonth() };
  const days = $derived(monthDays(view.y, view.m));
  const now = $derived(dayKey(new Date(phone.now)));
  const mine = $derived(dayKey(picked));
  const week = [1, 2, 3, 4, 5, 6, 7].map((d) => new Date(2023, 0, 1 + d).toLocaleDateString(t("date_locale"), { weekday: "narrow" }));
  const title = $derived(new Date(view.y, view.m, 1).toLocaleDateString(t("date_locale"), { month: "long", year: "numeric" }));
  export function turn(by) {
    const d = new Date(view.y, view.m + by, 1);
    view = { y: d.getFullYear(), m: d.getMonth() };
  }
  let rolled = 0;
  function roll(e) {
    e.preventDefault();
    if (Date.now() - rolled < 260) return;
    rolled = Date.now();
    turn(Math.sign(e.deltaY || e.deltaX));
  }
  function pick(d) {
    if (d.out) view = { y: d.date.getFullYear(), m: d.date.getMonth() };
    onpick(d.date);
  }
</script>

<div class="month">
  {#if head}
    <div class="top">
      <b>{title}</b>
      <button class="press" onclick={() => turn(-1)} aria-label={t("month_before")}><Icon name="back" size={22} width={2.1} /></button>
      <button class="press" onclick={() => turn(1)} aria-label={t("month_after")}><Icon name="next1" size={22} width={2.1} /></button>
    </div>
  {/if}
  <div class="names">{#each week as name, i (i)}<span>{name}</span>{/each}</div>
  <div class="days" onwheel={roll}>
    {#each days as d (d.key)}
      <button class:out={d.out} class:now={d.key === now} class:on={d.key === mine} onclick={() => pick(d)} aria-label={d.date.toLocaleDateString(t("date_locale"), { day: "numeric", month: "long" })} aria-pressed={d.key === mine}>
        <span>{d.date.getDate()}</span>
        <i>{#each marks(d.key) as color, i (i)}<em style:background={color}></em>{/each}</i>
      </button>
    {/each}
  </div>
</div>

<style>
  .top {
    display: flex;
    align-items: center;
    gap: 6px;
    padding: 0 0 8px 10px;
  }
  .top b {
    flex: 1;
    font: 600 calc(18px * var(--t)) / 1.4 var(--head);
  }
  .top button {
    display: grid;
    place-items: center;
    width: 40px;
    height: 40px;
    border-radius: 50%;
    color: var(--link);
  }
  .names,
  .days {
    display: grid;
    grid-template-columns: repeat(7, 1fr);
  }
  .names span {
    text-align: center;
    font-size: 13px;
    font-weight: 500;
    color: var(--tx2);
    padding-bottom: 5px;
  }
  .days button {
    display: grid;
    justify-items: center;
    align-content: start;
    height: 56px;
    padding-top: 2px;
  }
  .days span {
    display: grid;
    place-items: center;
    width: 42px;
    height: 42px;
    border-radius: 50%;
    font: 500 19px/1 var(--head);
    transition: background-color var(--dur) var(--ease), color var(--dur) var(--ease);
  }
  .days button:hover span {
    background-color: var(--card2);
  }
  .out span {
    color: var(--tx3);
    opacity: 0.6;
  }
  .days .now span {
    font-weight: 700;
    color: var(--link);
  }
  .days .on span {
    color: var(--bg);
    background-color: var(--tx);
  }
  .days .on.now span {
    color: #fff;
    background-color: #0a94ee;
  }
  .days i {
    display: flex;
    gap: 3px;
    height: 6px;
    margin-top: 2px;
  }
  .days em {
    width: 6px;
    height: 6px;
    border-radius: 50%;
  }
</style>
