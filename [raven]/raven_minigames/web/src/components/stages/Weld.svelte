<script>
  import Cap from "../Cap.svelte";

  let { view, note } = $props();

  // The torch stands at a fifth of the way, like the points of the seam say
  const points = $derived(view.line.map((y, i) => `${((i / 32) * 100).toFixed(2)},${(y * 100).toFixed(2)}`));
</script>

<div class="line">
  <div class="pair">
    <Cap key={note.keys[0]} down={view.held.includes(note.keys[0])} />
    <Cap key={note.keys[1]} down={view.held.includes(note.keys[1])} />
  </div>
  <div class="field seam">
    <svg viewBox="0 0 100 100" preserveAspectRatio="none" aria-hidden="true">
      <polyline class="wide" style="stroke-width:{view.half * 200}px" points={points.join(" ")} />
      <polyline points={points.join(" ")} />
      <polyline class="joined" points={points.slice(0, 7).join(" ")} />
    </svg>
    <div class="slide y" style="transform:translateY({view.at * 100}%)"><i class="torch" class:hot={view.inside && view.phase === "play"}></i></div>
  </div>
</div>
<div class="field thin"><div class="fill" style="transform:translateX({(view.done - 1) * 100}%)"></div></div>
