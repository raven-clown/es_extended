<script>
  import { ARROWS, labelOf } from "../../lib/keys.js";
  import { times } from "../../lib/draw.js";
  import At from "../At.svelte";

  let { view, note, texts } = $props();

  // Blocks that sink when they are pressed. Arrows and WASD lie like on a keyboard
  const PLACES = { UP: [0, 0], W: [0, 0], RIGHT: [1, 0], D: [1, 0], LEFT: [0, 1], A: [0, 1], DOWN: [1, 1], S: [1, 1] };
  const blocks = $derived.by(() => {
    const cross = note.keys.length <= 4 && (note.keys.every((key) => key in ARROWS) || note.keys.every((key) => "WASD".includes(key)));
    const columns = cross ? 2 : Math.ceil(note.keys.length / 2);
    return note.keys
      .map((key, i) => ({ key, at: cross ? PLACES[key] : [i % columns, Math.floor(i / columns)] }))
      .map(({ key, at: [a, b] }) => ({ key, x: 300 + (a - b - (columns - 2) / 2) * 92, y: 100 + (a + b - (columns - 2) / 2) * 52, depth: a + b }))
      .sort((one, other) => one.depth - other.depth);
  });
  const fit = $derived(note.keys.length > 6 ? 0.8 : note.keys.length > 4 ? 0.9 : 1);
</script>

<svg class="art" viewBox="0 0 600 400" aria-hidden="true">
  <ellipse class="floor" cx="300" cy="300" rx="250" ry="32" />
  <g transform="translate(300 170) scale({fit}) translate(-300 -170)">
    {#each blocks as { key, x, y } (key)}
      <g class="block" class:lit={view.lit === key} class:bad={view.lit === key && view.mark === "miss"} transform="translate({x} {y})">
        <circle class="lamp" cy="22" r="130" />
        <path class="side" d="M-82 21V40L0 85L82 40V21L0 66Z" /><path class="l" d="M0 66V85" style:stroke-width="2" />
        <g class="top">
          <path class="side" d="M-82 0V18L0 63L82 18V0L0 45Z" />
          <path class="b" d="M0 -45L82 0L0 45L-82 0Z" /><path class="glowing" d="M0 -45L82 0L0 45L-82 0Z" />
          <g transform="scale(1 .55)">
            {#if key in ARROWS}<path class="arrow" transform="rotate({ARROWS[key]})" d="M0 19V-19M-14 -5L0 -19L14 -5" />
            {:else}<text class="t" y="16" font-size={key.length > 1 ? 26 : 46}>{labelOf(key)}</text>{/if}
          </g>
        </g>
      </g>
    {/each}
  </g>
</svg>
<At x={300} y={344}>
  <div class="chip on"><i></i>{view.watching ? texts.watch : texts.repeatIt}</div>
  <div class="steps">{#each times(view.length) as i (i)}<i class:on={i < view.at}></i>{/each}</div>
</At>
