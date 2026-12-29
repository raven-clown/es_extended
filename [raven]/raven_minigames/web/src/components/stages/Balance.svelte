<script>
  import Cap from "../Cap.svelte";

  let { view, note } = $props();

  // The scale goes 56 degrees to both sides
  const WIDE = 56;
  const point = (degrees, r) => {
    const a = ((degrees - 90) * Math.PI) / 180;
    return `${(100 + r * Math.cos(a)).toFixed(2)} ${(104 + r * Math.sin(a)).toFixed(2)}`;
  };
  const arc = (half) => `M${point(-half, 88)}A88 88 0 0 1 ${point(half, 88)}`;
</script>

<div class="line center">
  <Cap key={note.keys[0]} down={view.held.includes(note.keys[0])} />
  <svg class="scale" viewBox="20 8 160 104" aria-hidden="true">
    <path class="rail" d={arc(WIDE)} />
    <path class="arc" class:hot={view.inside} d={arc(WIDE * view.zone)} />
    <path class="hand" d="M100 98V26" style="transform:rotate({view.at * WIDE}deg)" />
    <circle class="hub" cx="100" cy="104" r="6" />
  </svg>
  <Cap key={note.keys[1]} down={view.held.includes(note.keys[1])} />
</div>
<div class="field thin"><div class="fill" style="transform:translateX({(view.done - 1) * 100}%)"></div></div>
