<script>
  import Text from "./Text.svelte";
  import Tile from "./Tile.svelte";

  let { note, run = 0, timeLine = true } = $props();
</script>

<Tile icon={note.icon} />
{#if note.style === "line"}
  <div class="from">{note.title}</div>
  <div class="text"><Text text={note.text} /></div>
{:else}
  <div class="body">
    <div class="from">{note.title}{#if note.by}<span class="by">{note.by}</span>{/if}</div>
    <div class="text"><Text text={note.text} /></div>
  </div>
{/if}
{#if timeLine && note.duration}
  {#key run}<div class="time"><div class="line" style="animation-duration:{note.duration}ms"></div></div>{/key}
{/if}
