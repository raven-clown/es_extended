<script>
  import Tile from "./Tile.svelte";
  import { got } from "../lib/game.svelte.js";

  let { row, size = 150, tall = 1.12 } = $props();

  const g = $derived(got(row));
</script>

<Tile prize={row.prize} label={g.title} amount={g.blank ? "" : g.amount} note={g.blank ? g.amount : g.rank} {size} {tall} />
