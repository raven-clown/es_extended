<script>
  import { ARROWS, labelOf } from "../../lib/keys.js";

  let { view, note } = $props();

  // A keyboard seen from the front edge. The letters to press float above it
  const ROWS = [[..."1234567890"], [..."QWERTYUIOP"], [..."ASDFGHJKL"], [..."ZXCVBNM"]];
  const BOARD = ROWS.flatMap((row, r) => {
    const size = 0.86 + r * 0.07;
    return row.map((key, i) => ({ key, x: 306 + (i - 4.9 + r * 0.3) * 52 * size, y: 150 + r * 43, w: 45 * size, text: 15 * size + 1 }));
  });
  const wide = (x, y, w, key) => ({ key, x, y, w, text: 15, label: labelOf(key) });
  // The others only show when a game asks for one
  const more = $derived([wide(196, 322, 200, "SPACE"), wide(66, 279, 66, "SHIFT"), wide(28, 193, 46, "TAB"), wide(536, 236, 66, "ENTER")]
    .filter((one) => note.keys.includes(one.key))
    .concat(["LEFT", "DOWN", "RIGHT", "UP"].filter((key) => note.keys.includes(key)).map((key) => wide({ LEFT: 446, DOWN: 494, RIGHT: 542, UP: 494 }[key], key === "UP" ? 279 : 322, 44, key))));
  // Room for the row below
  const up = $derived(more.some((one) => one.y > 300) ? 44 : 0);
  const shape = ({ x, y, w }) => `M${(x + 5).toFixed(1)} ${y}h${(w - 8).toFixed(1)}q3 0 3.600 3l3 28q.4 5 -4 5h${(2 - w).toFixed(1)}q-4 0 -3.600 -5l2.600 -28q.4 -3 3.400 -3z`;

  const now = $derived(view.phase === "play" ? view.row[view.at] : null);
  const gap = $derived(Math.min(60, 540 / view.row.length));
  const x = (i) => 300 + (i - (view.row.length - 1) / 2) * gap;
  const stateOf = (i) => (i < view.at || view.reason === "won" ? "ok" : i === view.at ? (view.mark === "miss" ? "bad" : "now") : "");
</script>

{#snippet arrow(key, x, y, size)}
  <path class="arrow" transform="translate({x} {y}) rotate({ARROWS[key]}) scale({size})" d="M0 9V-9M-7 -2L0 -9L7 -2" />
{/snippet}

<svg class="art" viewBox="0 0 600 400" aria-hidden="true">
  <ellipse class="floor" cx="300" cy="330" rx="280" ry="36" />
  <g transform="translate(0 {-up})">
  {#each [...BOARD, ...more] as one (one.key)}
    <g class="keycap" class:used={note.keys.includes(one.key)} class:now={one.key === now}>
      <path d={shape(one)} />
      {#if one.key in ARROWS}{@render arrow(one.key, one.x + one.w / 2, one.y + 18, 0.8)}
      {:else}<text class="t" x={one.x + one.w / 2} y={one.y + 24} font-size={one.text}>{one.label ?? one.key}</text>{/if}
    </g>
  {/each}
  {#each view.row as key, i (i)}
    <g class="letter {stateOf(i)}">
      {#if key in ARROWS}{@render arrow(key, x(i), 88, 1.9)}
      {:else}<text class="t out" x={x(i)} y="106" font-size={key.length > 1 ? Math.min(22, (gap - 6) / (labelOf(key).length * 0.62)) : gap * 0.8}>{labelOf(key)}</text>{/if}
    </g>
  {/each}
  {#if view.at < view.row.length && view.reason !== "won"}
    <rect class="cursor" x="-24" y="120" width="48" height="5" rx="2.500" style="transform:translateX({x(view.at)}px)" />
  {/if}
  </g>
</svg>
