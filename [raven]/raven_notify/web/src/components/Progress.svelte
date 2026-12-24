<script>
  import Icon from "./Icon.svelte";
  import Letters from "./Letters.svelte";
  import Ring from "./Ring.svelte";
  import Row from "./Row.svelte";
  import Text from "./Text.svelte";
  import Tile from "./Tile.svelte";
  import Track from "./Track.svelte";
  import { sizeOf } from "../lib/letters.js";
  import { atEdge, colorOf } from "../lib/look.js";

  let { entry, setup, design } = $props();

  const note = $derived(entry.note);
  const texts = $derived(setup.panels?.texts || {});
  const edge = $derived(atEdge(design, note.position));
  const over = $derived(note.done !== undefined);
  const state = $derived(over ? (note.done ? "done" : "stopped") : "");
  const color = $derived(over ? `var(${note.done ? "--ok" : "--red"})` : colorOf(setup.kinds?.[note.kind]?.color));
  const icon = $derived(over ? (note.done ? "check" : "close") : note.icon);
  const label = $derived(over ? (note.done ? texts.done : texts.stopped) : note.label);

  // Only the panel has a bar and a ring to choose from
  const ring = $derived(design.mark === "ring" || (design.panel && note.style === "ring"));

  let percent = $state(0);

  $effect(() => {
    if (note.done) percent = 100;
    if (over) return;
    const { began, length } = note;
    const tick = () => (percent = Math.min(100, Math.floor(((performance.now() - began) / length) * 100)));
    tick();
    const timer = setInterval(tick, Math.min(100, Math.max(30, length / 100)));
    return () => clearInterval(timer);
  });
</script>

<Row {entry} {color} {design} kind="work {ring && design.panel ? 'round' : ''}">
  {#if ring}
    <Ring length={note.length} {state}>
      {#if over}<Icon name={icon} />{:else}<span class="percent">{percent}</span>{/if}
    </Ring>
  {:else if design.panel || design.shade}
    <Tile {icon} bare={!design.panel} />
  {/if}
  <div class="body">
    {#if design.letters}
      <div class="letters-{sizeOf(label || '100%')}"><Letters text={label || `${percent}%`} length={note.length} fill {state} /></div>
    {:else if label}
      <div class="title"><Text text={label} /></div>
    {/if}
    {#if note.cancel && setup.panels?.cancelKey}
      <div class="hint" class:off={over}><span class="cap small">{setup.panels.cancelKey}</span>{texts.cancel}</div>
    {/if}
  </div>
  {#if !ring && (label || !design.letters)}<div class="percent">{percent}%</div>{/if}
  {#if design.track}
    <Track length={note.length} {state}><Tile {icon} bare /></Track>
  {:else if design.line && !ring && !edge}
    <div class="time wide {state}"><div class="fill" style="animation-duration:{note.length}ms"></div></div>
  {/if}
</Row>
