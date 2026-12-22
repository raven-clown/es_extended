<script>
  let { view, click } = $props();

  // Drawn on 40 by 40: a tile is straight, or bends from one open side to the next
  const shape = (tile) => (tile === 5 || tile === 10 ? ["M20 0V40", tile === 5 ? 0 : 90] : ["M20 0V12Q20 20 28 20H40", { 3: 0, 6: 90, 12: 180, 9: 270 }[tile]]);
</script>

<div class="board" style="--n:{view.size}">
  <i class="plug in" class:on={view.lit.size > 0} style="grid-row:{view.entry + 1}"></i>
  <div class="tiles">
    {#each view.drawn as tile, i (i)}
      {@const [path, degrees] = shape(tile)}
      <button type="button" tabindex="-1" class="bit" class:lit={view.lit.has(i)} class:at={view.at === i} onpointerdown={() => click(i)} aria-label="tile {i + 1}">
        <svg viewBox="0 0 40 40" style="transform:rotate({degrees + view.turns[i] * 90}deg)" aria-hidden="true"><path d={path} /></svg>
      </button>
    {/each}
  </div>
  <i class="plug out" class:on={view.out} style="grid-row:{view.exit + 1}"></i>
</div>
