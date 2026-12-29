<script>
  import Sign from "./Sign.svelte";
  import { more } from "../../lib/scroll.js";

  // items = { value, label, right }. up opens it above its button. Without a chosen value the title stands on the button
  let { items = [], value, title = "", onpick, up = false, end = false } = $props();

  let open = $state(false);
  let closing = $state(false);
  let root;
  let timer = 0;

  const chosen = $derived(items.find((item) => item.value === value));

  function hide() {
    if (!open) return;
    open = false;
    closing = true;
    clearTimeout(timer);
    timer = setTimeout(() => (closing = false), 150);
  }

  function choose(item) {
    onpick(item.value);
    hide();
  }

  function key(e) {
    if (e.key !== "Escape" || !open) return;
    e.stopImmediatePropagation();
    hide();
  }

  $effect(() => {
    window.addEventListener("keydown", key, true);
    return () => {
      window.removeEventListener("keydown", key, true);
      clearTimeout(timer);
    };
  });
</script>

<svelte:window onpointerdown={(e) => open && !root.contains(e.target) && hide()} />

<div class="pick" bind:this={root}>
  <button type="button" class="act" class:open aria-haspopup="listbox" aria-expanded={open} disabled={!items.length} onclick={() => (open ? hide() : (open = true))}>
    <span>{chosen?.label ?? title}</span><i><Sign name="down" size={14} /></i>
  </button>
  <div class="t-dropdown list" class:is-open={open} class:is-closing={closing} class:up class:end data-origin="{up ? 'bottom' : 'top'}-{end ? 'right' : 'left'}" role="listbox" inert={!open}>
    <div class="rows" use:more>
      {#each items as item (item.value)}
        <button type="button" role="option" aria-selected={item.value === value} onclick={() => choose(item)}>
          <span>{item.label}</span>{#if item.right}<em>{item.right}</em>{/if}
        </button>
      {/each}
    </div>
  </div>
</div>

<style>
  .pick {
    position: relative;
    min-width: 0;
  }
  .act {
    width: 100%;
    justify-content: space-between;
  }
  .act span {
    overflow: hidden;
    text-overflow: ellipsis;
  }
  i {
    color: var(--muted);
    transition: transform var(--dur) var(--ease);
  }
  .open i {
    transform: rotate(180deg);
  }
  .list {
    position: absolute;
    z-index: 5;
    top: calc(100% + 6 * var(--u));
    left: 0;
    min-width: 100%;
    max-width: calc(360 * var(--u));
    padding: calc(6 * var(--u));
    border-radius: calc(16 * var(--u));
    background: radial-gradient(calc(220 * var(--u)) calc(140 * var(--u)) at 6% 0, var(--wash), transparent 72%), var(--surface-1);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--edge), 0 0 0 calc(3 * var(--u)) var(--frame-ring), 0 calc(16 * var(--u)) calc(40 * var(--u)) calc(-12 * var(--u)) rgba(0, 0, 0, 0.75);
  }
  .list.up {
    top: auto;
    bottom: calc(100% + 6 * var(--u));
  }
  .list.end {
    left: auto;
    right: 0;
  }
  .rows {
    max-height: calc(300 * var(--u));
    overflow-y: auto;
  }
  .rows button {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: calc(18 * var(--u));
    width: 100%;
    height: calc(38 * var(--u));
    padding: 0 calc(12 * var(--u));
    border: 0;
    border-radius: calc(11 * var(--u));
    background: none;
    color: var(--text-2);
    font: 500 calc(14.5 * var(--u)) / 1 var(--font-body);
    white-space: nowrap;
    text-align: left;
    cursor: pointer;
    transition: background-color var(--dur-fast) var(--ease), color var(--dur-fast) var(--ease);
  }
  .rows button:hover {
    background: rgba(255, 255, 255, 0.07);
    color: var(--text);
  }
  .rows button[aria-selected="true"] {
    background: rgba(var(--accent-rgb), 0.24);
    color: var(--text);
  }
  .rows span {
    overflow: hidden;
    text-overflow: ellipsis;
    line-height: 1.6;
  }
  em {
    font-style: normal;
    color: var(--muted);
  }
</style>
