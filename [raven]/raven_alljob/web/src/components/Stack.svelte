<script>
  import { tick, untrack, flushSync } from "svelte";
  import { cssMs } from "../lib/motion.js";

  let { items = [], max = 3, banner } = $props();

  let stack = $state(null);
  let notes = $state([]);
  let height = $state(0);

  $effect(() => {
    const ids = items.map((x) => x.id);
    untrack(() => sync(ids));
  });

  function depthOf(note) {
    return notes.filter((x) => x.state !== "is-leaving").findIndex((x) => x.id === note.id);
  }

  function measure() {
    const front = stack?.querySelector('.t-stack-banner[data-depth="0"]');
    height = front ? front.offsetHeight : 0;
  }

  async function sync(ids) {
    for (const n of notes) if (!ids.includes(n.id)) leave(n.id);
    const fresh = items.filter((x) => !notes.some((n) => n.id === x.id));
    if (!fresh.length) return;
    for (const x of fresh) notes = [{ id: x.id, data: x, state: "is-enter" }, ...notes];
    await tick();
    measure();
    void stack?.offsetHeight;
    flushSync(() => {
      for (const n of notes) if (n.state === "is-enter") n.state = "";
    });
    notes.filter((x) => x.state !== "is-leaving").slice(max).forEach((x) => leave(x.id));
  }

  function leave(id) {
    const note = notes.find((x) => x.id === id);
    if (!note || note.state === "is-leaving") return;
    note.state = "is-leaving";
    tick().then(measure);
    setTimeout(() => {
      notes = notes.filter((x) => x.id !== id);
      tick().then(measure);
    }, cssMs("--stack-close", 150) + 60);
  }
</script>

<div class="t-stack" bind:this={stack} style:height="{height}px">
  {#each notes as n (n.id)}
    <div class="t-stack-banner {n.state}" data-depth={n.state === "is-leaving" ? null : depthOf(n)}>
      {@render banner(n.data)}
    </div>
  {/each}
</div>

<style>
  .t-stack {
    width: 100%;
    transition: height var(--stack-open) var(--stack-ease);
  }
  .t-stack-banner {
    left: auto;
    right: 0;
    max-width: 100%;
  }
  @media (prefers-reduced-motion: reduce) {
    .t-stack {
      transition: none;
    }
  }
</style>
