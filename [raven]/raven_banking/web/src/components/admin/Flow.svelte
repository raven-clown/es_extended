<script>
  import SubtleNumber from "../SubtleNumber.svelte";
  import { bank, t, tight } from "../../lib/bank.svelte.js";
  import { fill } from "../../lib/format.js";
  import { barsOf, daysOf } from "../../lib/graph.js";

  let { book, account } = $props();

  let at = $state(null);

  const days = $derived(daysOf(book, account?.balance ?? 0));
  const bars = $derived(barsOf(days));
  const day = $derived(at === null ? null : days[at]);
  const into = $derived(day ? day.into : days.reduce((sum, row) => sum + row.into, 0));
  const out = $derived(day ? day.out : days.reduce((sum, row) => sum + row.out, 0));
  const brief = (n) => tight(n, 1e7);
  const name = $derived.by(() => {
    if (!day) return fill(t("days"), days.length);
    if (at === days.length - 1) return t("today");
    const date = new Date(day.at);
    return `${date.getDate()} ${bank.months[date.getMonth()] ?? date.getMonth() + 1}`;
  });

  function look(e) {
    const box = e.currentTarget.getBoundingClientRect();
    at = days.length ? Math.max(0, Math.min(days.length - 1, Math.floor(((e.clientX - box.left) / box.width) * days.length))) : null;
  }

  function step(e) {
    const by = { ArrowLeft: -1, ArrowRight: 1 }[e.key];
    if (!by || !days.length) return;
    e.preventDefault();
    at = Math.max(0, Math.min(days.length - 1, (at ?? days.length - 1) + by));
  }
</script>

<div class="head"><h2>{t("admin_flow")}</h2><span class="when">{name}</span></div>
<div class="sums">
  <div><em>{t("moved_in")}</em><b class="into"><SubtleNumber value={into} format={brief} /></b></div>
  <div><em>{t("moved_out")}</em><b><SubtleNumber value={out} format={brief} /></b></div>
</div>
<!-- svelte-ignore a11y_no_noninteractive_tabindex -->
<div class="bars" role="group" aria-label={t("admin_flow")} tabindex="0" onpointermove={look} onpointerleave={() => (at = null)} onblur={() => (at = null)} onkeydown={step}>
  {#each bars as bar, i (i)}
    <span class:dim={at !== null && at !== i}><i class="up" style="transform:scaleY({bar.into})"></i><i class="down" style="transform:scaleY({bar.out})"></i></span>
  {/each}
</div>

<style>
  .head {
    flex-shrink: 0;
    display: flex;
    align-items: center;
    justify-content: space-between;
    min-height: calc(26 * var(--u));
  }
  .when {
    font-size: calc(12.5 * var(--u));
    color: var(--muted);
  }
  .sums {
    flex-shrink: 0;
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: calc(12 * var(--u));
  }
  em {
    display: block;
    font-style: normal;
    font-size: calc(12 * var(--u));
    line-height: 1.5;
    color: var(--muted);
  }
  b {
    display: block;
    font-family: var(--font-head);
    font-size: calc(18 * var(--u));
    font-weight: 600;
    line-height: 1.4;
    white-space: nowrap;
  }
  .into {
    color: var(--accent);
  }
  .bars {
    flex: 1 1 0;
    min-height: 0;
    display: flex;
    gap: calc(2 * var(--u));
    margin: calc(2 * var(--u)) 0;
    background: linear-gradient(var(--line-strong), var(--line-strong)) center / 100% 1px no-repeat;
  }
  .bars span {
    flex: 1 1 0;
    display: grid;
    grid-template-rows: 1fr 1fr;
    gap: calc(3 * var(--u));
    transition: opacity var(--dur-fast) var(--ease);
  }
  .bars .dim {
    opacity: 0.4;
  }
  .bars i {
    border-radius: calc(2 * var(--u));
    transition: transform var(--dur) var(--ease);
  }
  .up {
    background: var(--accent);
    transform-origin: bottom;
  }
  .down {
    background: rgba(255, 255, 255, 0.34);
    transform-origin: top;
  }
  @media (prefers-reduced-motion: reduce) {
    .bars span,
    .bars i {
      transition: none;
    }
  }
</style>
