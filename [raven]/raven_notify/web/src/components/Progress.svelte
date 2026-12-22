<script>
  import Icon from "./Icon.svelte";
  import Ring from "./Ring.svelte";
  import Row from "./Row.svelte";
  import Text from "./Text.svelte";
  import Tile from "./Tile.svelte";
  import { colorOf } from "../lib/look.js";

  let { entry, setup } = $props();

  const note = $derived(entry.note);
  const texts = $derived(setup.panels?.texts || {});
  const over = $derived(note.done !== undefined);
  const state = $derived(over ? (note.done ? "done" : "stopped") : "");
  const color = $derived(over ? `var(${note.done ? "--ok" : "--red"})` : colorOf(setup.kinds?.[note.kind]?.color));
  const icon = $derived(over ? (note.done ? "check" : "close") : note.icon);
  const label = $derived(over ? (note.done ? texts.done : texts.stopped) : note.label);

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

<Row {entry} {color} kind="work {note.style === 'ring' ? 'round' : ''}">
  {#if note.style === "ring"}
    <Ring length={note.length} {state}>
      {#if over}<Icon name={icon} />{:else}<span class="percent">{percent}</span>{/if}
    </Ring>
  {:else}
    <Tile {icon} />
  {/if}
  <div class="body">
    {#if label}<div class="title"><Text text={label} /></div>{/if}
    {#if note.cancel && setup.panels?.cancelKey}
      <div class="hint" class:off={over}><span class="cap small">{setup.panels.cancelKey}</span>{texts.cancel}</div>
    {/if}
  </div>
  {#if note.style !== "ring"}
    <div class="percent">{percent}%</div>
    <div class="time wide {state}"><div class="fill" style="animation-duration:{note.length}ms"></div></div>
  {/if}
</Row>
