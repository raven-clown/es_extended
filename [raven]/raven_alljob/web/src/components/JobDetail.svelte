<script>
  import Icon from "./Icon.svelte";
  import Bar from "./Bar.svelte";
  import SubtleNumber from "./SubtleNumber.svelte";
  import ItemImg from "./ItemImg.svelte";
  import { app } from "../lib/state.svelte.js";
  import { tpl, num, seconds, perkLadder, needText, needIcon } from "../lib/format.js";
  import { EASE, reduced } from "../lib/motion.js";
  import { fetchNui, inGame } from "../lib/nui.js";

  let { job, current = false, levels = true, trunkOn = true, onwaypoint } = $props();
  let picks = $state({});
  let busy = $state(false);
  let garageMode = $derived(trunkOn && job.trunk && (job.trunkMode === "garage" || job.trunkMode === "both"));
  let carView = $derived(picks[job.id] || { cars: job.cars || [], picked: job.picked || null });

  async function pick(plate) {
    if (busy) return;
    const id = job.id;
    const next = carView.picked === plate ? null : plate;
    busy = true;
    const res = inGame ? await fetchNui("pick", { id, plate: next }) : { cars: carView.cars, picked: next };
    busy = false;
    if (res && Array.isArray(res.cars)) picks[id] = { cars: res.cars, picked: res.picked ?? null };
  }
  let t = $derived(app.t);
  let ladder = $derived(perkLadder(t, job.ladder, job.spots));
  let nextLevel = $derived(ladder.find((r) => r.level > job.level)?.level);
  let open = $state(true);
  let root = $state(null);
  let shownId = null;

  $effect(() => {
    const id = job.id;
    if (!root) return;
    if (shownId !== null && shownId !== id && !reduced()) {
      for (const el of root.querySelectorAll(":scope > :not(.dock)")) {
        if (el.getAnimations().some((a) => a.playState === "running")) continue;
        el.animate([{ opacity: 0.75, filter: "blur(2px)" }, { opacity: 1, filter: "blur(0)" }], { duration: 250, easing: EASE });
      }
    }
    shownId = id;
  });
</script>

