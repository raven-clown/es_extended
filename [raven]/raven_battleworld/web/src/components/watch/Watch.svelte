<script>
  import Fixes from "./Fixes.svelte";
  import Names from "./Names.svelte";
  import Reports from "./Reports.svelte";
  import Roster from "./Roster.svelte";
  import { app, here, pick, shades } from "../../lib/store.svelte.js";
  import { fetchNui } from "../../lib/nui.js";
  import { dissolve } from "../../lib/motion.js";

  // Council mode: names over the heads, both sides at the edges, the reports, and what can be put right
  let { match, L } = $props();

  const watch = $derived(here.watch);
  const features = $derived(app.config.features);
  const tones = $derived(shades(match));
  const of = (side) => Object.values(match.people).filter((person) => person.side === side).sort((a, b) => Boolean(a.gone) - Boolean(b.gone) || a.place - b.place);
  const writes = (event) => /^(INPUT|TEXTAREA)$/.test(event.target?.tagName ?? "");

  function key(event) {
    if (event.repeat || writes(event)) return;
    if (event.code === "KeyX") fetchNui("unwatch");
    else if (event.code === "KeyH") {
      here.watch.shown = !watch.shown;
      fetchNui("names", { on: here.watch.shown });
    }
  }
</script>

<svelte:window onkeydown={key} />

<div class="watch" role="presentation" transition:dissolve={{ duration: 200 }} onfocusin={(e) => writes(e) && fetchNui("typing", { on: true })} onfocusout={(e) => writes(e) && fetchNui("typing", { on: false })}>
  {#if watch.shown}<Names {match} {tones} names={watch.names} picked={watch.picked} onpick={pick} />{/if}
  <Roster people={of(1)} shade={tones[1]} hands={watch.hands} picked={watch.picked} follow={watch.follow} {L} onpick={pick} />
  <Roster people={of(2)} shade={tones[2]} hands={watch.hands} picked={watch.picked} follow={watch.follow} {L} right onpick={pick} />
  {#if features.reports}<Reports {watch} {tones} {L} />{/if}
  {#if features.correct}<Fixes {match} person={match.people[watch.picked] ?? null} {L} />{/if}

  <div class="hint">
    <b>{L.watch}</b>
    <span>{L.watch_hint}</span>
    <div>
      {#each [["WASD", L.watch_fly], [L.mouse_right, L.watch_look], [L.mouse_left, L.watch_follow], ["H", L.watch_names], ["X", L.watch_leave]] as [name, what] (name)}<span><kbd>{name}</kbd>{what}</span>{/each}
    </div>
  </div>
</div>

<style>
  .watch {
    position: absolute;
    inset: 0;
  }
  .hint {
    position: absolute;
    left: 50%;
    bottom: calc(36 * 1vh / 10.8);
    display: grid;
    justify-items: center;
    transform: translateX(-50%);
    text-shadow: 0 1px 6px rgba(0, 0, 0, 0.9);
    font: 400 calc(16 * var(--u)) / 1.5 var(--font-body);
    white-space: nowrap;
    pointer-events: none;
  }
  b {
    font: 600 calc(20 * var(--u)) / 1.4 var(--font-head);
  }
  .hint div {
    display: flex;
    gap: calc(22 * var(--u));
    margin-top: calc(16 * var(--u));
    font: 600 calc(15.5 * var(--u)) / 1.5 var(--font-head);
  }
  .hint div span {
    display: flex;
    align-items: center;
    gap: calc(9 * var(--u));
  }
  kbd {
    min-width: calc(32 * var(--u));
    height: calc(32 * var(--u));
    padding: 0 calc(8 * var(--u));
    font-size: calc(15 * var(--u));
    text-shadow: none;
  }
</style>
