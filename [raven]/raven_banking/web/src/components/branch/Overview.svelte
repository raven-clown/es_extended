<script>
  import Icon from "../Icon.svelte";
  import Segmented from "../Segmented.svelte";
  import SubtleNumber from "../SubtleNumber.svelte";
  import { bank, money, t, tight } from "../../lib/bank.svelte.js";
  import { fill } from "../../lib/format.js";
  import { dissolve } from "../../lib/motion.js";
  import { daysOf, scaleOf, short } from "../../lib/graph.js";

  let { book, account } = $props();

  const W = 1000;
  const H = 300;

  let range = $state(30);
  let at = $state(null);

  const all = $derived(daysOf(book, account?.balance ?? 0));
  const count = $derived(book?.ready ? all.length : (Object.values(bank.history).find((other) => other.count)?.count ?? 0));
  const ranges = $derived([7, count].filter((n, i, list) => n <= count && list.indexOf(n) === i));
  const shown = $derived(ranges.includes(range) ? range : (ranges.at(-1) ?? 0));
  const days = $derived(all.slice(-shown));
  const into = $derived(days.reduce((sum, day) => sum + day.into, 0));
  const out = $derived(days.reduce((sum, day) => sum + day.out, 0));
  const scale = $derived(scaleOf(days.map((day) => day.balance)));
  const x = (i) => (days.length > 1 ? (i / (days.length - 1)) * W : W);
  const y = (n) => H - (n / scale.to) * H;
  const line = $derived(days.map((day, i) => `${i ? "L" : "M"}${x(i).toFixed(1)} ${y(day.balance).toFixed(1)}`).join(""));
  const marks = $derived(days.length > 10 ? [0, 1, 2, 3].map((n) => Math.round((n * (days.length - 1)) / 3)) : days.map((_, i) => i));
  const tip = $derived(at === null ? null : days[at]);
  const brief = (n) => tight(n, 1e12);
  const name = (i) => {
    if (i === days.length - 1) return t("today");
    const day = new Date(days[i].at);
    return `${day.getDate()} ${bank.months[day.getMonth()] ?? day.getMonth() + 1}`;
  };

  function look(e) {
    const box = e.currentTarget.getBoundingClientRect();
    at = Math.max(0, Math.min(days.length - 1, Math.round(((e.clientX - box.left) / box.width) * (days.length - 1))));
  }

  function step(e) {
    const by = { ArrowLeft: -1, ArrowRight: 1 }[e.key];
    if (!by) return;
    e.preventDefault();
    at = Math.max(0, Math.min(days.length - 1, (at ?? days.length - 1) + by));
  }
</script>

