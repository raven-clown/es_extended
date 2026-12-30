<script>
  import { fade } from "svelte/transition";
  import { keys, state } from "../lib/plate.js";

  let { plate, setup, leaving = false, swap = false } = $props();

  const still = matchMedia("(prefers-reduced-motion: reduce)").matches;
  const soon = { duration: still ? 0 : 150, delay: still ? 0 : 70 };
  const away = { duration: still ? 0 : 90 };

  const ROUND = 2 * Math.PI * 34;
  const DROP = "M12 3.5c3.4 4 5.6 6.9 5.6 10a5.6 5.6 0 0 1-11.2 0c0-3.1 2.2-6 5.6-10Z";
  const LEAF = "M5 19c0-8.6 5.2-13.4 14-14 .6 8.6-3.6 14-11.4 13.4M5 20.5c1.2-4.6 3.8-7.6 7.6-9.4";
  const CHECK = "m5.5 12.6 4.3 4.2 8.7-9.4";

  const texts = $derived(setup.texts);
  const shows = $derived(setup.look?.show ?? {});
  const feeds = $derived(shows.fertiliser !== false && setup.fertiliser !== false);
  const name = $derived(plate.work ?? (plate.place ? setup.places[plate.place - 1] : setup.kinds[plate.kind - 1]));
  const line = $derived(plate.work || plate.place ? null : state(plate, texts));
  const list = $derived(keys(plate, setup));
  const small = $derived(Boolean(plate.place || plate.work));
</script>

