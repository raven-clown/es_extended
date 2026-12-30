<script>
  import Icon from "./Icon.svelte";
  import { glide } from "../lib/motion.js";
  import { litOf, ordered, rest, waitOf } from "../lib/rules.js";
  import { cards, press, say, t, ui } from "../lib/ui.svelte.js";

  const list = $derived(ordered(cards(), ui.order));
  const lit = $derived(litOf(list));
  const next = $derived(list.find((card) => card.key === lit));

  let row = $state();
  let ends = $state({ left: true, right: true });

  const weekday = (card) => ui.locale.days?.[card.weekday] ?? "";
  const WAITS = {
    running: () => t("running"),
    starts: (card) => say("starts", rest(card.left)),
    tomorrow: () => t("tomorrow"),
    weekday,
    date: (card) => `${weekday(card)} ${card.date ?? ""}`,
  };
  const when = (card) => WAITS[waitOf(card)](card);

  function look() {
    if (row) ends = { left: row.scrollLeft < 4, right: row.scrollWidth - row.clientWidth - row.scrollLeft < 4 };
  }
  $effect(() => {
    void list.length;
    look();
  });

  const step = (way) => row.scrollBy({ left: way * row.clientWidth, behavior: glide() });

  function roll(e) {
    if (e.deltaX !== 0 || row.scrollWidth <= row.clientWidth) return;
    row.scrollBy({ left: Math.sign(e.deltaY) * (row.children[1]?.offsetLeft - row.children[0]?.offsetLeft || 0), behavior: glide() });
  }
</script>

<div class="bar">
  <div class="r-pill"><i class="r-disc" style="--size:24"><Icon name="calendar" size={14} /></i>{t("events")}</div>
  {#if next}<p class="cut"><b>{next.label}</b> {when(next)}</p>{/if}
  <span class="arrows" class:gone={ends.left && ends.right}>
    <button type="button" class="r-pill" disabled={ends.left} onclick={() => step(-1)} aria-label={t("previous")}><Icon name="left" size={15} /></button>
    <button type="button" class="r-pill" disabled={ends.right} onclick={() => step(1)} aria-label={t("next")}><Icon name="right" size={15} /></button>
  </span>
</div>

<div class="row" bind:this={row} onscroll={look} onwheel={roll}>
  {#each list as card (card.key)}
    <article class="r-card" class:lit={card.key === lit}>
      <i class="corner"><Icon name={card.icon} size={24} /></i>
      <div class="words">
        <h3 class="cut">{card.label}</h3>
        <p class="cut">{card.text ?? ""}</p>
      </div>
      <div class="times" class:few={card.times.length < 5}>
        {#each card.times as time, i (i)}<span class:next={time.lit} class:past={time.past} class:far={time.text.length > 5}>{time.text}</span>{/each}
      </div>
      {#if card.does && card.open}
        <button type="button" class="go" class:r-go={card.key === lit} class:r-pill={card.key !== lit} onclick={() => press(card.id)}>{card.does === "look" || card.does === "waypoint" ? t("look") : t("join")}</button>
      {:else}
        <span class="go r-pill wait">{when(card)}</span>
      {/if}
    </article>
  {:else}
    <p class="empty">{t("nothing")}</p>
  {/each}
</div>

<style>
  .bar {
    display: flex;
    flex: none;
    align-items: center;
    gap: calc(14 * var(--u));
    height: calc(62 * var(--u));
  }
  .bar > .r-pill {
    flex: none;
    gap: calc(11 * var(--u));
    height: calc(36 * var(--u));
    padding: 0 calc(18 * var(--u)) 0 calc(8 * var(--u));
    font-family: var(--font-head);
    font-size: calc(13.5 * var(--u));
    font-weight: 600;
    color: var(--text);
  }
  .bar p {
    flex: 1;
    min-width: 0;
    font-size: calc(13.5 * var(--u));
    color: var(--text-2);
  }
  .bar b {
    font-weight: 600;
    color: var(--lit);
  }
  .arrows {
    display: flex;
    gap: calc(6 * var(--u));
    margin-left: auto;
    transition: opacity var(--dur) var(--ease);
  }
  .arrows .r-pill {
    height: calc(24 * var(--u));
    padding: 0 calc(11 * var(--u));
  }
  .arrows .r-pill:disabled {
    opacity: 0.45;
  }
  .gone {
    opacity: 0;
    pointer-events: none;
  }
  .row {
    display: flex;
    flex: none;
    gap: calc(12 * var(--u));
    height: calc(156 * var(--u));
    overflow-x: auto;
    border-radius: calc(16 * var(--u));
  }
  .r-card {
    display: grid;
    flex: none;
    grid-template: calc(48 * var(--u)) 1fr calc(33 * var(--u)) / calc(56 * var(--u)) minmax(0, 1fr);
    width: calc((100% - 36 * var(--u)) / 4);
    padding: 0 0 calc(11 * var(--u));
    border-radius: calc(16 * var(--u));
  }
  .corner {
    display: grid;
    place-items: center;
    border-radius: calc(16 * var(--u)) 0 calc(16 * var(--u)) 0;
    background: rgba(4, 6, 11, 0.62);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.09);
    color: var(--text);
    transition: color var(--dur) var(--ease);
  }
  .lit .corner {
    color: var(--lit);
  }
  .words {
    align-self: center;
    min-width: 0;
    padding: calc(4 * var(--u)) calc(14 * var(--u)) 0 calc(12 * var(--u));
  }
  h3 {
    font-family: var(--font-head);
    font-size: calc(14.5 * var(--u));
    font-weight: 600;
    line-height: 1.35;
  }
  .words p {
    font-size: calc(12.5 * var(--u));
    line-height: 1.4;
    color: var(--text-2);
  }
  .times {
    grid-column: 1 / -1;
    display: grid;
    grid-template-columns: repeat(4, minmax(0, 1fr));
    align-content: center;
    gap: calc(5 * var(--u));
    padding: 0 calc(12 * var(--u));
  }
  .times span {
    overflow: hidden;
    padding: 0 calc(2 * var(--u));
    border-radius: 999px;
    background: rgba(5, 7, 12, 0.72);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.11);
    font-family: var(--font-head);
    font-size: calc(12.5 * var(--u));
    font-weight: 600;
    line-height: calc(21 * var(--u));
    text-align: center;
    text-overflow: ellipsis;
    white-space: nowrap;
    color: var(--text-2);
  }
  .times .far {
    grid-column: span 2;
  }
  .r-card.lit::before {
    opacity: 0.5;
  }
  .few span {
    line-height: calc(24 * var(--u));
  }
  .times .past {
    opacity: 0.5;
  }
  .times .next {
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(var(--accent-rgb), 0.65);
    color: var(--lit);
  }
  .go {
    grid-column: 1 / -1;
    height: calc(33 * var(--u));
    margin: 0 calc(12 * var(--u));
    font-family: var(--font-head);
    font-size: calc(13.5 * var(--u));
    font-weight: 600;
  }
  .wait {
    color: var(--muted);
  }
  .empty {
    display: grid;
    flex: 1;
    place-items: center;
    border-radius: inherit;
    background: var(--glass-panel);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--edge);
    font-size: calc(14 * var(--u));
    color: var(--text-2);
  }
</style>
