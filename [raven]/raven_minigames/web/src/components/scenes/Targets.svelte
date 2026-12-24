<script>
  import { polar, times } from "../../lib/draw.js";
  import Count from "../Count.svelte";

  let { view, click } = $props();
  const uid = $props.id();

  // Lenses open somewhere and close again. Seven blades like in a camera
  const at = $derived({ x: view.target.x * 600, y: view.target.y * 380, r: view.size * 170 });
  const blade = (i, open) => {
    const a = i * 51.43;
    return `M${polar(0, 0, open, a).join(" ")}L${polar(0, 0, open, a + 51.43).join(" ")}L${polar(0, 0, 220, a + 95).join(" ")}L${polar(0, 0, 220, a + 20).join(" ")}Z`;
  };
  // Where the last one was, with its answer
  const past = $derived(view.last && { ...view.last, x: view.last.x * 600, y: view.last.y * 380 });
</script>

{#snippet lens(r, open)}
  <g transform="scale({r / 100})">
    <circle class="b thinner" r="116" /><circle class="d thinner" r="101" />
    <circle class="glassy" r="100" /><circle cx="-24" cy="-26" r="13" fill="rgba(255,255,255,.75)" />
    <g clip-path="url(#{uid}-lens)">{#each times(7) as i (i)}<path class="blade" class:odd={i % 2} d={blade(i, open)} />{/each}</g>
  </g>
{/snippet}

<svg class="art" viewBox="0 0 600 400" aria-hidden="true">
  <clipPath id="{uid}-lens"><circle r="100" /></clipPath>
  <!-- svelte-ignore a11y_no_static_element_interactions -->
  <g class="aim" onpointerdown={(event) => click(event.target.closest(".lens") ? view.target.id : null)}>
    <rect class="hit" width="600" height="372" />
    <path class="edge" style:stroke-width="6" d="M10 36V10H36M564 10H590V36M590 344V370H564M36 370H10V344" /><path class="l" d="M10 36V10H36M564 10H590V36M590 344V370H564M36 370H10V344" />
    {#if past}
      {#key past.id}
        <g transform="translate({past.x} {past.y})"><g class="shut">{@render lens(at.r, 4)}<path class="answer" class:bad={!past.good} d={past.good ? "M-11 1L-3 9L12 -9" : "M-9 -9L9 9M9 -9L-9 9"} /></g></g>
      {/key}
    {/if}
    {#if view.phase !== "over" && past?.id !== view.target.id}
      {#key view.target.id}
        <g transform="translate({at.x} {at.y})"><g class="lens come"><circle class="lamp" r={at.r * 1.9} />{@render lens(at.r, 6 + 88 * Math.max(0, view.target.left))}</g></g>
      {/key}
    {/if}
  </g>
</svg>
<Count x={440} y={386} now={view.done} all={view.length} />
