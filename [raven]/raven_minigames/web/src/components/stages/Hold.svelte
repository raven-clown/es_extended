<script>
  import Cap from "../Cap.svelte";

  let { view, note } = $props();
</script>

<div class="column">
  <div class="field tube">
    <div class="fill" style="transform:translateY({(1 - view.at) * 100}%)"></div>
    <div class="target" style="bottom:{view.from * 100}%;height:{view.size * 100}%">
      {#if view.best}<i style="height:{(view.best / view.size) * 100}%"></i>{/if}
    </div>
    <div class="slide" style="transform:translateY({-view.at * 100}%)"><i class="marker"></i></div>
  </div>
  <Cap key={note.keys[0]} down={view.holding} now={!view.holding && view.phase === "play"} />
</div>
