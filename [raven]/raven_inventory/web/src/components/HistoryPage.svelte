<script>
  import { onMount } from "svelte";
  import { ui } from "../lib/state.svelte.js";
  import { formatAmount, imagesOf, sc } from "../lib/items.js";
  import { byDay, clockOf } from "../lib/vaults.js";
  import { fadeBlur } from "../lib/motion.js";
  import Icon from "./Icon.svelte";
  import Picture from "./Picture.svelte";
  import Segmented from "./Segmented.svelte";
  import Menu from "./Menu.svelte";

  let { box, onask } = $props();

  let at = $state(null);
  let button = $state();

  const t = $derived(ui.config.locale);
  const h = $derived(box.history);
  const days = $derived(byDay(h.rows, ui.now, t));
  const acts = $derived([
    { name: "0", label: t.hist_all, icon: "list" },
    { name: "1", label: t.hist_put, icon: "drop" },
    { name: "2", label: t.hist_take, icon: "lift" },
    ...(box.info?.crafting === false ? [] : [{ name: "3", label: t.hist_use, icon: "hammer" }]),
  ]);
  const LOOK = { 1: "drop", 2: "lift", 3: "hammer", 4: "drop" };
  const note = (act) => (act === 3 ? t.hist_used : act === 4 ? t.hist_back : "");
  const people = $derived([
    { id: "all", icon: "users", label: t.hist_everyone },
    ...h.names.map(([n, name]) => ({ id: String(n), icon: "user", label: nameOf(n, name) })),
  ]);

  function nameOf(n, given) {
    const known = given ?? h.names.find((p) => p[0] === n)?.[1];
    if (known === "") return t.staff;
    return known || t.someone;
  }

  function ask(before, person, act) {
    onask({ before, person, act });
  }

  function restart(person, act) {
    ask(0, person, act);
  }

  function choose(id) {
    at = null;
    restart(id === "all" ? null : Number(id), h.act);
  }

  // The window is scaled while it opens, a menu inside of it would sit in the wrong place
  function portal(node) {
    document.body.appendChild(node);
    return { destroy: () => node.remove() };
  }

  function scrolled(e) {
    const el = e.currentTarget;
    if (h.more && !h.loading && !h.failed && el.scrollTop + el.clientHeight > el.scrollHeight - 160) {
      ask(h.rows[h.rows.length - 1].n, h.person, h.act);
    }
  }

  function openPeople() {
    if (at) return (at = null);
    const r = button.getBoundingClientRect();
    at = { x: r.left, y: r.bottom + 6 };
  }

  function outside(e) {
    if (at && !e.target.closest(".context-menu") && !button?.contains(e.target)) at = null;
  }

  onMount(() => restart(null, null));
</script>

<svelte:window onpointerdown={outside} />

<div class="page">
  <div class="bar">
    <Segmented compact={ui.boxes.length > 1} items={acts} value={String(h.act || 0)} onchange={(v) => restart(h.person, Number(v) || null)} />
    <button type="button" class="act who" bind:this={button} onclick={openPeople}>
      <Icon name={h.person == null ? "users" : "user"} size={14} />
      <span class="name">{h.person == null ? t.hist_everyone : nameOf(h.person)}</span>
      <Icon name="chev-down" size={12} />
    </button>
  </div>

  <div class="scroll" onscroll={scrolled}>
    {#each days as day (day.day)}
      <div class="day head-line">{day.day}</div>
      {#each day.rows as row (row.n)}
        <div class="row" in:fadeBlur>
          <span class="mark" class:out={row.act === 2 || row.act === 3}><Icon name={LOOK[row.act] || "drop"} size={14} /></span>
          <span class="pic"><Picture srcs={imagesOf(ui.config, ui.images, ui.pieces, { name: row.name })} label={row.label} glyph={row.kind === "weapon" ? "pistol" : row.kind === "accounts" ? "cash" : "box"} /></span>
          <span class="what">
            <b>{row.label}</b>
            <span>{nameOf(row.who)}{note(row.act) ? `, ${note(row.act)}` : ""}</span>
          </span>
          <span class="much">
            <b>{formatAmount({ type: row.kind }, row.amount)}</b>
            <span>{clockOf(row.at)}</span>
          </span>
        </div>
      {/each}
    {/each}

    {#if h.failed}
      <button type="button" class="act retry" onclick={() => ask(h.asked.before, h.asked.person, h.asked.act)}>{t.load_failed}</button>
    {:else if h.loading}
      <div class="bones">{#each h.rows.length ? [1] : [1, 2, 3, 4, 5, 6, 7] as i (i)}<div class="bone" style="animation-delay:{i * 80}ms"></div>{/each}</div>
    {:else if !h.rows.length}
      <div class="none" transition:fadeBlur><Icon name="clock" size={22} /><b>{t.hist_empty}</b></div>
    {/if}
  </div>
</div>

<div use:portal>
  <Menu long {at} rows={people} onselect={choose} />
</div>

<style>
  .page {
    height: 100%;
    display: flex;
    flex-direction: column;
    gap: calc(10 * var(--u));
  }
  .bar {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: calc(8 * var(--u));
  }
  .who {
    flex: 0 1 auto;
    min-width: 0;
  }
  .who .name {
    min-width: 0;
    max-width: calc(130 * var(--u));
    overflow: hidden;
    text-overflow: ellipsis;
  }
  .scroll {
    position: relative;
    flex: 1;
    min-height: 0;
    overflow-y: auto;
  }
  .day {
    padding: calc(6 * var(--u)) 0;
  }
  .row {
    display: flex;
    align-items: center;
    gap: calc(10 * var(--u));
    height: calc(48 * var(--u));
    margin-bottom: calc(4 * var(--u));
    padding: 0 calc(12 * var(--u)) 0 calc(10 * var(--u));
    border-radius: calc(12 * var(--u));
    background: var(--row);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.07);
  }
  .mark {
    display: flex;
    color: var(--accent);
  }
  .mark.out {
    color: var(--warn);
  }
  .pic {
    width: calc(32 * var(--u));
    height: calc(32 * var(--u));
    flex-shrink: 0;
  }
  .what,
  .much {
    display: flex;
    flex-direction: column;
    gap: calc(1 * var(--u));
    font-family: var(--font-body);
    font-size: calc(10.5 * var(--u));
    color: var(--muted);
  }
  .what {
    flex: 1;
    min-width: 0;
  }
  .what > * {
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
  }
  .much {
    align-items: flex-end;
    font-variant-numeric: tabular-nums;
  }
  .row b {
    font-family: var(--font-head);
    font-size: calc(12.5 * var(--u));
    font-weight: 600;
    color: var(--text);
  }
  .retry {
    width: 100%;
  }
  .none {
    position: absolute;
    inset: 0;
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    gap: calc(10 * var(--u));
    color: var(--faint);
  }
  .none b {
    font-family: var(--font-head);
    font-size: calc(13 * var(--u));
    font-weight: 600;
    color: var(--text-2);
  }
</style>
