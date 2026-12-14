<script>
  import Icon from "./Icon.svelte";
  import Bar from "./Bar.svelte";
  import Num from "./Num.svelte";
  import ItemImg from "./ItemImg.svelte";
  import { app } from "../lib/state.svelte.js";
  import { tpl, num, seconds, perkLadder, needText } from "../lib/format.js";

  let { job, current = false, onwaypoint } = $props();
  let t = $derived(app.t);
  let ladder = $derived(perkLadder(t, job.ladder, job.spots));
  let nextLevel = $derived(ladder.find((r) => r.level > job.level)?.level);
  let open = $state(true);
</script>

<div class="detail">
  <div class="hero">
    <div class="pic"><ItemImg item={job.item} icon={job.icon} size={64} /></div>
    <div class="titles">
      <div class="label">{job.label}</div>
      <div class="lvl">
        {tpl(t.level_long, job.level)}
        {#if job.shared}<span class="shared">{tpl(t.shared, job.trackLabel)}</span>{/if}
      </div>
    </div>
  </div>

  <div class="xp">
    <Bar value={job.max ? 1 : job.into} max={job.max ? 1 : job.need} tone={job.max ? "ok" : "accent"} />
    <div class="xprow">
      <span>{job.max ? t.xp_max : ""}{#if !job.max}<Num value={job.into} format={num} /> / {num(job.need)} XP{/if}</span>
      <span class="muted">{tpl(t.gathered, num(job.gathered))}</span>
    </div>
  </div>

  <div class="stats">
    <div class="stat">
      <Icon name="clock" />
      <div>
        <div class="v">{tpl(t.seconds, seconds(job.duration))}</div>
        <div class="k">{t.per_gather}</div>
      </div>
    </div>
    <div class="stat">
      <Icon name={job.trunk ? "truck" : "bag"} />
      <div>
        <div class="v">{job.trunk ? t.trunk_ok : t.trunk_no}</div>
        <div class="k">{job.itemLabel}{#if job.bonusLabel} · {job.bonusLabel}{/if}</div>
      </div>
    </div>
  </div>

  {#if job.locked}
    <div class="block">
      <div class="head">{t.needs}</div>
      {#each job.reasons as r}
        <div class="req">
          <span class="x"><Icon name="lock" /></span>
          <span>{needText(t, r)}</span>
          {#if r.kind === "level"}<span class="muted">{tpl(t.have_level, r.have)}</span>{/if}
        </div>
      {/each}
    </div>
  {/if}

  <div class="block">
    <button class="head toggle" onclick={() => (open = !open)}>
      {t.perks}
      <span class="chev" class:open><Icon name="chevron" /></span>
    </button>
    <div class="acc" class:open>
      <div class="inner">
        {#each ladder as row}
          {@const reached = job.level >= row.level}
          <div class="rung" class:reached class:next={row.level === nextLevel}>
            <span class="badge">{row.level}</span>
            <div class="lines">
              {#each row.lines as line}<div>{line}</div>{/each}
            </div>
            {#if reached}
              <span class="mark"><Icon name="check" /></span>
            {:else if row.level === nextLevel}
              <span class="tag">{t.next}</span>
            {/if}
          </div>
        {/each}
      </div>
    </div>
  </div>

  {#if !job.secret}
    <div class="dock">
      <button class="go" disabled={current} onclick={() => onwaypoint?.(job.id)}>
        <Icon name="pin" />{current ? t.working : t.waypoint}
      </button>
    </div>
  {/if}
</div>

<style>
  .detail {
    display: flex;
    flex-direction: column;
    gap: calc(16 * var(--u));
    min-height: 100%;
  }
  .hero {
    display: flex;
    align-items: center;
    gap: calc(14 * var(--u));
  }
  .pic {
    display: grid;
    place-items: center;
    width: calc(84 * var(--u));
    height: calc(84 * var(--u));
    border-radius: calc(16 * var(--u));
    background: radial-gradient(circle at 35% 30%, rgba(var(--accent-rgb), 0.2), rgba(255, 255, 255, 0.02) 70%), var(--well);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--line-strong), var(--highlight);
  }
  .label {
    font-family: var(--head);
    font-weight: 700;
    font-size: calc(24 * var(--u));
    letter-spacing: calc(0.4 * var(--u));
  }
  .lvl {
    display: flex;
    align-items: center;
    flex-wrap: wrap;
    gap: calc(8 * var(--u));
    margin-top: calc(4 * var(--u));
    font-family: var(--head);
    font-weight: 700;
    font-size: calc(12 * var(--u));
    letter-spacing: calc(1 * var(--u));
    color: var(--accent);
  }
  .shared {
    font-family: var(--body);
    font-weight: 500;
    letter-spacing: 0;
    color: var(--muted);
  }
  .xp {
    display: flex;
    flex-direction: column;
    gap: calc(8 * var(--u));
  }
  .xprow {
    display: flex;
    justify-content: space-between;
    font-size: calc(12 * var(--u));
    color: var(--text-2);
  }
  .muted {
    color: var(--muted);
  }
  .stats {
    display: grid;
    grid-template-columns: 1fr 1.4fr;
    gap: calc(8 * var(--u));
  }
  .stat {
    display: flex;
    align-items: center;
    gap: calc(10 * var(--u));
    padding: calc(10 * var(--u)) calc(12 * var(--u));
    border-radius: var(--r-control);
    background: var(--well);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--line);
    font-size: calc(18 * var(--u));
    color: var(--accent);
    min-width: 0;
  }
  .stat > div {
    min-width: 0;
  }
  .v {
    font-size: calc(13 * var(--u));
    font-weight: 600;
    color: var(--text);
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
  }
  .k {
    font-size: calc(11 * var(--u));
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
    font-family: var(--head);
    font-weight: 700;
    font-size: calc(11 * var(--u));
    letter-spacing: calc(1.4 * var(--u));
    color: var(--muted);
  }
  .toggle {
    width: 100%;
    text-align: left;
  }
  .chev {
    font-size: calc(14 * var(--u));
    transform: rotate(90deg);
    transition: transform var(--dur) var(--ease);
  }
  .chev:not(.open) {
    transform: rotate(0deg);
  }
  .acc {
    display: grid;
    grid-template-rows: 0fr;
    opacity: 0;
    transition: grid-template-rows var(--dur) var(--ease), opacity var(--dur) var(--ease);
  }
  .acc.open {
    grid-template-rows: 1fr;
    opacity: 1;
  }
  .inner {
    overflow: hidden;
    display: flex;
    flex-direction: column;
    gap: calc(6 * var(--u));
  }
  .req {
    display: flex;
    align-items: center;
    gap: calc(10 * var(--u));
    padding: calc(9 * var(--u)) calc(12 * var(--u));
    border-radius: var(--r-control);
    font-size: calc(13 * var(--u));
    background: var(--warn-soft);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(245, 181, 69, 0.22);
  }
  .req .x {
    font-size: calc(14 * var(--u));
    color: var(--warn);
  }
  .req .muted {
    margin-left: auto;
    font-size: calc(11.5 * var(--u));
  }
  .rung {
    display: flex;
    align-items: center;
    gap: calc(12 * var(--u));
    padding: calc(8 * var(--u)) calc(10 * var(--u));
    border-radius: var(--r-control);
    background: var(--well);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--line);
    font-size: calc(12.5 * var(--u));
    color: var(--muted);
    transition: background var(--dur) var(--ease), color var(--dur) var(--ease);
  }
  .rung.reached {
    color: var(--text-2);
  }
  .rung.next {
    color: var(--text);
    background: var(--accent-soft);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--accent-line);
  }
  .badge {
    display: grid;
    place-items: center;
    flex: none;
    width: calc(30 * var(--u));
    height: calc(30 * var(--u));
    border-radius: calc(8 * var(--u));
    font-family: var(--head);
    font-weight: 700;
    font-size: calc(12 * var(--u));
    color: var(--muted);
    background: var(--surface-2);
  }
  .reached .badge {
    color: var(--accent);
    background: rgba(var(--accent-rgb), 0.12);
  }
  .next .badge {
    color: #fff;
    background: var(--accent);
  }
  .lines {
    flex: 1;
    display: flex;
    flex-direction: column;
    gap: calc(2 * var(--u));
  }
  .mark {
    font-size: calc(14 * var(--u));
    color: var(--accent);
  }
  .tag {
    font-family: var(--head);
    font-weight: 700;
    font-size: calc(9.5 * var(--u));
    letter-spacing: calc(1 * var(--u));
    color: var(--accent);
  }
  .dock {
    position: sticky;
    bottom: calc(-22 * var(--u));
    margin: auto calc(-22 * var(--u)) calc(-22 * var(--u));
    padding: calc(14 * var(--u)) calc(22 * var(--u)) calc(22 * var(--u));
    background: linear-gradient(180deg, rgba(17, 20, 28, 0), var(--surface-1) 35%);
  }
  .go {
    width: 100%;
    display: flex;
    align-items: center;
    justify-content: center;
    gap: calc(8 * var(--u));
    height: calc(44 * var(--u));
    border-radius: var(--r-control);
    font-family: var(--head);
    font-weight: 700;
    font-size: calc(13 * var(--u));
    letter-spacing: calc(1 * var(--u));
    color: #fff;
    background: linear-gradient(180deg, #2bbcff, var(--accent));
    box-shadow: 0 calc(10 * var(--u)) calc(24 * var(--u)) calc(-12 * var(--u)) rgba(var(--accent-rgb), 0.8), inset 0 calc(1 * var(--u)) 0 rgba(255, 255, 255, 0.25);
    transition: transform var(--dur-fast) var(--ease), filter var(--dur) var(--ease), opacity var(--dur) var(--ease);
  }
  .go:hover {
    filter: brightness(1.08);
  }
  .go:active {
    transform: scale(0.98);
  }
  .go:disabled {
    cursor: default;
    color: var(--accent);
    background: var(--accent-soft);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--accent-line);
    filter: none;
    transform: none;
  }
  .go :global(.icon) {
    font-size: calc(16 * var(--u));
  }
</style>
