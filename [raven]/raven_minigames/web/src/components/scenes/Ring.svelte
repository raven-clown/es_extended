<script>
  import { arc, ray } from "../../lib/draw.js";
  import Key from "../Key.svelte";

  let { view, note } = $props();

  // Three discs inside a padlock. The one that is open turns its gap to the top
  const [X, Y] = [190, 246];
  const DISCS = [[83, 200], [63, 70], [43, 290]];
  const SHACKLE = "M120 176V112a70 70 0 0 1 140 0V176";
  const won = $derived(view.reason === "won");
  const now = $derived(won ? DISCS.length : Math.min(2, Math.floor((view.round * 3) / note.rounds)));
  const from = $derived(view.from * 360);
  const size = $derived(view.size * 360);
  const best = $derived(view.best * 360);
</script>

<svg class="art" viewBox="0 0 600 400" aria-hidden="true">
  <ellipse class="floor" cx={X} cy="376" rx="170" ry="22" />
  <g class="shackle" class:open={won}>
    <path class="flat" d={SHACKLE} stroke="#8f95a3" style:stroke-width="34" />
    <path class="flat" d={SHACKLE} stroke="#323743" style:stroke-width="28.800" />
  </g>
  <path class="b" d="M92 154H288Q306 154 306 172V292Q306 366 190 370Q74 366 74 292V172Q74 154 92 154Z" />
  <circle class="d" cx={X} cy={Y} r="96" />
  {#each DISCS as [r, rest], i (r)}
    {#if i === now}
      <g transform={view.back ? `translate(${2 * X} 0) scale(-1 1)` : null}>
        <path class="flat" d={arc(X, Y, r, from + size, from + 360)} stroke="#4b5263" style:stroke-width="15" />
        <path class="flat kind half" d={arc(X, Y, r, from, from + size)} style:stroke-width="15" />
        {#if view.best}<path class="flat kind" d={arc(X, Y, r, from + (size - best) / 2, from + (size + best) / 2)} style:stroke-width="15" />{/if}
      </g>
    {:else}
      <g class="disc" style="transform-origin:{X}px {Y}px;transform:rotate({i < now ? 0 : rest}deg)">
        <path class="flat" d={arc(X, Y, r, 15, 345)} stroke={i < now ? "#4b5263" : "#303543"} style:stroke-width="15" />
      </g>
    {/if}
  {/each}
  <path class="hand" d={ray(X, Y, 27, 102, (view.back ? -1 : 1) * view.at * 360)} />
</svg>
<Key x={X} y={Y} key={view.key} down={view.held.length > 0} now />
