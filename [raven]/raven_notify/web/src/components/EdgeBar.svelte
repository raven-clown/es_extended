<script>
  import { onMount } from "svelte";
  import { colorOf } from "../lib/look.js";

  // Progress along the whole edge of the screen
  let { entry, setup, at } = $props();

  const note = $derived(entry.note);
  const over = $derived(note.done !== undefined);
  const color = $derived(over ? `var(${note.done ? "--ok" : "--red"})` : colorOf(setup.kinds?.[note.kind]?.color));
  let entered = $state(false);

  onMount(() => {
    const frame = requestAnimationFrame(() => (entered = true));
    return () => cancelAnimationFrame(frame);
  });
</script>

<div class="edge-bar {at} {over ? (note.done ? 'done' : 'stopped') : ''}" class:on={entered && entry.open} style="--kind:{color}">
  <div class="fill" style="animation-duration:{note.length}ms"></div>
</div>
