<script>
  import ItemPic from "./ItemPic.svelte";
  import Row from "./Row.svelte";
  import SubtleNumber from "./SubtleNumber.svelte";
  import Text from "./Text.svelte";
  import Tile from "./Tile.svelte";
  import { colorOf } from "../lib/look.js";

  let { entry, setup } = $props();
  let bad = $state(null);

  const note = $derived(entry.note);
  const color = $derived(colorOf(setup.kinds?.[note.kind]?.color));
  const signed = (n) => `${n > 0 ? "+" : "-"}${Math.abs(n).toLocaleString("en-US")}`;
</script>

<Row {entry} {color} kind={note.item ? "item" : ""}>
  {#if note.item}
    <ItemPic item={note.item} images={setup.items} />
    <div class="name">{note.item.label}</div>
    <div class="chip"><SubtleNumber value={note.item.count} format={signed} /></div>
  {:else}
    <Tile icon={note.icon} />
    <div class="body">
      {#if note.title}<div class="title"><Text text={note.title} /></div>{/if}
      {#if note.text}<div class="text"><Text text={note.text} /></div>{/if}
      {#if note.items}
        <div class="list">
          {#each note.items as item}
            <div class="entry" style="--kind:var({item.count > 0 ? '--ok' : '--red'})">
              <ItemPic {item} images={setup.items} />
              <span class="name">{item.label}</span>
              <span class="chip">{signed(item.count)}</span>
            </div>
          {/each}
        </div>
      {/if}
    </div>
    {#if note.image && bad !== note.image}
      <img class="photo" src={note.image} alt="" onerror={() => (bad = note.image)} />
    {/if}
    {#if entry.count > 1}<div class="chip"><SubtleNumber value={entry.count} format={(n) => `x${n}`} /></div>{/if}
    {#if note.duration && setup.timeLine !== false}
      {#key entry.run}<div class="time"><div class="line" style="animation-duration:{note.duration}ms"></div></div>{/key}
    {/if}
  {/if}
</Row>
