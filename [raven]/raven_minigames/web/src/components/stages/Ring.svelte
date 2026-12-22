<script>
  import Cap from "../Cap.svelte";

  let { view } = $props();

  const middle = $derived(view.from + (view.size - view.best) / 2);
</script>

<div class="dial">
  <svg viewBox="0 0 120 120" class:back={view.back} aria-hidden="true">
    <circle class="rail" cx="60" cy="60" r="50" />
    <circle class="arc" cx="60" cy="60" r="50" pathLength="1" stroke-dasharray="{view.size} 2" transform="rotate({view.from * 360 - 90} 60 60)" />
    {#if view.best}
      <circle class="arc best" cx="60" cy="60" r="50" pathLength="1" stroke-dasharray="{view.best} 2" transform="rotate({middle * 360 - 90} 60 60)" />
    {/if}
    <path class="hand" d="M60 18V2" style="transform:rotate({view.at * 360}deg)" />
  </svg>
  <div class="core"><Cap key={view.key} down={view.held.length > 0} /></div>
</div>
