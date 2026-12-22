<script>
  import Cap from "../Cap.svelte";

  let { view, note } = $props();

  const size = $derived((view.half * 2) / 360);
</script>

<div class="dial">
  <svg viewBox="0 0 120 120" aria-hidden="true">
    <circle class="rail" cx="60" cy="60" r="50" />
    <circle class="ticks" cx="60" cy="60" r="39" pathLength="72" />
    <circle class="arc" class:hot={view.inside} cx="60" cy="60" r="50" pathLength="1" stroke-dasharray="{size} 2" transform="rotate({view.goal - view.half - 90} 60 60)" />
    <circle class="lock" cx="60" cy="60" r="27" pathLength="1" stroke-dasharray="{view.done} 2" transform="rotate(-90 60 60)" />
    <path class="hand" d="M60 26V5" style="transform:rotate({view.at}deg)" />
  </svg>
  <div class="core two">
    <Cap key={note.keys[0]} small down={view.held.includes(note.keys[0])} />
    <Cap key={note.keys[1]} small down={view.held.includes(note.keys[1])} />
  </div>
</div>
