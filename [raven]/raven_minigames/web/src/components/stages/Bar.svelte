<script>
  import Cap from "../Cap.svelte";

  let { view, note } = $props();
</script>

<div class="line">
  <Cap key={note.keys[0]} down={view.held.length > 0} />
  <div class="field track">
    <div class="target" style="left:{view.from * 100}%;width:{view.size * 100}%">
      {#if view.best}<i style="width:{(view.best / view.size) * 100}%"></i>{/if}
    </div>
    <div class="slide" style="transform:translateX({view.at * 100}%)"><i class="marker"></i></div>
  </div>
</div>
