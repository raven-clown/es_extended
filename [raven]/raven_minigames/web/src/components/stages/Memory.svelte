<script>
  import { ARROWS } from "../../lib/keys.js";
  import Cap from "../Cap.svelte";

  let { view, note, texts } = $props();

  // Placed like on a keyboard when they are
  const PLACES = { UP: "1/2", W: "1/2", LEFT: "2/1", A: "2/1", DOWN: "2/2", S: "2/2", RIGHT: "2/3", D: "2/3" };
  const cross = $derived(note.keys.length <= 4 && (note.keys.every((key) => key in ARROWS) || note.keys.every((key) => "WASD".includes(key))));
</script>

<div class="pads" class:cross style="--n:{Math.min(4, note.keys.length)}">
  {#each note.keys as key (key)}
    <div class="pad" class:lit={view.lit === key} class:bad={view.lit === key && view.mark === "miss"} style={cross ? `grid-area:${PLACES[key]}` : ""}>
      <Cap {key} />
    </div>
  {/each}
</div>
<div class="under">
  <span>{view.watching ? texts.watch : texts.repeatIt}</span>
  <div class="dots">
    {#each { length: view.length } as _, i (i)}<i class:on={i < view.at}></i>{/each}
  </div>
</div>
