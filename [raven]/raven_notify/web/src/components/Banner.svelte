<script>
  import Text from "./Text.svelte";
  import Tile from "./Tile.svelte";

  let { note, run = 0, timeLine = true } = $props();
</script>

{#snippet content()}
  <div class="from">{note.title}{#if note.by}<span class="by">{note.by}</span>{/if}</div>
  <div class="text"><Text text={note.text} /></div>
{/snippet}

<Tile icon={note.icon} />
{#if note.style === "line"}
  {@render content()}
{:else}
  <div class="body">{@render content()}</div>
{/if}
{#if timeLine && note.duration}
  {#key run}<div class="time"><div class="line" style="animation-duration:{note.duration}ms"></div></div>{/key}
{/if}