<section class="pane">
  <div class="head">
    <h2>{t("overview")}</h2>
    {#if ranges.length > 1}<Segmented small items={ranges.map((n) => ({ name: n, label: fill(t("days"), n) }))} value={shown} onchange={(n) => ((range = n), (at = null))} />{/if}
  </div>
  <div class="stats" class:waits={!book?.ready}>
    <div class="stat into"><span class="ic"><Icon name="deposit" /></span><div><em>{t("moved_in")}</em><b><SubtleNumber value={into} format={brief} /></b></div></div>
    <div class="stat"><span class="ic"><Icon name="withdraw" /></span><div><em>{t("moved_out")}</em><b><SubtleNumber value={out} format={brief} /></b></div></div>
  </div>
  {#if days.length}
    {#key `${account?.number}-${shown}`}
      <div class="graph" in:dissolve>
        <div class="ticks">
          {#each scale.ticks as tick (tick)}<span style="top:{(y(tick) / H) * 100}%"><i>{short(tick)}</i></span>{/each}
        </div>
        <!-- svelte-ignore a11y_no_noninteractive_tabindex -->
        <div class="plot" role="group" aria-label={t("overview")} tabindex="0" onpointermove={look} onpointerleave={() => (at = null)} onblur={() => (at = null)} onkeydown={step}>
          <svg viewBox="0 0 {W} {H}" preserveAspectRatio="none" aria-hidden="true">
            <defs><linearGradient id="under" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="var(--accent)" stop-opacity="0.32" /><stop offset="1" stop-color="var(--accent)" stop-opacity="0" /></linearGradient></defs>
            <path d="{line}L{W} {H}L{x(0)} {H}Z" fill="url(#under)" />
            <path class="line" d={line} />
          </svg>
          <span class="dot" style="left:{x(at ?? days.length - 1) / (W / 100)}%;top:{y((tip ?? days.at(-1)).balance) / (H / 100)}%"></span>
          {#if tip}
            <span class="cross" style="left:{x(at) / (W / 100)}%"></span>
            <div class="tip" class:left={at > (days.length - 1) / 2} style="left:{x(at) / (W / 100)}%" role="status">
              <em>{name(at)}</em>
              <b>{money(tip.balance)}</b>
              <span>{t("moved_in")}<i class="plus">{money(tip.into)}</i></span>
              <span>{t("moved_out")}<i>{money(tip.out)}</i></span>
            </div>
          {/if}
        </div>
        <div class="names">
          {#each marks as i (i)}<span style="left:{x(i) / (W / 100)}%" class:first={i === 0} class:end={i === days.length - 1}>{name(i)}</span>{/each}
        </div>
      </div>
    {/key}
  {:else}
    <div class="graph empty"></div>
  {/if}
</section>

<style>
  .stats {
    flex-shrink: 0;
    display: grid;
    grid-template-columns: repeat(2, minmax(0, 1fr));
    gap: calc(8 * var(--u));
  }
  .stat {
    display: flex;
    align-items: center;
    gap: calc(11 * var(--u));
    height: calc(56 * var(--u));
    padding: 0 calc(12 * var(--u));
    border-radius: calc(14 * var(--u));
    background: var(--glass-card);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.07), inset 0 calc(1 * var(--u)) 0 rgba(255, 255, 255, 0.1);
  }
  .ic {
    width: calc(32 * var(--u));
    height: calc(32 * var(--u));
    display: grid;
    place-items: center;
    border-radius: 50%;
    background: rgba(255, 255, 255, 0.07);
    color: var(--text-2);
  }
  .into .ic {
    background: rgba(var(--ok-rgb), 0.16);
    color: var(--ok);
  }
  .stat em {
    display: block;
    font-style: normal;
    font-size: calc(12 * var(--u));
    line-height: 1.4;
    color: var(--muted);
  }
  .stat div {
    min-width: 0;
  }
  .stat b {
    display: block;
    white-space: nowrap;
    font-family: var(--font-head);
    font-size: calc(17 * var(--u));
    font-weight: 600;
    line-height: 1.35;
    transition: opacity var(--dur-fast) var(--ease);
  }
  .waits b {
    opacity: 0;
    transition: none;
  }
  .graph {
    position: relative;
    flex: 1 1 0;
    min-height: 0;
    margin: calc(10 * var(--u)) calc(8 * var(--u)) calc(20 * var(--u)) calc(46 * var(--u));
  }
  .ticks span {
    position: absolute;
    left: 0;
    right: 0;
    height: 1px;
    background: rgba(255, 255, 255, 0.05);
  }
  .ticks i {
    position: absolute;
    right: calc(100% + 10 * var(--u));
    top: 0;
    transform: translateY(-50%);
    font-style: normal;
    font-size: calc(11.5 * var(--u));
    color: var(--muted);
  }
  .plot {
    position: absolute;
    inset: 0;
    cursor: crosshair;
  }
  svg {
    width: 100%;
    height: 100%;
    overflow: visible;
  }
  .line {
    fill: none;
    stroke: var(--accent);
    stroke-width: 2;
    stroke-linejoin: round;
    stroke-linecap: round;
    vector-effect: non-scaling-stroke;
  }
  .dot {
    position: absolute;
    width: calc(10 * var(--u));
    height: calc(10 * var(--u));
    border-radius: 50%;
    background: var(--accent);
    box-shadow: 0 0 0 calc(2.5 * var(--u)) #0c0f17;
    transform: translate(-50%, -50%);
    pointer-events: none;
  }
  .cross {
    position: absolute;
    top: 0;
    bottom: 0;
    width: 1px;
    background: rgba(255, 255, 255, 0.2);
    pointer-events: none;
  }
  .tip {
    position: absolute;
    top: 0;
    z-index: 2;
    min-width: calc(146 * var(--u));
    display: grid;
    padding: calc(8 * var(--u)) calc(12 * var(--u)) calc(9 * var(--u));
    border-radius: calc(13 * var(--u));
    background: var(--surface-2);
    box-shadow: var(--hi), 0 0 0 calc(1 * var(--u)) var(--line-strong);
    transform: translateX(calc(12 * var(--u)));
    pointer-events: none;
  }
  .tip.left {
    transform: translateX(calc(-100% - 12 * var(--u)));
  }
  .tip em {
    font-style: normal;
    font-size: calc(12 * var(--u));
    color: var(--muted);
  }
  .tip b {
    font-family: var(--font-head);
    font-size: calc(16 * var(--u));
    font-weight: 600;
    line-height: 1.5;
  }
  .tip span {
    display: flex;
    justify-content: space-between;
    gap: calc(16 * var(--u));
    font-size: calc(12 * var(--u));
    line-height: 1.65;
    color: var(--muted);
  }
  .tip i {
    font-style: normal;
    font-weight: 500;
    color: var(--text);
  }
  .names span {
    position: absolute;
    top: calc(100% + 7 * var(--u));
    transform: translateX(-50%);
    font-size: calc(11.5 * var(--u));
    line-height: 1.4;
    color: var(--muted);
    white-space: nowrap;
  }
  .names .end {
    transform: translateX(-100%);
  }
  .names .first {
    transform: none;
  }
</style>
