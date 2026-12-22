<script>
  let { view, click } = $props();

  function shoot(event) {
    click(event.target.closest(".mark") ? view.target.id : null);
  }
</script>

<!-- svelte-ignore a11y_no_static_element_interactions -->
<div class="field range" onpointerdown={shoot}>
  {#if view.phase !== "over"}
    {#key view.target.id}
      <div class="spot" style="left:{view.target.x * 100}%;top:{view.target.y * 100}%;height:{view.size * 100}%">
        <svg class="mark" viewBox="0 0 60 60" aria-hidden="true">
          <circle class="disc" cx="30" cy="30" r="28" />
          <circle class="arc" cx="30" cy="30" r="26" pathLength="1" stroke-dasharray="{Math.max(0, view.target.left)} 2" transform="rotate(-90 30 30)" />
          <circle class="dot" cx="30" cy="30" r="8" />
        </svg>
      </div>
    {/key}
  {/if}
  <div class="count">{view.done}<small>/{view.length}</small></div>
</div>
