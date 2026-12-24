<script>
  import { box, times } from "../../lib/draw.js";
  import Key from "../Key.svelte";

  let { view, note, click } = $props();

  // A circuit board. The signal goes from the lit chip to the other one
  const [LEFT, TOP, FIELD] = [184, 70, 236];
  const cell = $derived(FIELD / view.size);
  const mid = (i) => cell * (i + 0.5);
  // Drawn on 40 by 40 around the middle: straight, or from one open side to the next
  const shape = (tile) => (tile === 5 || tile === 10 ? ["M0 -20V20", tile === 5 ? 0 : 90] : ["M0 -20V0H20", { 3: 0, 6: 90, 12: 180, 9: 270 }[tile]]);
</script>

{#snippet chip(x, y, lit)}
  <!-- The chip stays on the board, its line can leave above or below the middle -->
  {@const c = Math.min(FIELD - 42, Math.max(34, y))}
  {#each times(5) as i (i)}<path class="l" style:stroke-width="3.400" d="M{x - 38} {c - 26 + i * 13}h76" />{/each}
  <path class="d" d={box(x - 30, c - 38, 60, 76, 5)} />
  {#if lit}<path class="z" d={box(x - 18, c - 24, 36, 48, 4)} />{:else}<circle class="fill-l dim" cx={x - 20} cy={c - 26} r="3" />{/if}
{/snippet}

<svg class="art" class:touch={note.mouse} viewBox="0 0 600 400" aria-hidden="true">
  <ellipse class="floor" cx="300" cy="346" rx="270" ry="34" />
  <path class="b" d="M62 34H484Q492 34 498 39L546 76Q552 81 552 89V314Q552 324 542 324H438V342H198V324H62Q52 324 52 314V44Q52 34 62 34Z" />
  {#each times(17) as i (i)}<path class="pin" d="M{209 + i * 13.6} 330v8" />{/each}
  <path class="l dim" style:stroke-width="2" d="M72 48v10M83 48v14M94 48v18" />
  <circle class="d" cx="66" cy="310" r="5" /><circle class="d" cx="538" cy="310" r="5" />
  <g transform="translate({LEFT} {TOP})">
    <path class="k" style:stroke-width="6" d="M-46 {mid(view.entry)}H0" />
    <path class="l" class:k={view.out} class:dim={!view.out} style:stroke-width="6" d="M{FIELD} {mid(view.exit)}h46" />
    {@render chip(-76, mid(view.entry), true)}
    {@render chip(FIELD + 76, mid(view.exit), view.out)}
    {#each view.drawn as tile, i (i)}
      {@const [path, degrees] = shape(tile)}
      <!-- svelte-ignore a11y_no_static_element_interactions -->
      <g class="tile" class:lit={view.lit.has(i)} class:at={view.at === i} transform="translate({mid(i % view.size)} {mid(Math.floor(i / view.size))}) scale({cell / 40})" onpointerdown={() => click(i)}>
        <rect class="hit" x="-20" y="-20" width="40" height="40" /><rect class="frame" x="-18.500" y="-18.500" width="37" height="37" rx="4" />
        <g class="turn" style="transform:rotate({degrees + view.turns[i] * 90}deg)"><path d={path} /></g>
        <circle r="3.400" />
      </g>
    {/each}
  </g>
</svg>
{#if !note.mouse}<Key x={300} y={366} key={note.keys[4]} down={view.held.includes(note.keys[4])} now />{/if}
