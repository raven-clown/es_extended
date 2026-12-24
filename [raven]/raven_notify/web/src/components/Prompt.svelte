<script>
  import Cap from "./Cap.svelte";
  import Row from "./Row.svelte";
  import Text from "./Text.svelte";
  import Tile from "./Tile.svelte";
  import { colorOf } from "../lib/look.js";
  import { parse } from "../lib/text.js";

  let { entry, setup, design, down = false } = $props();

  const note = $derived(entry.note);
  const color = $derived(colorOf(setup.kinds?.[note.kind]?.color));
  const hint = $derived(note.hold ? setup.panels?.texts?.hold : "");
  const ring = $derived({ hold: note.hold, fill: note.fill, down, turn: note });
  const inText = $derived(!!note.text && parse(note.text, true).some((part) => part.key));
  // A time without a key to run around gets a line of its own
  const line = $derived((note.fill || (note.hold && !note.keys)) && !inText);
</script>

<Row {entry} {color} {design} kind="prompt {note.style || ''} {line ? 'timed' : ''}">
  {#if note.icon}<Tile icon={note.icon} bare={!design.panel} />{/if}
  {#if note.text}<div class="text"><Text text={note.text} keys {ring} /></div>{/if}
  {#each note.keys || [] as { key, text }, i (i)}
    <div class="pair">
      <Cap label={key} {...i === 0 && !inText && note.hold ? ring : {}} />
      {#if text}<span class="text"><Text {text} /></span>{/if}
    </div>
  {/each}
  {#if hint}<span class="hold-hint">{hint}</span>{/if}
  {#if line}
    {#key note}
      <div class="time wide"><div class="bar-run" class:running={note.fill} class:down style="--length:{note.fill || note.hold}ms"></div></div>
    {/key}
  {/if}
</Row>
