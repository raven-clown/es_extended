<script>
  import { flip } from "svelte/animate";
  import Badge from "../Badge.svelte";
  import Empty from "./Empty.svelte";
  import Icon from "../Icon.svelte";
  import { ask, desk, look, plans, to } from "../../lib/desk.svelte.js";
  import { app } from "../../lib/store.svelte.js";
  import { dissolve, glideOut, reduced } from "../../lib/motion.js";
  import { byDay, dayText, hhmm, leftText } from "../../lib/plans.js";
  import { MODE } from "../../lib/rooms.js";
  import { pair } from "../../lib/shade.js";
  import { more } from "../../lib/scroll.js";
  import { fill } from "../../lib/text.js";

  let { L } = $props();

  // The one that is asked about before it is deleted
  let sure = $state(0);
  const data = $derived(desk.plans);
  const days = $derived(byDay(data?.rows ?? []));

  const keyOf = (row) => (row.id ? `p${row.id}` : `e${row.day}:${row.minute}:${row.arena}:${row.a.name}:${row.b.name}`);
  const left = (row) => leftText(Math.max(0, row.left - (desk.now - data.at) / 1000), L);
  const about = (row) => (row.every ? (row.every === 1 ? L.every_day : L.every_week) : row.story ? row.story : row.win ? fill(L.rank_plus, row.win) : "");
  const shield = (side) => (side.id ? side : { ...side, logo: null, bare: true });

  function open(row) {
    if (!desk.council) return to("rooms");
    look(row.code);
    desk.view = "lobby";
  }

  function drop(row) {
    sure = 0;
    ask("unplan", row.id);
  }
</script>

<div class="schedule">
  {#if days.length > 0}
    <div class="scroll" use:more in:dissolve={{ duration: 200 }}>
      {#each days as part (part.day)}
        <h2>{dayText(part.day, data.today, L)}</h2>
        {#each part.rows as row (keyOf(row))}
          {@const shade = pair(row.a.color, row.b.color, app.config.colors)}
          {@const mine = data.may?.includes(row.id)}
          <div class="row" animate:flip={{ duration: reduced() ? 0 : 250, easing: glideOut }} in:dissolve={{ duration: 200 }}>
            <strong>{hhmm(row.minute)}</strong>
            <div class="versus"><Badge side={shield(row.a)} size={44} tone={row.a.id ? shade[0].main : undefined} /><b>{row.a.name}</b><small>{L.vs}</small><b>{row.b.name}</b><Badge side={shield(row.b)} size={44} tone={row.b.id ? shade[1].main : undefined} /></div>
            <span>{app.config.arenas[row.arena - 1]?.name ?? ""}, {fill(L.size_of, row.size, row.size)}</span>
            <span>{about(row)}</span>
            <div class="end">
              <div class="part" class:away={sure === row.id && mine} inert={sure === row.id && mine}>
                {#if row.code}
                  <span>{L.room_open}</span><button type="button" class="act" onclick={() => open(row)}>{L.go_room}</button>
                {:else}
                  <span class="notes">{#if row.day === data.today}<i>{left(row)}</i>{/if}{#if row.note}<i>{row.note}</i>{:else if row.mode === MODE.open}<i>{L.for_all}</i>{/if}</span>
                  {#if mine}<button type="button" class="drop" aria-label={L.plan_drop} onclick={() => (sure = row.id)}><Icon name="trash" size={17} /></button>{:else if desk.council}<i class="space"></i>{/if}
                {/if}
              </div>
              {#if mine}
                <div class="part" class:away={sure !== row.id} inert={sure !== row.id}><button type="button" class="act" onclick={() => (sure = 0)}>{L.cancel_no}</button><button type="button" class="act bad" onclick={() => drop(row)}>{L.plan_drop}</button></div>
              {/if}
            </div>
          </div>
        {/each}
      {/each}
    </div>
  {:else}
    <Empty waits={!data && !desk.plansFailed} failed={!data && desk.plansFailed} height={78} gap={8} rows={7} text={L.plans_none} hint={L.plans_none_hint} {L} onagain={plans} />
  {/if}
</div>

<style>
  .schedule {
    position: absolute;
    inset: calc(10 * var(--u)) calc(22 * var(--u)) calc(20 * var(--u));
  }
  .scroll {
    height: 100%;
    overflow-y: auto;
  }
  h2 {
    margin: 0;
    padding: calc(12 * var(--u)) calc(4 * var(--u)) calc(8 * var(--u));
    font: 600 calc(16 * var(--u)) / 1.5 var(--font-head);
    color: var(--text-2);
  }
  .row {
    display: grid;
    grid-template-columns: calc(84 * var(--u)) minmax(0, 1.5fr) minmax(0, 0.75fr) minmax(0, 0.75fr) calc(330 * var(--u));
    align-items: center;
    gap: calc(16 * var(--u));
    height: calc(78 * var(--u));
    margin-bottom: calc(8 * var(--u));
    padding: 0 calc(20 * var(--u));
    border-radius: calc(15 * var(--u));
    background: var(--glass-card);
    font: 400 calc(16 * var(--u)) / 1.5 var(--font-body);
    color: var(--text-2);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.07), inset 0 calc(1 * var(--u)) 0 rgba(255, 255, 255, 0.1);
  }
  .row > span,
  .notes i {
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
  }
  strong {
    font: 600 calc(24 * var(--u)) / 1.4 var(--font-head);
    font-variant-numeric: tabular-nums;
    color: var(--text);
  }
  .versus {
    display: grid;
    grid-template-columns: auto minmax(0, auto) auto minmax(0, auto) auto;
    justify-content: start;
    align-items: center;
    gap: calc(12 * var(--u));
  }
  .versus b {
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font: 600 calc(17.5 * var(--u)) / 1.5 var(--font-head);
    color: var(--text);
  }
  .versus small {
    font-size: calc(15 * var(--u));
    color: var(--muted);
  }
  .end {
    display: grid;
    align-items: center;
  }
  .part {
    grid-area: 1 / 1;
    display: flex;
    align-items: center;
    justify-content: flex-end;
    gap: calc(12 * var(--u));
    min-width: 0;
    transition: opacity 250ms var(--ease), visibility 0s;
  }
  .away {
    opacity: 0;
    visibility: hidden;
    transition: opacity 150ms var(--ease), visibility 0s 150ms;
  }
  .notes {
    display: grid;
    min-width: 0;
    text-align: right;
  }
  .notes i {
    font-style: normal;
    font-size: calc(15.5 * var(--u));
    line-height: 1.45;
    color: var(--muted);
  }
  .drop,
  .space {
    flex: none;
    width: calc(38 * var(--u));
    height: calc(38 * var(--u));
    margin-right: calc(-8 * var(--u));
  }
  .drop {
    display: grid;
    place-items: center;
    padding: 0;
    border: 0;
    border-radius: 50%;
    background: transparent;
    color: var(--muted);
    cursor: pointer;
    transition: background-color var(--dur-fast) var(--ease), color var(--dur-fast) var(--ease);
  }
  .drop:hover {
    background-color: rgba(255, 255, 255, 0.07);
    color: #ff9c9c;
  }
</style>
