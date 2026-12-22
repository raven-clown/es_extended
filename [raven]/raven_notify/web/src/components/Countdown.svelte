<script>
  import Ring from "./Ring.svelte";
  import Row from "./Row.svelte";
  import Text from "./Text.svelte";
  import Tile from "./Tile.svelte";
  import { clock } from "../lib/clock.js";
  import { colorOf } from "../lib/look.js";

  let { entry, setup } = $props();

  const note = $derived(entry.note);
  const rules = $derived(setup.panels?.countdown || {});
  const length = $derived(note.of * 1000);
  const delay = $derived((note.seconds - note.of) * 1000);

  let left = $state(null);
  const last = $derived(left !== null && left <= (Number(rules.lastSeconds) || 0));
  const color = $derived(colorOf(setup.kinds?.[last ? rules.lastKind || note.kind : note.kind]?.color));

  $effect(() => {
    const { ends } = note;
    let timer = 0;
    const tick = () => {
      const ms = Math.max(0, ends - performance.now());
      left = Math.ceil(ms / 1000);
      if (ms > 0) timer = setTimeout(tick, ms % 1000 || 1000);
    };
    tick();
    return () => clearTimeout(timer);
  });
</script>

<Row {entry} {color} kind="timer {note.style === 'ring' ? 'round' : ''}">
  {#if note.style === "ring"}
    {#key note.serial}<Ring {length} {delay} drain><Tile icon={note.icon} bare /></Ring>{/key}
  {:else}
    <Tile icon={note.icon} />
  {/if}
  <div class="body">
    {#if note.title}<div class="title"><Text text={note.title} /></div>{/if}
    {#if note.text}<div class="text"><Text text={note.text} /></div>{/if}
  </div>
  <div class="clock">{clock(left ?? note.seconds)}</div>
  {#if note.style !== "ring"}
    {#key note.serial}
      <div class="time wide"><div class="drain" style="animation-duration:{length}ms;animation-delay:{delay}ms"></div></div>
    {/key}
  {/if}
</Row>
