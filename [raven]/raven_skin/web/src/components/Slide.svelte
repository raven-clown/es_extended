<script>
  // A slider from min to max. With a middle it fills from there
  let { value, min = 0, max = 10, middle = null, onchange, label = "", show = String } = $props();

  let bar = $state();
  let held = $state(false);

  const part = (n) => (max > min ? ((n - min) / (max - min)) * 100 : 0);
  const from = $derived(part(middle ?? min));
  const to = $derived(part(value));

  function at(e) {
    const box = bar.getBoundingClientRect();
    const next = Math.round(min + Math.min(1, Math.max(0, (e.clientX - box.left) / box.width)) * (max - min));
    if (next !== value) onchange(next);
  }
  function down(e) {
    if (e.button !== 0) return;
    held = true;
    bar.setPointerCapture(e.pointerId);
    at(e);
  }
  function key(e) {
    const by = { ArrowLeft: -1, ArrowDown: -1, ArrowRight: 1, ArrowUp: 1 }[e.key];
    if (!by) return;
    e.preventDefault();
    e.stopPropagation();
    onchange(Math.min(max, Math.max(min, value + by)));
  }
</script>

<div
  class="slide"
  class:held
  bind:this={bar}
  role="slider"
  tabindex="0"
  aria-label={label}
  aria-valuemin={min}
  aria-valuemax={max}
  aria-valuenow={value}
  aria-valuetext={show(value)}
  onpointerdown={down}
  onpointermove={(e) => held && at(e)}
  onpointerup={() => (held = false)}
  onpointercancel={() => (held = false)}
  onkeydown={key}
>
  <span class="rail"><i class:edge={middle === null} style="--from:{Math.min(from, to)}%;--long:{Math.abs(to - from)}%"></i>{#if middle !== null}<u style="left:{from}%"></u>{/if}</span>
  <span class="knob" style="left:{to}%"></span>
</div>

<style>
  .slide {
    position: relative;
    height: calc(24 * var(--u));
    margin: 0 calc(8 * var(--u));
    cursor: pointer;
    touch-action: none;
  }
  .rail {
    position: absolute;
    top: calc(50% - 2.5 * var(--u));
    left: calc(-8 * var(--u));
    right: calc(-8 * var(--u));
    height: calc(5 * var(--u));
    border-radius: 99px;
    background: var(--control-on);
    border: solid transparent;
    border-width: 0 calc(8 * var(--u));
    background-clip: border-box;
  }
  i,
  u {
    position: absolute;
    top: 0;
    bottom: 0;
    border-radius: 99px;
    background: var(--accent);
  }
  i {
    left: var(--from);
    width: var(--long);
  }
  .edge {
    left: calc(-8 * var(--u));
    width: calc(var(--long) + 8 * var(--u));
  }
  u {
    width: calc(2 * var(--u));
    margin-left: calc(-1 * var(--u));
    background: var(--muted);
  }
  .knob {
    position: absolute;
    top: 50%;
    width: calc(16 * var(--u));
    height: calc(16 * var(--u));
    margin: calc(-8 * var(--u)) 0 0 calc(-8 * var(--u));
    border-radius: 50%;
    background: #f3f6fb;
    box-shadow: 0 calc(2 * var(--u)) calc(6 * var(--u)) rgba(0, 0, 0, 0.45);
    transition: transform var(--dur-fast) var(--ease);
  }
  .slide:hover .knob,
  .held .knob {
    transform: scale(1.15);
  }
  .slide:focus-visible .knob {
    box-shadow: 0 0 0 calc(4 * var(--u)) var(--accent-line);
  }
</style>
