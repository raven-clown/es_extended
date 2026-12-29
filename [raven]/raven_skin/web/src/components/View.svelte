<script>
  import Icon from "./Icon.svelte";
  import Slide from "./Slide.svelte";
  import { call, t, ui } from "../lib/ui.svelte.js";

  // The camera, next to the panel
  const ZONES = ["full", "head", "body", "legs", "feet"];
  const ICONS = { full: "full", head: "face", body: "bust", legs: "pants", feet: "shoes" };

  let bright = $state(Number(ui.view.bright) || 0);
  let alone = $state(!!ui.view.people && ui.view.hide !== false);
  let hands = $state(false);
  let lit = $state(false);

  const zone = $derived(ui.zone === "face" ? "head" : ui.zone);
  const word = (key) => ui.locale.view?.[key] ?? key;

  function look(name) {
    ui.zone = name;
    call("focus", { name });
  }
  function light(n) {
    bright = n;
    call("light", { level: n });
  }
</script>

<div class="view" data-side={ui.side}>
  <div class="set" style="--at:{Math.max(0, ZONES.indexOf(zone))}">
    <span class="mark"></span>
    {#each ZONES as name (name)}
      <button type="button" aria-pressed={zone === name} title={word(name)} aria-label={word(name)} onclick={() => look(name)}><Icon name={ICONS[name]} size={21} /></button>
    {/each}
  </div>
  <div class="set">
    {#if ui.view.light}
      <button type="button" class:on={bright > 0} title={word("light")} aria-label={word("light")} aria-expanded={lit} onclick={() => (lit = !lit)}><Icon name="light" size={21} /></button>
      <div class="lamp" class:lit inert={!lit}><Slide value={bright} max={10} onchange={light} label={word("light")} /></div>
    {/if}
    <button type="button" class:on={hands} title={word("hands")} aria-label={word("hands")} aria-pressed={hands} onclick={() => ((hands = !hands), call("hands", { on: hands }))}><Icon name="hands" size={21} /></button>
    {#if ui.view.people}<button type="button" class:on={alone} title={word("people")} aria-label={word("people")} aria-pressed={alone} onclick={() => ((alone = !alone), call("people", { on: alone }))}><Icon name="alone" size={21} /></button>{/if}
  </div>
</div>

<style>
  .view {
    display: grid;
    align-content: end;
    gap: calc(10 * var(--u));
  }
  .set {
    --one: calc(46 * var(--u));
    --gap: calc(4 * var(--u));
    position: relative;
    display: grid;
    grid-auto-rows: var(--one);
    width: calc(var(--one) + 2 * var(--gap));
    padding: var(--gap);
    border-radius: calc(27 * var(--u));
    background: radial-gradient(calc(300 * var(--u)) calc(150 * var(--u)) at 6% 0, var(--wash), transparent 72%), rgba(8, 11, 18, 0.72);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--edge), 0 0 0 calc(3 * var(--u)) var(--frame-ring);
  }
  .mark {
    position: absolute;
    top: var(--gap);
    left: var(--gap);
    width: var(--one);
    height: var(--one);
    border-radius: 50%;
    background: linear-gradient(180deg, rgba(var(--accent-rgb), 0.5), rgba(var(--accent-rgb), 0.2) 60%, rgba(5, 12, 20, 0.6));
    transform: translateY(calc(var(--at) * 100%));
    transition: transform var(--dur) var(--ease);
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--accent);
  }
  button {
    position: relative;
    display: grid;
    place-items: center;
    padding: 0;
    border: 0;
    border-radius: 50%;
    background: none;
    color: var(--muted);
    cursor: pointer;
    transition: color var(--dur) var(--ease);
  }
  button:hover {
    color: var(--text);
  }
  button[aria-pressed="true"],
  .on,
  .on:hover {
    color: var(--accent);
  }
  .lamp {
    position: absolute;
    top: 0;
    width: calc(190 * var(--u));
    padding: calc(15 * var(--u)) calc(14 * var(--u));
    border-radius: calc(18 * var(--u));
    background: radial-gradient(calc(300 * var(--u)) calc(150 * var(--u)) at 6% 0, var(--wash), transparent 72%), rgba(8, 11, 18, 0.72);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--edge), 0 0 0 calc(3 * var(--u)) var(--frame-ring);
    opacity: 0;
    visibility: hidden;
    transform: scale(0.97);
    transition:
      opacity var(--dur-fast) var(--ease),
      transform var(--dur) var(--ease),
      visibility 0s var(--dur-fast);
  }
  [data-side="right"] .lamp {
    right: calc(100% + 8 * var(--u));
    transform-origin: right top;
  }
  [data-side="left"] .lamp {
    left: calc(100% + 8 * var(--u));
    transform-origin: left top;
  }
  .lit {
    opacity: 1;
    visibility: visible;
    transform: none;
    transition:
      opacity var(--dur) var(--ease),
      transform var(--dur) var(--ease),
      visibility 0s;
  }
</style>