{#snippet icon(path)}
  <svg class="icon" viewBox="0 0 24 24"><path d={path} /></svg>
{/snippet}

<div class={["whole", { leaving, swap, small }]}>
  <div class={["board", { small }]}>
    <div class={["medal", { lone: plate.place }]}>
      <svg viewBox="0 0 84 84">
        <circle class="rest" cx="42" cy="42" r="34" />
        {#if plate.work}
          <circle class="ring turn" cx="42" cy="42" r="34" stroke-dasharray={ROUND} style="--round:{ROUND};--time:{plate.duration}ms" />
        {:else if !plate.place && plate.percent > 0}
          <circle class="ring" cx="42" cy="42" r="34" stroke-dasharray="{(ROUND * plate.percent) / 100} {ROUND}" />
        {/if}
      </svg>
      {#if plate.place || plate.work}
        <span class="sign">{@render icon(plate.place ? DROP : LEAF)}</span>
      {:else if plate.ready}
        <span class="sign ready">{@render icon(CHECK)}</span>
      {:else}
        <span class="percent">{plate.percent}<i>%</i></span>
      {/if}
    </div>

    <div class="body">
      <div class="top">
        <b>{name}</b>
        {#if line && !plate.ready && shows.time !== false}<em>{line.text}</em>{/if}
      </div>
      {#if line}
        {#if plate.ready}
          <div class="line good"><span>{line.text}</span></div>
        {/if}
        {#if shows.water !== false && !plate.ready}
          <div class={["line", { bad: plate.dry }]}>
            {@render icon(DROP)}
            <span class="bar"><i class={{ bad: plate.water < 20 }} style="transform:translateX({plate.water - 100}%)"></i></span>
            <span class="value">{plate.dry ? texts.dry : `${plate.water}%`}</span>
          </div>
        {/if}
        {#if (feeds && (!plate.ready || plate.food > 0)) || plate.other}
          <div class={["line", { none: !plate.food }]}>
            {#if feeds && (!plate.ready || plate.food > 0)}
              {@render icon(LEAF)}
              <span>{plate.food ? setup.foods[plate.food - 1] : texts.no_fertiliser}</span>
            {/if}
            {#if plate.other}<em>{texts.other}</em>{/if}
          </div>
        {/if}
      {/if}
    </div>
  </div>

  <div class="rows">
    {#key list.map((entry) => entry.text).join()}
      <div class="keys" in:fade={soon} out:fade={away}>
        {#each list as entry (entry.text)}
          <span class={["hint", { bare: !entry.key }]}>
            {#if entry.key}<kbd>{entry.key}</kbd>{/if}{entry.text}
          </span>
        {/each}
      </div>
    {/key}
  </div>
</div>

<style>
  .whole {
    display: flex;
    flex-direction: column;
    align-items: center;
    gap: calc(12 * var(--u));
    animation: come var(--dur) var(--ease) both;
  }
  .whole.small {
    gap: calc(17 * var(--u));
  }
  .whole.leaving {
    animation: go var(--quick) var(--ease) both;
  }
  /* The same plant in another state: the new one comes over the old one */
  .whole.swap {
    animation: over var(--dur) var(--ease) both;
  }
  .whole.swap.leaving {
    animation: under var(--quick) 30ms var(--ease) both;
  }
  @keyframes over {
    from {
      opacity: 0;
    }
  }
  @keyframes under {
    to {
      opacity: 0;
    }
  }
  @keyframes come {
    from {
      opacity: 0;
      transform: translateY(calc(8 * var(--u)));
    }
  }
  @keyframes go {
    to {
      opacity: 0;
      transform: translateY(calc(5 * var(--u)));
    }
  }

  .board {
    position: relative;
    display: flex;
    align-items: center;
    min-width: calc(232 * var(--u));
    max-width: calc(330 * var(--u));
    height: calc(84 * var(--u));
    padding: 0 calc(18 * var(--u)) 0 calc(94 * var(--u));
    border-radius: calc(42 * var(--u)) calc(14 * var(--u)) calc(14 * var(--u)) calc(42 * var(--u));
    background: linear-gradient(180deg, rgba(15, 17, 22, 0.9), rgba(6, 7, 10, 0.94));
    box-shadow:
      inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.085),
      inset 0 calc(1 * var(--u)) 0 rgba(255, 255, 255, 0.1),
      0 0 0 calc(2.5 * var(--u)) rgba(5, 6, 9, 0.45),
      0 calc(10 * var(--u)) calc(22 * var(--u)) rgba(0, 0, 0, 0.42);
  }
  .board.small {
    min-width: 0;
    height: calc(58 * var(--u));
    padding-left: calc(92 * var(--u));
    border-radius: calc(29 * var(--u)) calc(14 * var(--u)) calc(14 * var(--u)) calc(29 * var(--u));
  }

  .medal {
    position: absolute;
    left: calc(-4 * var(--u));
    top: 50%;
    display: grid;
    place-items: center;
    width: calc(88 * var(--u));
    height: calc(88 * var(--u));
    margin-top: calc(-44 * var(--u));
    border-radius: 50%;
    background: radial-gradient(circle at 50% 0, #1c2028, #0a0c11 72%);
    box-shadow:
      inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.09),
      inset 0 calc(1 * var(--u)) 0 rgba(255, 255, 255, 0.14),
      0 0 0 calc(3 * var(--u)) rgba(5, 6, 9, 0.85),
      0 0 0 calc(4 * var(--u)) rgba(255, 255, 255, 0.08);
  }
  .small .medal {
    width: calc(74 * var(--u));
    height: calc(74 * var(--u));
    margin-top: calc(-37 * var(--u));
  }
  .medal > svg {
    position: absolute;
    inset: calc(2 * var(--u));
    transform: rotate(-90deg);
  }
  .medal.lone > svg {
    display: none;
  }
  .rest,
  .ring {
    fill: none;
    stroke-width: 6;
  }
  .rest {
    stroke: rgba(255, 255, 255, 0.075);
  }
  .ring {
    stroke: var(--accent);
    stroke-linecap: round;
    transition: stroke-dasharray var(--dur) var(--ease);
  }
  .turn {
    animation: turn var(--time) linear both;
  }
  @keyframes turn {
    from {
      stroke-dashoffset: var(--round);
    }
    to {
      stroke-dashoffset: 0;
    }
  }

  .percent {
    font-size: calc(23 * var(--u));
    font-weight: 600;
    line-height: 1;
  }
  .percent i {
    margin-left: calc(1 * var(--u));
    font-size: calc(12 * var(--u));
    font-style: normal;
    color: var(--quiet);
  }
  .sign {
    --icon: calc(28 * var(--u));
    color: var(--text);
  }
  .sign.ready {
    --icon: calc(34 * var(--u));
    color: var(--accent);
  }

  .icon {
    flex: none;
    width: var(--icon, calc(15 * var(--u)));
    height: var(--icon, calc(15 * var(--u)));
    fill: none;
    stroke: currentColor;
    stroke-width: 1.9;
    stroke-linecap: round;
    stroke-linejoin: round;
  }

  .body {
    display: grid;
    gap: calc(5 * var(--u));
    min-width: 0;
    width: 100%;
  }
  .top {
    display: flex;
    align-items: baseline;
    gap: calc(8 * var(--u));
    min-width: 0;
  }
  .top b {
    overflow: hidden;
    font-size: calc(16 * var(--u));
    font-weight: 600;
    line-height: 1.25;
    text-overflow: ellipsis;
    white-space: nowrap;
  }
  em {
    flex: none;
    margin-left: auto;
    padding-left: calc(6 * var(--u));
    font-size: calc(13.5 * var(--u));
    font-style: normal;
    color: var(--quiet);
  }
  .line {
    display: flex;
    align-items: center;
    gap: calc(7 * var(--u));
    height: calc(17 * var(--u));
    font-size: calc(13.5 * var(--u));
    line-height: 1;
    color: #d5dbe6;
    white-space: nowrap;
  }
  .line.none {
    color: var(--muted);
  }
  .line.good {
    color: var(--accent);
  }
  .line.bad {
    color: rgb(var(--red-rgb));
  }
  .bar {
    position: relative;
    flex: 1;
    overflow: hidden;
    height: calc(6 * var(--u));
    border-radius: 999px;
    background: rgba(3, 5, 9, 0.78);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.1);
  }
  .bar i {
    display: block;
    height: 100%;
    border-radius: 999px;
    background: #ffffff;
    transition:
      transform var(--dur) var(--ease),
      background-color var(--dur) var(--ease);
  }
  .bar i.bad {
    background: rgb(var(--red-rgb));
  }
  .value {
    min-width: calc(32 * var(--u));
    text-align: right;
  }

  .rows {
    display: grid;
    justify-items: center;
  }
  .keys {
    grid-area: 1 / 1;
    display: flex;
    gap: calc(16 * var(--u));
    min-height: calc(24 * var(--u));
  }
  .hint {
    display: flex;
    align-items: center;
    gap: calc(8 * var(--u));
    font-size: calc(14 * var(--u));
    font-weight: 600;
    white-space: nowrap;
    text-shadow:
      0 0 calc(3 * var(--u)) rgba(0, 0, 0, 0.9),
      0 calc(1 * var(--u)) calc(6 * var(--u)) rgba(0, 0, 0, 0.8);
  }
  .hint.bare {
    padding: 0 calc(12 * var(--u));
    border-radius: 999px;
    background: rgba(8, 10, 14, 0.8);
    color: var(--text-2);
    text-shadow: none;
  }
  kbd {
    display: grid;
    place-items: center;
    min-width: calc(24 * var(--u));
    height: calc(24 * var(--u));
    padding: 0 calc(6 * var(--u));
    border-radius: 999px;
    background: radial-gradient(circle at 50% 0, #1b202c, #05070c 75%);
    box-shadow:
      inset 0 0 0 calc(1.5 * var(--u)) var(--accent),
      0 0 0 calc(2 * var(--u)) rgba(5, 7, 12, 0.75);
    font-family: inherit;
    font-size: calc(12.5 * var(--u));
    font-weight: 600;
    line-height: 1;
    text-shadow: none;
  }
</style>