<div class="detail" bind:this={root}>
  <div class="hero">
    <div class="pic"><ItemImg item={job.item} icon={job.icon} size={52} /></div>
    <div class="titles">
      <span class="label">{job.label}</span>
      <span class="lvl">
        {#if levels}
          <span class="tag">{tpl(t.level_long, job.level)}</span>
          {#if job.shared}<span class="shared">{tpl(t.shared, job.trackLabel)}</span>{/if}
        {:else}
          <span class="small">{job.itemLabel}</span>
        {/if}
      </span>
    </div>
  </div>

  {#if levels}
  <div class="xp">
    <div class="xprow">
      <span class="xpv">
        {#if job.max}{t.xp_max}{:else}<SubtleNumber value={job.into} format={num} /><span class="of">/ {num(job.need)} XP</span>{/if}
      </span>
      <span class="small">{tpl(t.gathered, num(job.gathered))}</span>
    </div>
    <Bar value={job.max ? 1 : job.into} max={job.max ? 1 : job.need} tone={job.max ? "ok" : "accent"} />
  </div>
  {/if}

  <div class="stats">
    <div class="stat">
      <span class="s-ic"><Icon name="clock" size={15} /></span>
      <div class="s-txt">
        <span class="v">{tpl(t.seconds, seconds(job.duration))}</span>
        <span class="k">{t.per_gather}</span>
      </div>
    </div>
    <div class="stat">
      <span class="s-ic"><Icon name={job.trunk && trunkOn ? "truck" : "bag"} size={15} /></span>
      <div class="s-txt">
        {#if job.trunk && trunkOn}
          <span class="v">{t.trunk_ok}</span>
          <span class="k">{job.itemLabel}{#if job.bonusLabel} · {job.bonusLabel}{/if}</span>
        {:else}
          <span class="v">{job.itemLabel}</span>
          {#if job.bonusLabel}<span class="k">{job.bonusLabel}</span>{/if}
        {/if}
      </div>
    </div>
  </div>

  {#if garageMode}
    <div class="block">
      <span class="head">{t.car_head}</span>
      <span class="small">{t.car_hint}</span>
      {#if carView.cars.length === 0}
        <div class="car none"><span class="small">{t.car_none}</span></div>
      {:else}
        {#each carView.cars as car (car.plate)}
          {@const on = carView.picked === car.plate}
          <button type="button" class="car" class:on disabled={busy} onclick={() => pick(car.plate)}>
            <span class="c-ic"><Icon name="truck" size={14} /></span>
            <span class="s-txt">
              <span class="v">{car.label || car.plate}</span>
              <span class="k">{car.plate}{#if car.garage} · {car.garage}{/if}</span>
            </span>
            <span class="c-cap">{num(car.used)}<span class="of">/ {num(car.capacity)}</span></span>
            <span class="c-act xfade">
              <span class:is-on={on}><Icon name="check" size={13} />{t.car_using}</span>
              <span class:is-on={!on}>{t.car_use}</span>
            </span>
          </button>
        {/each}
      {/if}
    </div>
  {/if}

  {#if job.locked}
    <div class="block">
      <span class="head">{t.needs}</span>
      {#each job.reasons as r}
        <div class="req">
          <span class="x"><Icon name={needIcon(r)} size={14} /></span>
          <span>{needText(t, r)}</span>
          {#if r.kind === "level"}<span class="small right">{tpl(t.have_level, r.have)}</span>{/if}
        </div>
      {/each}
    </div>
  {/if}

  {#if levels}
  <div class="block t-acc" data-open={open}>
    <button type="button" class="head toggle" onclick={() => (open = !open)}>
      <span>{t.perks}</span>
      <span class="chev t-acc-chevron"><Icon name="chevron-down" size={14} /></span>
    </button>
    <div class="t-acc-panel">
      <div class="t-acc-panel-inner inner">
        {#each ladder as row}
          {@const reached = job.level >= row.level}
          <div class="rung" class:reached class:next={row.level === nextLevel}>
            <span class="badge">{row.level}</span>
            <div class="lines">
              {#each row.lines as line}<span>{line}</span>{/each}
            </div>
            {#if reached}
              <span class="mark"><Icon name="check" size={14} /></span>
            {:else if row.level === nextLevel}
              <span class="nexttag">{t.next}</span>
            {/if}
          </div>
        {/each}
      </div>
    </div>
  </div>
  {/if}

  {#if !job.secret}
    <div class="dock">
      <button type="button" class="go" disabled={current} onclick={() => onwaypoint?.(job.id)}>
        <Icon name="pin" size={15} />{current ? t.working : t.waypoint}
      </button>
    </div>
  {/if}
</div>

<style>
  .detail {
    display: flex;
    flex-direction: column;
    gap: calc(14 * var(--u));
    min-height: 100%;
  }
  .hero {
    display: flex;
    align-items: center;
    gap: calc(12 * var(--u));
  }
  .pic {
    flex: none;
    width: calc(72 * var(--u));
    height: calc(72 * var(--u));
    display: flex;
    align-items: center;
    justify-content: center;
    border-radius: calc(12 * var(--u));
    background: var(--glass-card);
    box-shadow:
      var(--hi),
      0 0 0 calc(1 * var(--u)) var(--line),
      0 calc(6 * var(--u)) calc(14 * var(--u)) calc(-10 * var(--u)) rgba(0, 0, 0, 0.55);
  }
  .titles {
    min-width: 0;
    display: flex;
    flex-direction: column;
    gap: calc(6 * var(--u));
  }
  .label {
    font-family: var(--font-head);
    font-size: calc(20 * var(--u));
    font-weight: 600;
    line-height: 1.15;
    color: var(--text);
  }
  .lvl {
    display: flex;
    align-items: center;
    flex-wrap: wrap;
    gap: calc(8 * var(--u));
  }
  .tag {
    height: calc(20 * var(--u));
    display: inline-flex;
    align-items: center;
    padding: 0 calc(7 * var(--u));
    border-radius: calc(5 * var(--u));
    background: var(--accent-soft);
    color: var(--accent);
    font-family: var(--font-head);
    font-size: calc(11 * var(--u));
    font-weight: 600;
    font-variant-numeric: tabular-nums;
  }
  .shared,
  .small {
    font-size: calc(11 * var(--u));
    color: var(--muted);
  }
  .xp {
    display: flex;
    flex-direction: column;
    gap: calc(6 * var(--u));
  }
  .xprow {
    display: flex;
    align-items: baseline;
    justify-content: space-between;
    gap: calc(8 * var(--u));
  }
  .xpv {
    display: inline-flex;
    align-items: baseline;
    gap: calc(4 * var(--u));
    font-family: var(--font-head);
    font-size: calc(13 * var(--u));
    font-weight: 600;
    color: var(--text);
    font-variant-numeric: tabular-nums;
  }
  .of {
    font-size: calc(11 * var(--u));
    font-weight: 500;
    color: var(--muted);
  }
  .stats {
    display: grid;
    grid-template-columns: 1fr 1.4fr;
    gap: calc(8 * var(--u));
  }
  .stat {
    min-width: 0;
    display: flex;
    align-items: center;
    gap: calc(10 * var(--u));
    padding: calc(10 * var(--u));
    border-radius: calc(10 * var(--u));
    background: var(--glass-card);
    box-shadow: var(--hi), 0 0 0 calc(1 * var(--u)) var(--line);
  }
  .s-ic {
    flex: none;
    width: calc(28 * var(--u));
    height: calc(28 * var(--u));
    display: flex;
    align-items: center;
    justify-content: center;
    border-radius: calc(8 * var(--u));
    background: var(--accent-soft);
    color: var(--accent);
  }
  .s-txt {
    min-width: 0;
    display: flex;
    flex-direction: column;
    gap: calc(1 * var(--u));
  }
  .v {
    font-family: var(--font-head);
    font-size: calc(12.5 * var(--u));
    font-weight: 600;
    color: var(--text);
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
  }
  .k {
    font-size: calc(10.5 * var(--u));
    color: var(--muted);
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
  }
  .block {
    display: flex;
    flex-direction: column;
    gap: calc(8 * var(--u));
  }
  .head {
    display: flex;
    align-items: center;
    justify-content: space-between;
    font-family: var(--font-head);
    font-size: calc(12 * var(--u));
    font-weight: 600;
    color: var(--text-2);
  }
  .toggle {
    width: 100%;
    text-align: left;
  }
  .chev {
    color: var(--muted);
  }
  .chev :global(path) {
    vector-effect: non-scaling-stroke;
  }
  .inner {
    display: flex;
    flex-direction: column;
    gap: calc(6 * var(--u));
  }
  .req {
    display: flex;
    align-items: center;
    gap: calc(10 * var(--u));
    padding: calc(9 * var(--u)) calc(12 * var(--u));
    border-radius: calc(10 * var(--u));
    background: rgba(245, 181, 69, 0.08);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(245, 181, 69, 0.22);
    font-size: calc(12.5 * var(--u));
    color: var(--text);
  }
  .req .x {
    display: flex;
    color: var(--warn);
  }
  .right {
    margin-left: auto;
  }
  .car {
    width: 100%;
    display: flex;
    align-items: center;
    gap: calc(10 * var(--u));
    padding: calc(8 * var(--u)) calc(10 * var(--u));
    border-radius: calc(10 * var(--u));
    background: var(--glass-card);
    box-shadow: var(--hi), inset 0 0 0 calc(1 * var(--u)) var(--line);
    text-align: left;
    transition:
      box-shadow var(--dur) var(--ease),
      background-color var(--dur-fast) var(--ease);
  }
  .car:not(.none):hover {
    background: rgba(255, 255, 255, 0.05);
  }
  .car.on {
    box-shadow: var(--hi), inset 0 0 0 calc(1 * var(--u)) var(--accent-line);
  }
  .car:disabled {
    cursor: default;
  }
  .c-ic {
    flex: none;
    width: calc(28 * var(--u));
    height: calc(28 * var(--u));
    display: flex;
    align-items: center;
    justify-content: center;
    border-radius: calc(8 * var(--u));
    background: var(--surface-2);
    color: var(--muted);
    transition:
      background-color var(--dur) var(--ease),
      color var(--dur) var(--ease);
  }
  .on .c-ic {
    background: var(--accent-soft);
    color: var(--accent);
  }
  .car .s-txt {
    flex: 1;
  }
  .c-cap {
    display: inline-flex;
    align-items: baseline;
    gap: calc(3 * var(--u));
    font-family: var(--font-head);
    font-size: calc(12 * var(--u));
    font-weight: 600;
    color: var(--text-2);
    font-variant-numeric: tabular-nums;
  }
  .c-act {
    flex: none;
    min-width: calc(58 * var(--u));
    justify-items: end;
    font-family: var(--font-head);
    font-size: calc(11 * var(--u));
    font-weight: 600;
    color: var(--muted);
  }
  .c-act > span {
    display: inline-flex;
    align-items: center;
    gap: calc(4 * var(--u));
  }
  .on .c-act {
    color: var(--accent);
  }
  .rung {
    display: flex;
    align-items: center;
    gap: calc(10 * var(--u));
    padding: calc(8 * var(--u)) calc(10 * var(--u));
    border-radius: calc(10 * var(--u));
    background: var(--glass-card);
    box-shadow: var(--hi), inset 0 0 0 calc(1 * var(--u)) var(--line);
    font-size: calc(12 * var(--u));
    color: var(--muted);
    transition: box-shadow var(--dur) var(--ease);
  }
  .rung.reached {
    color: var(--text-2);
  }
  .rung.next {
    color: var(--text);
    box-shadow: var(--hi), inset 0 0 0 calc(1 * var(--u)) var(--accent-line);
  }
  .badge {
    flex: none;
    width: calc(28 * var(--u));
    height: calc(28 * var(--u));
    display: flex;
    align-items: center;
    justify-content: center;
    border-radius: calc(8 * var(--u));
    background: var(--surface-2);
    color: var(--muted);
    font-family: var(--font-head);
    font-size: calc(12 * var(--u));
    font-weight: 600;
    font-variant-numeric: tabular-nums;
  }
  .reached .badge,
  .next .badge {
    background: var(--accent-soft);
    color: var(--accent);
  }
  .lines {
    flex: 1;
    min-width: 0;
    display: flex;
    flex-direction: column;
    gap: calc(2 * var(--u));
  }
  .mark {
    display: flex;
    color: var(--accent);
  }
  .nexttag {
    font-family: var(--font-head);
    font-size: calc(11 * var(--u));
    font-weight: 600;
    color: var(--accent);
  }
  .dock {
    position: sticky;
    bottom: calc(-16 * var(--u));
    margin: auto calc(-16 * var(--u)) calc(-16 * var(--u));
    padding: calc(12 * var(--u)) calc(16 * var(--u)) calc(16 * var(--u));
    background: linear-gradient(180deg, rgba(10, 12, 18, 0), rgba(10, 12, 18, 0.96) 40%);
  }
  .go {
    width: 100%;
    height: calc(38 * var(--u));
    display: flex;
    align-items: center;
    justify-content: center;
    gap: calc(8 * var(--u));
    border-radius: calc(8 * var(--u));
    background: var(--accent-soft);
    box-shadow: inset 0 0 0 1px var(--accent-line);
    color: var(--text);
    font-family: var(--font-head);
    font-size: calc(12.5 * var(--u));
    font-weight: 600;
    transition:
      background-color var(--dur-fast) var(--ease),
      opacity var(--dur-fast) var(--ease);
  }
  .go :global(.icon) {
    color: var(--accent);
  }
  .go:hover {
    background: rgba(var(--accent-rgb), 0.22);
  }
  .go:disabled {
    cursor: default;
    opacity: 0.55;
    background: var(--accent-soft);
  }
</style>
