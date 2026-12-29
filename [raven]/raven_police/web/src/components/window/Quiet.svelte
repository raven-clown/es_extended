<script>
  import { desk, mute } from "../../lib/desk.svelte.js";
  import { more } from "../../lib/scroll.js";

  // Which kinds of cases show a card. Everybody chooses for themselves
  let { kinds, L } = $props();

  let open = $state(false);
  let closing = $state(false);
  let root;
  let timer = 0;

  function hide() {
    if (!open) return;
    open = false;
    closing = true;
    clearTimeout(timer);
    timer = setTimeout(() => (closing = false), 150);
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

<div class="quiet" bind:this={root}>
  <button type="button" class="act" aria-expanded={open} onclick={() => (open ? hide() : (open = true))}>{L.settings}</button>
  <div class="t-dropdown list" class:is-open={open} class:is-closing={closing} data-origin="top-right" inert={!open}>
    <p>{L.settings_text}</p>
    <div class="rows" use:more>
      {#each kinds as label, i (i)}
        <button type="button" role="switch" aria-checked={!desk.muted[i + 1]} onclick={() => mute(i + 1, !desk.muted[i + 1])}><span>{label}</span><i></i></button>
      {/each}
    </div>
  </div>
</div>

<style>
  .quiet {
    position: relative;
  }
  .list {
    position: absolute;
    z-index: 5;
    top: calc(100% + 6 * var(--u));
    right: 0;
    width: calc(330 * var(--u));
    padding: calc(15 * var(--u)) calc(7 * var(--u)) calc(7 * var(--u));
    border-radius: calc(16 * var(--u));
    background: radial-gradient(calc(220 * var(--u)) calc(140 * var(--u)) at 6% 0, var(--wash), transparent 72%), var(--surface-1);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--edge), 0 0 0 calc(3 * var(--u)) var(--frame-ring), 0 calc(16 * var(--u)) calc(40 * var(--u)) calc(-12 * var(--u)) rgba(0, 0, 0, 0.75);
  }
  p {
    margin: 0 calc(12 * var(--u)) calc(8 * var(--u));
    font-size: calc(14 * var(--u));
    line-height: 1.55;
    color: var(--text-2);
  }
  .rows {
    max-height: calc(330 * var(--u));
    overflow-y: auto;
  }
  .rows button {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: calc(18 * var(--u));
    width: 100%;
    height: calc(44 * var(--u));
    padding: 0 calc(12 * var(--u));
    border: 0;
    border-radius: calc(11 * var(--u));
    background: none;
    color: var(--text);
    font: 500 calc(15 * var(--u)) / 1.6 var(--font-body);
    text-align: left;
    cursor: pointer;
    transition: background-color var(--dur-fast) var(--ease);
  }
  .rows button:hover {
    background: rgba(255, 255, 255, 0.06);
  }
  span {
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
  }
  i {
    position: relative;
    flex: none;
    width: calc(40 * var(--u));
    height: calc(24 * var(--u));
    border-radius: calc(12 * var(--u));
    background: rgba(255, 255, 255, 0.12);
    transition: background-color var(--dur) var(--ease);
  }
  i::after {
    content: "";
    position: absolute;
    top: calc(3 * var(--u));
    left: calc(3 * var(--u));
    width: calc(18 * var(--u));
    height: calc(18 * var(--u));
    border-radius: 50%;
    background: #fff;
    transition: transform var(--dur) var(--ease);
  }
  [aria-checked="true"] i {
    background: var(--accent);
  }
  [aria-checked="true"] i::after {
    transform: translateX(calc(16 * var(--u)));
  }
</style>
