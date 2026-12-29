<script>
  import Cap from "../Cap.svelte";

  let { view, note } = $props();

  const last = $derived(note.keys.length === 2 ? note.keys[1] : null);
  const first = $derived(last ? [note.keys[0]] : note.keys);
  const cap = (key) => ({ key, now: view.key === key && view.phase === "play", down: view.held.includes(key) });
</script>

<div class="line">
  {#each first as key (key)}<Cap {...cap(key)} />{/each}
  <div class="field track">
    <div class="fill" style="transform:translateX({(view.fill - 1) * 100}%)"></div>
    <b>{Math.round(view.fill * 100)}%</b>
  </div>
  {#if last}<Cap {...cap(last)} />{/if}
</div>
