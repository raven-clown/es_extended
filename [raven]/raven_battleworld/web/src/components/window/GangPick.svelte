<script>
  import Badge from "../Badge.svelte";
  import { more } from "../../lib/scroll.js";
  import { fill } from "../../lib/text.js";

  let { gangs, value, taken, right = false, L, onpick } = $props();

  let open = $state(false);
  let closing = $state(false);
  let search = $state("");
  let box;
  let input = $state();

  const list = $derived((gangs ?? []).filter((gang) => gang.id !== taken?.id && `${gang.name} ${gang.tag}`.toLowerCase().includes(search.trim().toLowerCase())));

  function show(on) {
    if (on === open) return;
    open = on;
    closing = !on;
    if (on) {
      search = "";
      setTimeout(() => input?.focus({ preventScroll: true }), 30);
    }
  }

  function outside(e) {
    if (open && !box.contains(e.target)) show(false);
  }

  function key(e) {
    if (e.key !== "Escape" || !open) return;
    e.stopPropagation();
    show(false);
  }
</script>

<svelte:window onpointerdown={outside} />

<!-- svelte-ignore a11y_no_static_element_interactions -->
<div class="pick" class:right bind:this={box} onkeydown={key}>
  <button type="button" class="act" onclick={() => show(!open)}>{value ? L.change : L.pick_gang}</button>
  <div class="menu t-dropdown" class:is-open={open} class:is-closing={closing && !open} data-origin={right ? "top-right" : "top-left"} inert={!open}>
    <input class="field" bind:this={input} bind:value={search} placeholder={L.search_gang} maxlength="40" />
    <div class="list" use:more>
      {#each list as gang (gang.id)}
        <button type="button" class:on={gang.id === value?.id} onclick={() => (onpick(gang), show(false))}><Badge side={gang} size={34} /><b>{gang.name}</b><small>{fill(L.online, gang.online)}</small></button>
      {:else}
        <p>{gangs ? L.no_gangs : " "}</p>
      {/each}
    </div>
  </div>
</div>

<style>
  .pick {
    position: relative;
    flex: none;
  }
  .menu {
    position: absolute;
    z-index: 5;
    top: calc(100% + 8 * var(--u));
    left: 0;
    width: calc(340 * var(--u));
    padding: calc(10 * var(--u));
    border-radius: calc(18 * var(--u));
    background: radial-gradient(calc(220 * var(--u)) calc(140 * var(--u)) at 6% 0, var(--wash), transparent 72%), var(--surface-1);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--edge), 0 0 0 calc(3 * var(--u)) var(--frame-ring), 0 calc(16 * var(--u)) calc(40 * var(--u)) calc(-12 * var(--u)) rgba(0, 0, 0, 0.75);
  }
  .right .menu {
    left: auto;
    right: 0;
  }
  .list {
    height: calc(300 * var(--u));
    margin-top: calc(8 * var(--u));
    overflow-y: auto;
  }
  .list button {
    display: flex;
    align-items: center;
    gap: calc(12 * var(--u));
    width: 100%;
    height: calc(48 * var(--u));
    padding: 0 calc(10 * var(--u));
    border: 0;
    border-radius: calc(12 * var(--u));
    background: transparent;
    color: var(--text);
    text-align: left;
    cursor: pointer;
    transition: background-color var(--dur-fast) var(--ease);
  }
  .list button:hover,
  .list .on {
    background-color: rgba(255, 255, 255, 0.07);
  }
  b {
    flex: 1;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font: 600 calc(15.5 * var(--u)) / 1.5 var(--font-head);
  }
  small,
  p {
    font: 400 calc(14 * var(--u)) / 1.5 var(--font-body);
    color: var(--muted);
  }
  p {
    margin: calc(110 * var(--u)) 0 0;
    text-align: center;
  }
</style>
