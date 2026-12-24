<script>
  import { tick, untrack } from "svelte";

  // Pages in one place. One that was opened stays, with its scroll position and what was typed, and the next one comes in over it
  let { ids, at, page } = $props();

  let host = $state(null);
  let opened = $state.raw(untrack(() => [at]));
  let shown = $state(untrack(() => at));

  const kept = $derived(opened.filter((id) => ids.includes(id)));
  const place = (id) => Math.sign(ids.indexOf(id) - ids.indexOf(shown));

  $effect(() => {
    const next = at;
    let current = true;
    untrack(() => {
      if (!opened.includes(next)) opened = [...opened, next];
    });
    // It has to be there hidden for a moment, or it would not move in
    tick().then(() => {
      if (!current) return;
      void host?.offsetWidth;
      shown = next;
    });
    return () => (current = false);
  });
</script>

<div class="main stay" bind:this={host}>
  {#each kept as id (id)}
    <div class="sheet" class:open={id === shown} class:before={place(id) < 0}>{@render page(id, id === shown)}</div>
  {/each}
</div>

<style>
  .stay {
    position: relative;
    min-height: 0;
    overflow: hidden;
  }

  .sheet {
    position: absolute;
    inset: 0;
    display: flex;
    flex-direction: column;
    opacity: 0;
    visibility: hidden;
    transform: translateX(1.2rem);
    transition: opacity var(--fast) var(--ease), transform var(--slow) var(--ease), visibility 0s var(--fast);
  }

  .before {
    transform: translateX(-1.2rem);
  }

  .open {
    opacity: 1;
    visibility: visible;
    transform: none;
    transition: opacity var(--slow) var(--ease), transform var(--slow) var(--ease), visibility 0s;
  }
</style>
