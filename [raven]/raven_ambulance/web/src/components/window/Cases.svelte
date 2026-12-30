<script>
  import { flip } from "svelte/animate";
  import Pick from "./Pick.svelte";
  import Segmented from "./Segmented.svelte";
  import Sign from "./Sign.svelte";
  import SubtleNumber from "../SubtleNumber.svelte";
  import { actions, callable, far, free, span, waiting } from "../../lib/desk.js";
  import { callBack, desk, op, waypoint } from "../../lib/desk.svelte.js";
  import { clock, fill } from "../../lib/format.js";
  import { dissolve, glideOut, reduced } from "../../lib/motion.js";
  import { more } from "../../lib/scroll.js";

  let { list, board, setup, L, onpick, onmark } = $props();

  const place = (entry) => [entry.street, setup.zones?.[entry.zone - 1]?.label].filter(Boolean).join(", ");
  const glide = { duration: () => (reduced() ? 0 : 250), easing: glideOut };
  const LOOK = { take: "go", release: "bad" };
  const own = (name, entry) => op(name, name === "take" ? entry.n : undefined);
</script>

<section>
  <header>
    <Segmented items={[{ name: "long", label: L.sort_long }, { name: "near", label: L.sort_near }]} value={desk.sort} onchange={(name) => (desk.sort = name)} />
    <span>{fill(L.waiting_n, { n: waiting(list) })}</span>
  </header>

  <div class="list" use:more>
    {#each list as entry (entry.n)}
      {@const open = desk.selected === entry.n}
      {@const send = open ? free(entry, board, setup) : []}
      <article class="t-acc {entry.crew.length ? 'has' : 'waits'}" class:picked={open} data-open={open} animate:flip={glide} in:dissolve out:dissolve={{ duration: 120 }}>
        <button type="button" class="top" aria-expanded={open} onclick={() => onpick(entry)}>
          <span class="share" style="transform:scaleX({entry.part})"></span>
          <span class="who">
            <span class="name"><b>{entry.name}</b>{#if entry.count > 1}<i class="chip">{fill(L.more_people, { n: entry.count - 1 })}</i>{/if}{#if entry.marked}<i class="chip warn">{L.marked}</i>{/if}</span>
            <small>{place(entry)}</small>
          </span>
          <span class="end"><b>{entry.crew.length ? (entry.state === "mine" ? L.you : entry.names[0]) : far(entry.meters, L)}</b><small>{span(entry.waited, L)}</small></span>
        </button>
        <div class="t-acc-panel">
          <div class="t-acc-panel-inner" inert={!open}>
            <div class="more">
              {#if open}
                {#if entry.left !== null}
                  <div class="clock"><small>{L.up_in}</small><b><SubtleNumber value={entry.left} format={clock} even /></b></div>
                  <div class="r-bar"><i style="transform:translateX({-entry.part * 100}%)"></i></div>
                {/if}
                <dl>
                  {#if entry.crew.length}<dt>{L.distance}</dt><dd>{far(entry.meters, L)}</dd>{/if}
                  {#if entry.number}<dt>{L.number}</dt><dd>{entry.number}</dd>{/if}
                  <dt>{L.called_for}</dt><dd>{span(entry.waited, L)}{entry.calls > 1 ? `, ${fill(L.calls, { n: entry.calls })}` : ""}</dd>
                  {#if entry.crew.length || entry.want > 1}<dt>{L.medics}</dt><dd>{entry.names.join(", ") || "-"}{entry.want > 1 ? ` (${entry.crew.length}/${entry.want})` : ""}</dd>{/if}
                  {#if entry.held}<dt>{L.asked}</dt><dd>{board.medics.get(entry.asked)?.name ?? ""}</dd>{/if}
                  {#if entry.note}<dt>{L.note}</dt><dd>{entry.note}</dd>{/if}
                </dl>
                <div class="acts">
                  {#each actions(entry, board, setup) as name (name)}
                    <button type="button" class="act grow {LOOK[name] ?? ''}" onclick={() => own(name, entry)}>{L[`do_${name}`]}</button>
                  {/each}
                  {#if send.length}
                    <div class="grow" class:whole={callable(entry)}><Pick title={L.send} items={send.map((medic) => ({ value: medic.id, label: medic.name, right: far(medic.meters, L) }))} onpick={(id) => op("send", entry.n, id)} /></div>
                  {/if}
                  {#if callable(entry)}<button type="button" class="act grow" onclick={() => callBack(entry)}><Sign name="phone" size={16} />{L.call_back}</button>{/if}
                  <button type="button" class="act" class:grow={callable(entry)} onclick={() => waypoint(entry.x, entry.y)}><Sign name="pin" size={16} />{L.waypoint}</button>
                  {#if board.me.may && setup.blacklist && !entry.marked && !entry.note}
                    <button type="button" class="act square" onclick={() => onmark({ case: entry.n, name: entry.name })} aria-label={L.mark} title={L.mark}><Sign name="flag" size={16} /></button>
                  {/if}
                </div>
              {/if}
            </div>
          </div>
        </div>
      </article>
    {:else}
      <div class="none" in:dissolve><Sign name="check" size={30} />{L.no_cases}</div>
    {/each}
  </div>
</section>

<style>
  section {
    position: absolute;
    left: calc(18 * var(--u));
    top: calc(18 * var(--u));
    bottom: 0;
    width: calc(380 * var(--u));
    display: flex;
    flex-direction: column;
  }
  header {
    flex: none;
    display: flex;
    align-items: center;
    justify-content: space-between;
    margin-bottom: calc(12 * var(--u));
    font-size: calc(14.5 * var(--u));
    color: var(--text-2);
  }
  .list {
    position: relative;
    flex: 1;
    min-height: 0;
    padding-bottom: calc(18 * var(--u));
    overflow-y: auto;
  }
  article {
    --tone: rgba(var(--accent-rgb), 0.15);
    position: relative;
    margin-bottom: calc(8 * var(--u));
    border-radius: calc(14 * var(--u));
    background: linear-gradient(180deg, rgba(30, 36, 50, 0.94), rgba(12, 15, 23, 0.94));
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.07), inset 0 calc(1 * var(--u)) 0 rgba(255, 255, 255, 0.1);
  }
  article.has {
    --tone: rgba(var(--ok-rgb), 0.12);
  }
  article::after {
    content: "";
    position: absolute;
    inset: 0;
    border-radius: inherit;
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--accent), inset 0 0 calc(26 * var(--u)) rgba(var(--accent-rgb), 0.28);
    opacity: 0;
    pointer-events: none;
    transition: opacity 250ms var(--ease);
  }
  .picked::after {
    opacity: 1;
  }
  .top {
    position: relative;
    display: flex;
    align-items: center;
    gap: calc(12 * var(--u));
    width: 100%;
    height: calc(70 * var(--u));
    padding: 0 calc(16 * var(--u));
    overflow: hidden;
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
    background: rgba(255, 255, 255, 0.035);
  }
  .share {
    position: absolute;
    inset: 0;
    background: var(--tone);
    transform-origin: left;
    transition: transform 1000ms linear, background-color 250ms var(--ease);
  }
  .who {
    position: relative;
    flex: 1;
    min-width: 0;
  }
  .name {
    display: flex;
    align-items: center;
    gap: calc(8 * var(--u));
  }
  .chip {
    font-style: normal;
  }
  .top b,
  .top small {
    display: block;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
  }
  .top b {
    font: 600 calc(17 * var(--u)) / 1.5 var(--font-head);
  }
  .top small {
    font-size: calc(13.5 * var(--u));
    line-height: 1.5;
    color: var(--text-2);
  }
  .end {
    position: relative;
    flex: none;
    max-width: calc(130 * var(--u));
  }
  .end b {
    font-size: calc(15 * var(--u));
    line-height: 1.7;
  }
  .more {
    padding: calc(6 * var(--u)) calc(16 * var(--u)) calc(16 * var(--u));
  }
  .clock {
    display: flex;
    align-items: baseline;
    justify-content: space-between;
    color: var(--text-2);
    font-size: calc(14.5 * var(--u));
  }
  .clock small {
    font-size: inherit;
  }
  .clock b {
    font: 600 calc(26 * var(--u)) / 1.2 var(--font-head);
    color: var(--text);
  }
  .r-bar {
    height: calc(8 * var(--u));
    margin: calc(6 * var(--u)) 0 calc(8 * var(--u));
    background: rgba(255, 255, 255, 0.12);
  }
  .r-bar i {
    transition: transform 1000ms linear;
  }
  dl {
    display: grid;
    grid-template-columns: auto minmax(0, 1fr);
    margin: 0;
    font-size: calc(14.5 * var(--u));
    line-height: calc(29 * var(--u));
  }
  dt {
    color: var(--text-2);
  }
  dd {
    margin: 0 0 0 calc(16 * var(--u));
    overflow: hidden;
    text-overflow: ellipsis;
    text-align: right;
    white-space: nowrap;
    font-weight: 500;
  }
  .acts {
    display: flex;
    flex-wrap: wrap;
    gap: calc(8 * var(--u));
    margin-top: calc(12 * var(--u));
  }
  .grow {
    flex: 1 1 calc(130 * var(--u));
  }
  .whole {
    flex-basis: 100%;
  }
</style>
