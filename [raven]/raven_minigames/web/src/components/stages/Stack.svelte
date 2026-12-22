<script>
  import Cap from "../Cap.svelte";

  let { view, note } = $props();

  // Rows that fit under the block that moves
  const FIT = 6;
  const down = $derived(Math.max(0, view.tower.length - FIT));
</script>

<div class="column">
  <div class="field tower">
    <div class="blocks" style="transform:translateY(calc({down} * var(--block)))">
      {#each view.tower as block, i (i)}
        <div class="block" class:base={i === 0} class:exact={block.exact} style="left:{block.from * 100}%;width:{block.size * 100}%;bottom:calc({i} * var(--block))"></div>
      {/each}
      {#if view.phase !== "over"}
        <div class="slide" style="transform:translateX({view.at * 100}%)">
          <div class="block moving" style="width:{view.wide * 100}%;bottom:calc({view.tower.length} * var(--block))"></div>
        </div>
      {/if}
    </div>
  </div>
</div>
<div class="count">
  <Cap key={note.keys[0]} down={view.held.length > 0} />
  <span>{view.tower.length - 1}<small>/{view.length}</small></span>
</div>
