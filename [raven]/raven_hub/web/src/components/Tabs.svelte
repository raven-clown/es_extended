<script>
  import { glide } from "../lib/motion.js";
  import { sideways } from "../lib/scroll.js";

  let { items, value, onchange, label = "" } = $props();

  let bar = $state();
  let mark = $state({ x: 0, w: 0 });
  let still = $state(true);
  let none = $state(false);

  $effect(() => {
    void items.length;
    const tab = bar?.querySelectorAll(".t-tab")[items.findIndex((item) => item.name === value)];
    none = !tab;
    if (!tab) return;
    const place = () => (mark = { x: tab.offsetLeft, w: tab.offsetWidth });
    place();
    const sizes = new ResizeObserver(place);
    sizes.observe(tab);
    const id = requestAnimationFrame(() => (still = false));
    return () => {
      sizes.disconnect();
      cancelAnimationFrame(id);
    };
  });

  function pick(name, node) {
    if (name === value) return;
    onchange(name);
    node.scrollIntoView({ behavior: glide(), inline: "nearest", block: "nearest" });
  }
</script>

<div class="scroll" use:sideways>
  <div class="t-tabs r-tabs" role="tablist" aria-label={label} bind:this={bar}>
    <span class="t-tabs-pill" class:still class:none style="transform:translateX({mark.x}px);width:{mark.w}px"></span>
    {#each items as item (item.name)}
      <button type="button" class="t-tab" role="tab" aria-selected={value === item.name} onclick={(e) => pick(item.name, e.currentTarget)}>
        {item.label ?? item.name}
      </button>
    {/each}
  </div>
</div>

<style>
  .scroll {
    min-width: 0;
    overflow-x: auto;
    margin: calc(-8 * var(--u)) calc(-10 * var(--u));
    padding: calc(8 * var(--u)) calc(6 * var(--u));
  }
  .scroll[data-more="true"] {
    -webkit-mask-image: linear-gradient(90deg, #000 calc(100% - 46 * var(--u)), transparent);
    mask-image: linear-gradient(90deg, #000 calc(100% - 46 * var(--u)), transparent);
  }
  .t-tabs .t-tab {
    justify-content: center;
    min-width: calc(104 * var(--u));
  }
  .t-tabs .none {
    opacity: 0;
  }
  .still {
    transition: none;
  }
</style>
