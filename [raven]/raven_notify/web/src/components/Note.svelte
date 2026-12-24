<script>
  import ItemPic from "./ItemPic.svelte";
  import Letters from "./Letters.svelte";
  import Mark from "./Mark.svelte";
  import Row from "./Row.svelte";
  import SubtleNumber from "./SubtleNumber.svelte";
  import Text from "./Text.svelte";
  import { sizeOf } from "../lib/letters.js";
  import { colorOf } from "../lib/look.js";

  let { entry, setup, design } = $props();
  let bad = $state(null);

  const note = $derived(entry.note);
  const color = $derived(colorOf(setup.kinds?.[note.kind]?.color));
  const signed = (n) => `${n > 0 ? "+" : "-"}${Math.abs(n).toLocaleString("en-US")}`;
  const time = $derived(setup.timeLine !== false && note.duration ? note.duration : 0);
  const beside = $derived(note.item && (design.name === "medal" || design.name === "float"));
</script>

<Row {entry} {color} {design} kind={note.item ? "item" : "note"} side={beside ? "width" : "height"}>
  {#if note.item}
    {#if !design.letters}<ItemPic item={note.item} images={setup.items} />{/if}
    <div class="name">{note.item.label}</div>
    <div class="chip"><SubtleNumber value={note.item.count} format={signed} /></div>
  {:else}
    <Mark icon={note.icon} how={design.mark} length={time} run={entry.run} />
    <div class="body">
      {#if design.letters}
        <div class="letters-{sizeOf(note.title || note.text)}"><Letters text={note.title || note.text} length={time} run={entry.run} /></div>
      {:else if note.title}
        <div class="title"><Text text={note.title} /></div>
      {/if}
      {#if note.text && (note.title || !design.letters)}<div class="text"><Text text={note.text} /></div>{/if}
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
    {#if time && design.line}
      {#key entry.run}<div class="time"><div class="line" style="animation-duration:{time}ms"></div></div>{/key}
    {/if}
  {/if}
</Row>
