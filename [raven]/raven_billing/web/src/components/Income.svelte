<script>
  import SubtleNumber from "./SubtleNumber.svelte";
  import { money, t, ui } from "../lib/ui.svelte.js";
  import { fill } from "../lib/format.js";
  import { heights } from "../lib/rules.js";

  let { page } = $props();

  let at = $state(null);

  const count = page.income.length;
  const bars = heights(page.income);
  const all = page.income.reduce((sum, value) => sum + value, 0);
  // At noon, so a day with 23 or 25 hours stays the right one
  const days = page.income.map((_, i) => new Date((page.since + i * 86400 + 43200) * 1000));
  const dayName = (day) => `${day.getDate()} ${ui.months[day.getMonth()] ?? day.getMonth() + 1}`;
  const name = $derived(at === null ? fill(t("came_in"), count) : at === count - 1 ? t("today") : at === count - 2 ? t("yesterday") : dayName(days[at]));

  function look(e) {
    const box = e.currentTarget.getBoundingClientRect();
    at = Math.max(0, Math.min(count - 1, Math.floor(((e.clientX - box.left) / box.width) * count)));
  }

  function step(e) {
    const by = { ArrowLeft: -1, ArrowRight: 1 }[e.key];
    if (!by) return;
    e.preventDefault();
    at = Math.max(0, Math.min(count - 1, (at ?? count - 1) + by));
  }
</script>

<div class="income">
  <p>{name}</p>
  <strong><SubtleNumber value={at === null ? all : page.income[at]} format={money} /></strong>
  <!-- svelte-ignore a11y_no_noninteractive_tabindex -->
  <div class="bars" class:any={at !== null} role="group" aria-label={t("tab_income")} tabindex="0" onpointermove={look} onpointerleave={() => (at = null)} onblur={() => (at = null)} onkeydown={step}>
    {#each bars as height, i (i)}
      <span class:on={at === i}><i class:last={i === count - 1} style="transform:scaleY({height})"></i><em>{days[i].getDate()}</em></span>
    {/each}
  </div>
</div>

<style>
  .income {
    height: 100%;
    display: flex;
    flex-direction: column;
    padding: calc(10 * var(--u)) calc(20 * var(--u)) calc(16 * var(--u));
  }
  p {
    margin: 0;
    font-size: calc(13.5 * var(--u));
    line-height: 1.6;
    color: var(--text-2);
  }
  strong {
    font-family: var(--font-head);
    font-size: calc(34 * var(--u));
    font-weight: 600;
    line-height: 1.35;
    letter-spacing: -0.015em;
  }
  .bars {
    flex: 1 1 0;
    min-height: 0;
    display: flex;
    margin: calc(18 * var(--u)) calc(-5 * var(--u)) 0;
    border-radius: calc(8 * var(--u));
  }
  .bars span {
    flex: 1 1 0;
    display: flex;
    flex-direction: column;
    padding: 0 calc(5 * var(--u));
    transition: opacity var(--dur-fast) var(--ease);
  }
  .bars.any span:not(.on) {
    opacity: 0.45;
  }
  i {
    flex: 1 1 0;
    border-radius: calc(4 * var(--u)) calc(4 * var(--u)) 0 0;
    background: linear-gradient(180deg, var(--accent), rgba(var(--accent-rgb), 0.55));
    transform-origin: 50% 100%;
  }
  em {
    height: calc(30 * var(--u));
    padding-top: calc(7 * var(--u));
    border-top: calc(1 * var(--u)) solid var(--line-strong);
    font-style: normal;
    font-size: calc(12.5 * var(--u));
    line-height: calc(20 * var(--u));
    text-align: center;
    color: var(--muted);
  }
  .on em {
    color: var(--text);
  }
  @media (prefers-reduced-motion: reduce) {
    .bars span {
      transition: none;
    }
  }
</style>
