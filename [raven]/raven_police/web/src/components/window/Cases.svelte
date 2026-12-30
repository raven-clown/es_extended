<script>
  import { flip } from "svelte/animate";
  import SubtleNumber from "../SubtleNumber.svelte";
  import { actions, callable, kind } from "../../lib/desk.js";
  import { callBack, desk, op, waypoint } from "../../lib/desk.svelte.js";
  import { clock, distance, fill, when } from "../../lib/format.js";
  import { dissolve, glideOut, reduced } from "../../lib/motion.js";
  import { more } from "../../lib/scroll.js";

  let { list, board, config, onpick } = $props();

  const L = $derived(config.locale);
  const glide = { duration: () => (reduced() ? 0 : 250), easing: glideOut };
  // The case that is asked how it ended
  let ending = $state(null);
  let asked = 0;

  $effect(() => {
    if (ending !== null && (!desk.open || desk.selected !== ending)) ending = null;
  });

  function press(name, entry) {
    if (name === "finish") {
      ending = entry.id;
      asked = performance.now();
    } else op(name === "join" ? "take" : name, entry.id);
  }

  // The second half of a double click is no answer
  const answer = (entry, code) => performance.now() - asked > 350 && op("finish", entry.id, code);
</script>

<div class="list" use:more>
  <div class="open">
    {#each list as entry (entry.id)}
      {@const chosen = desk.selected === entry.id}
      <article class="t-acc" class:chosen data-open={chosen} animate:flip={glide} in:dissolve out:dissolve={{ duration: 120 }}>
        <button type="button" class="top" aria-expanded={chosen} onclick={() => onpick(entry)}>
          <i class="n">{entry.n}</i>
          <span class="what"><b>{kind(entry, config.kinds)}</b><small>{entry.street}</small></span>
          <span class="end">
            <b>{distance(entry.meters, L)}</b>
            {#if entry.crew.length}<small class="has">{entry.names.join(", ")}</small>{:else}<small class="waits">{fill(L.waits, { time: clock(entry.waited) })}</small>{/if}
          </span>
        </button>
        <div class="t-acc-panel">
          <div class="t-acc-panel-inner" inert={!chosen}>
            <div class="more">
              {#if chosen}
                <dl>
                  {#if entry.by || entry.phone}<div><dt>{L.reported}</dt><dd>{[entry.by, entry.phone].filter(Boolean).join(", ")}</dd></div>{/if}
                  {#if entry.weapon}<div><dt>{L.weapon}</dt><dd>{entry.weapon}</dd></div>{/if}
                  {#if entry.note}<div><dt>{L.note}</dt><dd>{entry.note}</dd></div>{/if}
                  {#if entry.count > 1}<div><dt>{L.times}</dt><dd>{fill(L.times_value, { n: entry.count })}</dd></div>{/if}
                  <div><dt>{L.closes}</dt><dd><SubtleNumber value={entry.left} format={clock} even /></dd></div>
                </dl>
                <div class="acts" class:asks={ending === entry.id}>
                  <div class="row" inert={ending === entry.id}>
                    {#each actions(entry, board, config.full) as name (name)}
                      <button type="button" class="act" class:go={name !== "leave"} class:grow={name !== "leave"} onclick={() => press(name, entry)}>{L[name]}</button>
                    {/each}
                    {#if callable(entry)}<button type="button" class="act" onclick={() => callBack(entry)}>{L.call_back}</button>{/if}
                    <button type="button" class="act" class:grow={!actions(entry, board, config.full).length} onclick={() => waypoint(entry.x, entry.y)}>{L.waypoint}</button>
                  </div>
                  <div class="row how" inert={ending !== entry.id}>
                    {#each config.results as code (code)}
                      <button type="button" class="act grow" onclick={() => answer(entry, code)}>{L[config.ends[code - 1]]}</button>
                    {/each}
                    <button type="button" class="act" onclick={() => (ending = null)}>{L.back}</button>
                  </div>
                </div>
              {/if}
            </div>
          </div>
        </div>
      </article>
    {:else}
      <div class="none" in:dissolve><b>{L.none}</b>{L.none_text}</div>
    {/each}
  </div>

  {#if board.latest.length}
    <h2>{L.latest}</h2>
    {#each board.latest as row (row.id)}
      <div class="old" in:dissolve animate:flip={glide}>
        <span class="time">{when(row.at, desk.now, L)}</span><b>{kind(row, config.kinds)}</b><span>{row.street}</span>
        <span class:good={config.ends[row.result - 1] === "caught"}>{L[config.ends[row.result - 1]]}</span><span class="end">{(row.crew ?? []).join(", ")}</span>
      </div>
    {/each}
  {/if}
</div>

<style>
  .list {
    height: 100%;
    padding-bottom: calc(18 * var(--u));
    overflow-y: auto;
  }
  .open {
    position: relative;
  }
  .none {
    height: calc(170 * var(--u));
    border-radius: calc(16 * var(--u));
    background: rgba(255, 255, 255, 0.025);
  }
  article {
    position: relative;
    margin-bottom: calc(7 * var(--u));
    border-radius: calc(14 * var(--u));
    background: var(--glass-card);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.07), inset 0 calc(1 * var(--u)) 0 rgba(255, 255, 255, 0.1);
  }
  article::before {
    content: "";
    position: absolute;
    inset: 0;
    border-radius: inherit;
    background: linear-gradient(180deg, rgba(var(--accent-rgb), 0.36), rgba(var(--accent-rgb), 0.12) 70%);
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--accent), 0 0 0 calc(3 * var(--u)) rgba(150, 170, 200, 0.12);
    opacity: 0;
    transition: opacity 250ms var(--ease);
  }
  .chosen::before {
    opacity: 1;
  }
  .top {
    position: relative;
    display: grid;
    grid-template-columns: calc(44 * var(--u)) minmax(0, 1fr) minmax(0, auto);
    align-items: center;
    width: 100%;
    height: calc(66 * var(--u));
    padding: 0 calc(16 * var(--u));
    border: 0;
    border-radius: inherit;
    background: none;
    color: inherit;
    font: inherit;
    text-align: left;
    cursor: pointer;
    transition: background-color var(--dur-fast) var(--ease);
  }
  .top:hover {
    background: rgba(255, 255, 255, 0.03);
  }
  .n {
    font: 600 calc(20 * var(--u)) / 1 var(--font-head);
    color: var(--muted);
  }
  .top b,
  .top small {
    display: block;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
  }
  .top b {
    font: 600 calc(16.5 * var(--u)) / 1.45 var(--font-head);
  }
  .top small {
    font-size: calc(14.5 * var(--u));
    line-height: 1.45;
    color: var(--text-2);
  }
  .end {
    text-align: right;
  }
  .top .end {
    max-width: calc(320 * var(--u));
    padding-left: calc(16 * var(--u));
  }
  .top .has {
    color: var(--ok);
  }
  .top .waits {
    color: var(--warn);
  }
  .more {
    position: relative;
    padding: 0 calc(16 * var(--u)) calc(14 * var(--u)) calc(60 * var(--u));
  }
  dl {
    margin: calc(4 * var(--u)) 0 0;
  }
  dl div {
    display: flex;
    align-items: baseline;
    justify-content: space-between;
    gap: calc(20 * var(--u));
    box-shadow: inset 0 1px 0 var(--line-strong);
    font-size: calc(15 * var(--u));
    line-height: calc(42 * var(--u));
  }
  dt {
    flex: none;
    color: var(--text-2);
  }
  dd {
    margin: 0;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font: 600 calc(15.5 * var(--u)) / calc(42 * var(--u)) var(--font-head);
  }
  .acts {
    display: grid;
    margin-top: calc(8 * var(--u));
  }
  .row {
    grid-area: 1 / 1;
    display: flex;
    gap: calc(8 * var(--u));
    transition: opacity 250ms var(--ease), transform 250ms var(--ease), visibility 0s 0s;
  }
  .row .act {
    height: calc(46 * var(--u));
  }
  .how,
  .asks .row:not(.how) {
    opacity: 0;
    visibility: hidden;
    transition: opacity 150ms var(--ease), transform 250ms var(--ease), visibility 0s 150ms;
  }
  .how {
    transform: translateX(calc(14 * var(--u)));
  }
  .asks .row:not(.how) {
    transform: translateX(calc(-14 * var(--u)));
  }
  .asks .how {
    opacity: 1;
    visibility: visible;
    transform: none;
    transition: opacity 250ms var(--ease), transform 250ms var(--ease), visibility 0s 0s;
  }
  .grow {
    flex: 1;
    min-width: 0;
  }
  h2 {
    margin: calc(20 * var(--u)) 0 calc(6 * var(--u));
    font: 600 calc(16.5 * var(--u)) / 1.6 var(--font-head);
  }
  .old {
    grid-template-columns: calc(112 * var(--u)) 1fr 1.15fr 0.95fr 1.4fr;
  }
</style>
