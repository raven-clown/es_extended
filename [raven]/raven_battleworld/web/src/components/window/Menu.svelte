<script>
  import Icon from "../Icon.svelte";
  import { more } from "../../lib/scroll.js";

  // groups = [{ title, items: [{ value, label }] }]
  let { groups, value, label, onpick } = $props();

  let open = $state(false);
  let closing = $state(false);
  let box;

  const shown = $derived(label ?? groups.flatMap((group) => group.items).find((item) => item.value === value)?.label ?? "");

  function show(on) {
    if (on === open) return;
    open = on;
    closing = !on;
  }

  function key(e) {
    if (e.key !== "Escape" || !open) return;
    e.stopPropagation();
    show(false);
  }
</script>

<svelte:window onpointerdown={(e) => open && !box.contains(e.target) && show(false)} />

<!-- svelte-ignore a11y_no_static_element_interactions -->
<div class="menu" bind:this={box} onkeydown={key}>
  <button type="button" class="act" aria-expanded={open} onclick={() => show(!open)}>{shown}<span class:turned={open}><Icon name="more" size={14} width={2.2} /></span></button>
  <div class="list t-dropdown" class:is-open={open} class:is-closing={closing && !open} data-origin="top-right" inert={!open}>
    <div class="scroll" use:more>
      {#each groups as group, i (i)}
        {#if group.title}<small>{group.title}</small>{/if}
        {#each group.items as item (item.value)}
          <button type="button" class:on={item.value === value} onclick={() => (show(false), item.value !== value && onpick(item.value))}>{item.label}{#if item.value === value}<Icon name="check" size={16} width={2.2} />{/if}</button>
        {/each}
      {/each}
    </div>
  </div>
</div>

<style>
  .menu {
    position: relative;
    flex: none;
  }
  .act {
    gap: calc(8 * var(--u));
  }
  .act span {
    color: var(--muted);
    transition: transform 250ms var(--ease);
  }
  .act .turned {
    transform: rotate(180deg);
  }
  .list {
    position: absolute;
    z-index: 6;
    top: calc(100% + 8 * var(--u));
    right: 0;
    min-width: max(100%, calc(210 * var(--u)));
    padding: calc(6 * var(--u));
    border-radius: calc(18 * var(--u));
    background: radial-gradient(calc(220 * var(--u)) calc(140 * var(--u)) at 6% 0, var(--wash), transparent 72%), var(--surface-1);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--edge), 0 0 0 calc(3 * var(--u)) var(--frame-ring), 0 calc(16 * var(--u)) calc(40 * var(--u)) calc(-12 * var(--u)) rgba(0, 0, 0, 0.75);
  }
  .scroll {
    max-height: calc(460 * var(--u));
    overflow-y: auto;
  }
  small {
    display: block;
    padding: calc(10 * var(--u)) calc(12 * var(--u)) calc(4 * var(--u));
    font: 400 calc(14 * var(--u)) / 1.5 var(--font-body);
    color: var(--muted);
  }
  .scroll button {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: calc(18 * var(--u));
    width: 100%;
    height: calc(42 * var(--u));
    padding: 0 calc(15 * var(--u));
    border: 0;
    border-radius: 999px;
    background: transparent;
    color: var(--text-2);
    font: 600 calc(15 * var(--u)) / 1.5 var(--font-head);
    text-align: left;
    white-space: nowrap;
    cursor: pointer;
    transition: background-color var(--dur-fast) var(--ease), color var(--dur-fast) var(--ease);
  }
  .scroll button:hover,
  .scroll .on {
    background-color: rgba(255, 255, 255, 0.07);
    color: var(--text);
  }
</style>
