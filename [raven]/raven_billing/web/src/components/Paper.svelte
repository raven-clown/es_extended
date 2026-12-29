<script>
  import { tick } from "svelte";

  let { label, title, aside = "", hint = "", calm = false, first = null, leaving = $bindable(false), over, children, buttons } = $props();

  let open = $state(false);
  let box = $state();
  let going = 0;

  $effect(() => {
    tick().then(() => {
      void box?.offsetWidth;
      open = true;
      first?.()?.focus({ preventScroll: true });
    });
  });

  export function shut() {
    if (leaving) return;
    leaving = true;
    open = false;
    going = setTimeout(over, 150);
  }

  // Asked for again while it was still closing
  export function reopen() {
    clearTimeout(going);
    leaving = false;
    open = true;
  }
</script>

<div class="over t-scrim" class:is-open={open} class:is-closing={leaving} role="presentation" onclick={(e) => e.target === e.currentTarget && shut()}>
  <div class="slip t-modal" class:is-open={open} class:is-closing={leaving} role="dialog" aria-modal="true" aria-label={label} bind:this={box}>
    <div class="paper">
      <div class="title">
        <h2 class="cut">{title}</h2>
        <span>{aside}</span>
      </div>
      {@render children()}
      <p class="hint" class:calm class:in={hint} role="status">{hint}</p>
    </div>
    <div class="buttons">{@render buttons()}</div>
  </div>
</div>

<style>
  .over {
    position: absolute;
    inset: 0;
    z-index: 5;
    display: grid;
    place-items: center;
    border-radius: inherit;
    background: rgba(5, 8, 14, 0.74);
  }
  .over.is-closing {
    pointer-events: none;
  }
  .slip {
    width: calc(400 * var(--u));
    display: grid;
    grid-template-columns: minmax(0, 1fr);
    gap: calc(12 * var(--u));
  }
  .paper {
    --cut: calc(9 * var(--u));
    display: flex;
    flex-direction: column;
    padding: calc(20 * var(--u)) calc(22 * var(--u)) calc(18 * var(--u));
    border-radius: calc(20 * var(--u)) calc(20 * var(--u)) 0 0;
    background: radial-gradient(calc(300 * var(--u)) calc(170 * var(--u)) at 6% 0, var(--wash), transparent 72%), linear-gradient(180deg, #1a202d, #10141d);
    -webkit-mask: radial-gradient(circle at 50% 100%, transparent calc(var(--cut) * 0.62), #000 calc(var(--cut) * 0.66)) 0 0 / calc(var(--cut) * 2) 100%;
    mask: radial-gradient(circle at 50% 100%, transparent calc(var(--cut) * 0.62), #000 calc(var(--cut) * 0.66)) 0 0 / calc(var(--cut) * 2) 100%;
  }
  .title {
    display: flex;
    align-items: baseline;
    justify-content: space-between;
    gap: calc(12 * var(--u));
    font-size: calc(12.5 * var(--u));
    color: var(--muted);
  }
  .title span {
    flex-shrink: 0;
  }
  h2 {
    margin: 0;
    font-family: var(--font-head);
    font-size: calc(17 * var(--u));
    font-weight: 600;
    line-height: 1.5;
    color: var(--text);
  }
  .paper :global(dl) {
    flex-shrink: 0;
    max-height: calc(132 * var(--u));
    margin: calc(6 * var(--u)) 0 0;
    overflow-y: auto;
    font-size: calc(13.5 * var(--u));
  }
  .paper :global(dl div) {
    display: flex;
    justify-content: space-between;
    gap: calc(16 * var(--u));
    line-height: calc(26 * var(--u));
  }
  .paper :global(dt) {
    color: var(--text-2);
  }
  .paper :global(dd) {
    margin: 0;
    font-family: var(--font-head);
    font-weight: 500;
  }
  .paper :global(hr) {
    width: 100%;
    margin: calc(12 * var(--u)) 0 calc(8 * var(--u));
    border: 0;
    border-top: calc(1 * var(--u)) dashed var(--line-strong);
  }
  .paper :global(.amount) {
    display: flex;
    align-items: center;
    justify-content: space-between;
    height: calc(58 * var(--u));
    font-size: calc(13.5 * var(--u));
    color: var(--text-2);
  }
  .paper :global(.amount b) {
    display: flex;
    font-family: var(--font-head);
    font-size: calc(32 * var(--u));
    font-weight: 600;
    letter-spacing: -0.015em;
    color: var(--text);
    transition: color var(--dur-fast) var(--ease);
  }
  .paper :global(.amount.bad b) {
    color: #ff9c9c;
  }
  .paper :global(h4) {
    margin: calc(14 * var(--u)) 0 calc(4 * var(--u));
    font-family: var(--font-head);
    font-size: calc(12.5 * var(--u));
    font-weight: 600;
    line-height: 1.6;
    color: var(--muted);
  }
  .hint {
    display: grid;
    align-items: center;
    height: calc(42 * var(--u));
    margin: calc(6 * var(--u)) 0 0;
    font-size: calc(13 * var(--u));
    line-height: 1.5;
    color: #ff9c9c;
    opacity: 0;
    transition: opacity var(--dur) var(--ease);
  }
  .hint.in {
    opacity: 1;
  }
  .hint.calm {
    color: var(--text-2);
  }
  .buttons {
    display: grid;
    grid-template-columns: auto minmax(0, 1fr);
    gap: calc(10 * var(--u));
  }
  .buttons :global(.act) {
    height: calc(46 * var(--u));
    font-size: calc(14.5 * var(--u));
  }
  .buttons :global(.act:not(.go)),
  .buttons :global(.act:disabled) {
    background: linear-gradient(180deg, #0d1018, #171b26);
  }
  @media (prefers-reduced-motion: reduce) {
    .hint {
      transition: none;
    }
  }
</style>
