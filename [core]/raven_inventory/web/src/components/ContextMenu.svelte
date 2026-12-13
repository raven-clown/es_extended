<script>
  import { ui } from "../lib/state.svelte.js";
  import { actionAllowed, keyOf, boundOf } from "../lib/items.js";

  let { onaction } = $props();

  const item = $derived(ui.menu?.item);
  const buttons = $derived.by(() => {
    if (!item) return [];
    const t = ui.config.locale;
    const fav = ui.favorites.includes(keyOf(item));
    const bound = boundOf(ui.bound, item);
    return [
      { id: "use", label: t.use, ok: actionAllowed(ui.config, "use", item) },
      { id: "give", label: t.give, ok: actionAllowed(ui.config, "give", item) && (!bound || bound.give) },
      { id: "drop", label: t.drop, ok: actionAllowed(ui.config, "drop", item) && (!bound || bound.drop) },
      { id: "favorite", label: fav ? t.unfavorite : t.favorite, ok: true },
    ].filter((b) => b.ok);
  });
</script>

{#if ui.menu}
  <div class="context-menu" style="display:flex;position:fixed;left:{ui.menu.x}px;top:{ui.menu.y}px">
    {#each buttons as b (b.id)}
      <div class="input-items" id={b.id} role="button" tabindex="-1" onclick={() => onaction(b.id, item)}>{b.label}</div>
    {/each}
  </div>
{/if}
