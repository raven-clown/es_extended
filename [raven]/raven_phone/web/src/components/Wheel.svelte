<script>
  import { two } from "../lib/rules.js";
  const ROW = 46;
  let { value, count, label = "", onchange } = $props();
  let box = $state();
  let settle;
  let seen = -1;

  $effect(() => {
    if (box && value !== seen) {
      seen = value;
      box.scrollTop = value * ROW;
    }
  });
  function scrolled() {
    clearTimeout(settle);
    settle = setTimeout(() => {
      if (!box) return;
      const next = Math.min(count - 1, Math.max(0, Math.round(box.scrollTop / ROW)));
      if (next !== seen) onchange((seen = next));
    }, 60);
  }
  const step = (by) => box.scrollTo({ top: Math.min(count - 1, Math.max(0, Math.round(box.scrollTop / ROW) + by)) * ROW, behavior: "smooth" });
  function key(e) {
    if (e.key === "ArrowDown" || e.key === "ArrowUp") {
      e.preventDefault();
      step(e.key === "ArrowDown" ? 1 : -1);
    }
  }
  function wheel(e) {
    e.preventDefault();
    step(Math.sign(e.deltaY));
  }
  let from = null;
  function down(e) {
    from = { y: e.clientY, top: box.scrollTop, k: box.getBoundingClientRect().height / box.offsetHeight, moved: false };
    box.setPointerCapture(e.pointerId);
  }
  function drag(e) {
    if (!from) return;
    const by = (e.clientY - from.y) / from.k;
    if (Math.abs(by) > 4) from.moved = true;
    box.scrollTop = from.top - by;
  }
  function up(e) {
    if (!from) return;
    const { moved, k } = from;
    from = null;
    if (moved) return step(0);
    const row = Math.floor((e.clientY - box.getBoundingClientRect().top) / k / ROW) - 2;
    if (row) step(row);
  }
</script>

<div class="wheel">
  <div class="roll" bind:this={box} role="spinbutton" tabindex="0" aria-label={label} aria-valuenow={value} aria-valuemin="0" aria-valuemax={count - 1} onscroll={scrolled} onkeydown={key} onwheel={wheel} onpointerdown={down} onpointermove={drag} onpointerup={up} onpointercancel={() => (from = null)}>
    {#each { length: count } as _, i (i)}<span class:on={i === value}>{two(i)}</span>{/each}
  </div>
  {#if label}<small>{label}</small>{/if}
</div>

<style>
  .wheel {
    display: flex;
    align-items: center;
    gap: 6px;
  }
  .roll {
    height: 230px;
    width: 86px;
    padding: 92px 0;
    overflow: hidden scroll;
    cursor: ns-resize;
    touch-action: none;
    -webkit-mask: linear-gradient(transparent, #000 38%, #000 62%, transparent);
    mask: linear-gradient(transparent, #000 38%, #000 62%, transparent);
  }
  .roll:focus-visible {
    outline: none;
    color: var(--link);
  }
  span {
    display: block;
    height: 46px;
    text-align: center;
    font: 600 30px / 46px var(--head);
    color: var(--tx3);
    transition: color var(--dur) var(--ease);
  }
  span.on {
    color: inherit;
  }
  small {
    color: var(--tx2);
  }
</style>
