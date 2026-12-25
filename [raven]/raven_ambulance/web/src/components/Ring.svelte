<script>
  import Cards from "./Cards.svelte";
  import SubtleNumber from "./SubtleNumber.svelte";
  import { clock, fill, num } from "../lib/format.js";
  import { ring } from "../lib/view.js";
  import { dissolve } from "../lib/motion.js";

  let { view, gone, config, team, hold, list } = $props();

  const R = 186;
  const ROUND = 2 * Math.PI * R;
  const L = $derived(config.locale);
  const mode = $derived(view.mode);
  const now = $derived(ring(view, gone));
  const ends = $derived(mode.ends === undefined ? null : Math.max(0, Math.ceil(mode.ends - gone)));
  const time = $derived(now.kind === "until_back" && now.seconds < 60 ? num : clock);
  const small = $derived(now.seconds >= 600 ? "tiny" : now.kind !== "until_back" || now.seconds >= 60 ? "small" : "");
</script>

<div class="shade"></div>

<header>
  <b class="name">{mode.label}</b>
  <div class="facts">
    {#if team}<span>{L.team} <b>{fill(L.alive, { n: num(team.alive), all: num(team.all) })}</b></span>{/if}
    {#if ends !== null}<span>{L.ends} <b><SubtleNumber value={ends} format={clock} even /></b></span>{/if}
  </div>
</header>

<div class="ring">
  <svg viewBox="0 0 420 420">
    <circle cx="210" cy="210" r={R} fill="none" stroke="rgba(255,255,255,.13)" stroke-width="12" />
    <circle class="arc" cx="210" cy="210" r={R} fill="none" stroke="rgb(var(--accent-rgb))" stroke-width="12" stroke-linecap="round" stroke-dasharray={ROUND}
      stroke-dashoffset={ROUND * (1 - (now.kind === "ready" ? 1 : now.part))} opacity={now.part > 0 || now.kind === "ready" ? 1 : 0} transform="rotate(-90 210 210)" />
  </svg>
  {#key now.kind}
    <div class="in" in:dissolve={{ delay: 100 }} out:dissolve={{ duration: 120 }}>
      {#if now.kind === "ready"}
        <b class="word">{L.ready}</b>
      {:else}
        <span class="label">{L[now.kind]}</span>
        <b class="count {small}"><SubtleNumber value={now.seconds} format={time} even /></b>
      {/if}
    </div>
  {/key}
</div>

{#if mode.lives !== undefined}
  <p class="lives">{mode.lives > 0 ? fill(L.lives, { n: num(mode.lives) }) : L.no_lives}</p>
{/if}

<Cards {list} keys={view.keys} {hold} columns={3} centre />

<style>
  .shade {
    position: absolute;
    inset: 0;
    background: radial-gradient(48% 62% at 50% 42%, rgba(5, 8, 14, 0.72), rgba(5, 8, 14, 0.35) 70%, rgba(5, 8, 14, 0.75)),
      linear-gradient(0deg, #04070c 5%, transparent 46%);
  }

  header {
    position: absolute;
    left: var(--edge);
    right: var(--edge);
    top: calc(56 * var(--u));
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: calc(60 * var(--u));
  }

  .name {
    min-width: 0;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font: 600 calc(44 * var(--u)) / 1.5 var(--font-head);
  }

  .facts {
    flex: none;
    display: flex;
    gap: calc(30 * var(--u));
    font-size: calc(22 * var(--u));
    color: var(--text-2);
  }

  .facts b {
    margin-left: calc(6 * var(--u));
    font-family: var(--font-head);
    font-weight: 600;
    color: var(--text);
  }

  .ring {
    position: absolute;
    left: 50%;
    top: calc(50% - 320 * var(--u));
    width: calc(420 * var(--u));
    height: calc(420 * var(--u));
    margin-left: calc(-210 * var(--u));
  }

  svg {
    display: block;
    width: 100%;
    height: 100%;
  }

  .arc {
    transition: stroke-dashoffset 1s linear, opacity var(--dur) var(--ease);
  }

  .in {
    position: absolute;
    inset: 0;
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    text-align: center;
  }

  .label {
    max-width: calc(280 * var(--u));
    font-size: calc(21 * var(--u));
    line-height: 1.5;
    color: var(--text-2);
  }

  .count {
    --subtle-distance: 0.04em;
    --subtle-dur: 250ms;
    font: 600 calc(170 * var(--u)) / 1 var(--font-head);
    margin-bottom: calc(24 * var(--u));
  }

  .count.small {
    font-size: calc(104 * var(--u));
    line-height: 1.2;
  }

  .count.tiny {
    font-size: calc(84 * var(--u));
    line-height: 1.3;
  }

  .word {
    font: 600 calc(76 * var(--u)) / 1.5 var(--font-head);
  }

  .lives {
    position: absolute;
    left: 0;
    right: 0;
    top: calc(50% + 134 * var(--u));
    margin: 0;
    text-align: center;
    font-size: calc(22 * var(--u));
    color: var(--text-2);
  }
</style>
