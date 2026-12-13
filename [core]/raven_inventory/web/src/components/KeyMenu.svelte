<script>
  import { ui } from "../lib/state.svelte.js";

  let { onaction } = $props();

  const k = $derived(ui.keyMenu?.k);
  const buttons = $derived.by(() => {
    if (!k) return [];
    const t = ui.config.locale;
    const out = [{ id: "give", label: t.key_give, ok: k.give, why: k.giveWhy }];
    if (k.role === "owner" && ui.keys?.rent?.enabled) out.push({ id: "rent", label: t.key_rent, ok: k.rent, why: k.rentWhy });
    out.push({ id: "info", label: t.key_info, ok: true });
    return out;
  });
</script>

{#if k}
  <div class="context-menu key-menu" style="display:flex;position:fixed;left:{ui.keyMenu.x}px;top:{ui.keyMenu.y}px">
    {#each buttons as b (b.id)}
      <div
        class="input-items"
        class:off={!b.ok}
        role="button"
        tabindex="-1"
        title={b.ok ? "" : b.why || ""}
        onclick={() => b.ok && onaction(b.id, k)}
      >
        {b.label}
        {#if !b.ok && b.why}<span class="why">{b.why}</span>{/if}
      </div>
    {/each}
  </div>
{/if}

<style>
  .key-menu {
    z-index: 9000;
    flex-direction: column;
    align-items: stretch;
    max-width: calc(200 * var(--px-to-vh));
    background: rgba(11, 12, 26, 0.92);
  }
  .key-menu .input-items {
    width: auto;
    min-width: calc(96 * var(--px-to-vh));
    height: auto;
    min-height: calc(14 * var(--px-to-vh));
    justify-content: flex-start;
    font-family: Bai Jamjuree;
    font-weight: 700;
    cursor: pointer;
  }
  .key-menu .input-items.off {
    opacity: 0.5;
    cursor: not-allowed;
    flex-direction: column;
    align-items: flex-start;
    gap: 0;
  }
  .key-menu .input-items.off:hover {
    color: inherit;
    background: linear-gradient(0deg, rgba(255, 255, 255, 0.08), rgba(255, 255, 255, 0.08)), #12142b;
  }
  .why {
    display: block;
    margin-top: calc(2 * var(--px-to-vh));
    font-family: "Noto Sans Thai";
    font-size: calc(8 * var(--px-to-vh));
    font-weight: 400;
    white-space: normal;
    color: rgba(255, 255, 255, 0.75);
  }
</style>
