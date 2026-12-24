<script>
  import { box } from "../../lib/draw.js";
  import { MARK } from "../../lib/games/timing.js";
  import Count from "../Count.svelte";
  import Key from "../Key.svelte";
  import Line from "../Line.svelte";

  let { view, note } = $props();
  const uid = $props.id();

  // The beats run through a heart
  const X = (at) => 14 + at * 580;
  const HEART = "M130 268C42 214 58 136 104 136C120 136 130 148 130 158C130 148 140 136 156 136C202 136 218 214 130 268Z";
  const SPIKE = "l9 -12l9 12h6l7 13l11 -92l12 118l8 -39h6";
  const seen = $derived(view.beats.filter((beat) => beat.at < 1.02).sort((a, b) => a.at - b.at));
  const line = $derived(`M14 200${seen.map((beat) => `H${(X(beat.at) - 42).toFixed(1)}${SPIKE}`).join("")}H590`);
</script>

<svg class="art" viewBox="0 0 600 400" aria-hidden="true">
  <circle class="lamp" cx="130" cy="200" r="130" />
  {#if view.half * 580 > 58}<path class="z" d={box(X(MARK - view.half), 180, view.half * 1160, 40, 8)} />{/if}
  <g class="heart" class:throb={view.held.length > 0}>
    <path class="b kindly" d={HEART} />
    <clipPath id="{uid}-heart"><path d={HEART} /></clipPath>
    <rect class="k-fill" clip-path="url(#{uid}-heart)" x={X(MARK - view.half)} y="120" width={view.half * 1160} height="160" />
  </g>
  <mask id="{uid}-ends" maskUnits="userSpaceOnUse" x="0" y="0" width="600" height="400"><rect width="600" height="400" fill="url(#g-ends)" /></mask>
  <g mask="url(#{uid}-ends)">
    <Line d={line} w={3} kind="lit" />
    {#each seen as beat (beat.id)}
      {#if beat.good || beat.gone}<path class={beat.good ? "l good" : "l bad"} style:stroke-width="3" d="M{(X(beat.at) - 42).toFixed(1)} 200{SPIKE}" />{/if}
    {/each}
  </g>
</svg>
<Key x={130} y={314} key={note.keys[0]} down={view.held.length > 0} now />
<Count x={572} y={64} now={view.done} all={view.length} />
