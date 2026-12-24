<script>
  import Ring from "./Ring.svelte";
  import Row from "./Row.svelte";
  import Text from "./Text.svelte";
  import Tile from "./Tile.svelte";
  import Track from "./Track.svelte";
  import { clock } from "../lib/clock.js";
  import { colorOf } from "../lib/look.js";

  let { entry, setup, design } = $props();

  const note = $derived(entry.note);
  const rules = $derived(setup.panels?.countdown || {});
  const length = $derived(note.of * 1000);
  const delay = $derived((note.seconds - note.of) * 1000);
  // Only the panel has a bar and a ring to choose from
  const round = $derived(design.panel && note.style === "ring");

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

{#snippet time()}<div class="clock" class:hours={(left ?? note.seconds) >= 3600}>{clock(left ?? note.seconds)}</div>{/snippet}

<Row {entry} {color} {design} kind="timer {round ? 'round' : ''}">
  {#if design.mark === "ring"}
    {#key note.serial}<Ring {length} {delay} drain>{@render time()}</Ring>{/key}
  {:else if round}
    {#key note.serial}<Ring {length} {delay} drain><Tile icon={note.icon} bare /></Ring>{/key}
  {:else if design.panel || design.shade}
    <Tile icon={note.icon} bare={!design.panel} />
  {/if}
  <div class="body">
    {#if note.title}<div class="title"><Text text={note.title} /></div>{/if}
    {#if note.text}<div class="text"><Text text={note.text} /></div>{/if}
  </div>
  {#if design.mark !== "ring"}{@render time()}{/if}
  {#if design.track}
    {#key note.serial}<Track {length} {delay} drain />{/key}
  {:else if design.line && !round}
    {#key note.serial}
      <div class="time wide"><div class="drain" style="animation-duration:{length}ms;animation-delay:{delay}ms"></div></div>
    {/key}
  {/if}
</Row>
