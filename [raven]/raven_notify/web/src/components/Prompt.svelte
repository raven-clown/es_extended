<script>
  import Row from "./Row.svelte";
  import Text from "./Text.svelte";
  import Tile from "./Tile.svelte";
  import { colorOf } from "../lib/look.js";

  let { entry, setup } = $props();

  const note = $derived(entry.note);
  const color = $derived(colorOf(setup.kinds?.[note.kind]?.color));
</script>

<Row {entry} {color} kind="prompt">
  {#if note.icon}<Tile icon={note.icon} />{/if}
  {#if note.text}<div class="text"><Text text={note.text} keys /></div>{/if}
  {#each note.keys || [] as { key, text }, i (i)}
    <div class="pair">
      <span class="cap">{key}</span>
      {#if text}<span class="text"><Text {text} /></span>{/if}
    </div>
  {/each}
</Row>
