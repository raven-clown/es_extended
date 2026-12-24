<script>
  import { arc, box, ray, times } from "../../lib/draw.js";
  import Key from "../Key.svelte";

  let { view, note } = $props();

  // A gauge on a pipe
  const [X, Y] = [300, 148];
  const turn = (at) => -130 + at * 260;
  const middle = $derived(view.from + view.size / 2);
</script>

<svg class="art" viewBox="0 0 600 400" aria-hidden="true">
  <ellipse class="floor" cx="300" cy="330" rx="290" ry="36" />
  <path class="b" d={box(30, 268, 540, 44, 6)} />
  {#each [56, 196, 390, 530] as x (x)}<path class="b" d={box(x, 258, 16, 64, 5)} />{/each}
  <path class="b" d={box(278, 240, 44, 34, 4)} />
  <circle class="b" cx={X} cy={Y} r="116" /><circle class="d" cx={X} cy={Y} r="101" />
  <path class="flat" stroke="#262a35" style:stroke-width="13" d={arc(X, Y, 82, -130, 130)} />
  <path class="flat" stroke="var(--red)" style:stroke-width="13" d={arc(X, Y, 82, 122, 130)} />
  <path class="flat kind half" style:stroke-width="13" d={arc(X, Y, 82, turn(view.from), turn(view.from + view.size))} />
  {#if view.best}<path class="flat kind" style:stroke-width="13" d={arc(X, Y, 82, turn(middle - view.best / 2), turn(middle + view.best / 2))} />{/if}
  {#each times(14) as i (i)}<path class="l" d={ray(X, Y, 64, 70, turn(i / 13))} />{/each}
  <path class="g" d={box(268, 184, 64, 34, 8)} />
  <text class="t" x={X} y="209" font-size="24">{Math.round(view.at * 100)}</text>
  <path class="hand" d={ray(X, Y, -16, 78, turn(view.at))} />
  <circle class="nut" cx={X} cy={Y} r="9" />
</svg>
<Key x={300} y={350} key={note.keys[0]} down={view.holding} now={!view.holding} />
