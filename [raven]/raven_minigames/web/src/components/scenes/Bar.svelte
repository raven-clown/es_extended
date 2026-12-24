<script>
  import { untrack } from "svelte";
  import { box, hexagon } from "../../lib/draw.js";
  import Key from "../Key.svelte";

  let { view, note } = $props();

  // A spanner slides along a beam. Where it hit, a bolt sits afterwards
  const X = (at) => 40 + at * 520;
  const Y = 247;
  const from = $derived(X(view.from));
  const middle = $derived(X(view.from + view.size / 2));

  let bolts = $state([]);
  let last = 0;
  $effect(() => {
    if (view.round > last) {
      last = view.round;
      untrack(() => (bolts = [...bolts.slice(-7), middle]));
    }
  });
  const spanner = `M-13 -34L-10 -168Q-32 -178 -32 -202Q-32 -220 -18 -230L-15 -204L0 -194L15 -204L18 -230Q32 -220 32 -202Q32 -178 10 -168L13 -34A37 37 0 1 1 -13 -34Z${hexagon(0, 0, 23)}`;
</script>

<svg class="art" viewBox="0 0 600 400" aria-hidden="true">
  <ellipse class="floor" cx="300" cy="312" rx="300" ry="38" />
  <path class="b" d={box(32, 208, 536, 78, 2)} />
  <path class="b" d={box(18, 194, 564, 18, 5)} />
  <path class="b" d={box(18, 282, 564, 18, 5)} />
  <path class="z" d={box(from, 200, view.size * 520, 94, 7)} />
  {#if view.best}<path class="best" d={box(middle - view.best * 260, 201.500, view.best * 520, 91)} />{/if}
  <circle class="d" cx={middle} cy={Y} r="15" />
  {#each bolts as x, i (i)}
    <g class="come"><path class="nut" d={hexagon(x, Y, 21)} /><circle class="hole" cx={x} cy={Y} r="8" /></g>
  {/each}
  <g transform="translate({X(view.at)} {Y})">
    <g class="spanner"><path class="b" fill-rule="evenodd" d={spanner} /><path class="l dim" d="M-3 -58L-1 -148M5 -58L3 -148" /><path class="l lit" d={hexagon(0, 0, 23)} /></g>
  </g>
</svg>
<Key x={300} y={336} key={note.keys[0]} down={view.held.length > 0} now />
