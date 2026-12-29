<script>
  import { onMount, tick } from "svelte";
  import Icon from "./Icon.svelte";

  let { items, value, onchange } = $props();

  let bar = $state(null);
  let pill = $state(null);
  let painted = false;

  function moveTo(animate) {
    if (!bar || !pill) return;
    const tab = bar.querySelector('.t-tab[aria-selected="true"]') || bar.querySelector(".t-tab");
    if (!tab) return;
    const before = pill.style.transition;
    if (!animate) pill.style.transition = "none";
    pill.style.transform = `translateX(${tab.offsetLeft}px)`;
    pill.style.width = `${tab.offsetWidth}px`;
    if (!animate) {
      void pill.offsetWidth;
      pill.style.transition = before;
    }
  }

  $effect(() => {
    value;
    items;
    tick().then(() => moveTo(painted));
  });

  onMount(() => {
    const first = requestAnimationFrame(() => {
      moveTo(false);
      painted = true;
    });
    const resize = () => moveTo(false);
    window.addEventListener("resize", resize);
    document.fonts?.ready.then(resize);
    return () => {
      cancelAnimationFrame(first);
      window.removeEventListener("resize", resize);
    };
  });
</script>

<div class="t-tabs seg r-tabs" role="tablist" bind:this={bar}>
  <span class="t-tabs-pill" aria-hidden="true" bind:this={pill}></span>
  {#each items as item (item.id)}
    <button
      type="button"
      class="t-tab"
      role="tab"
      aria-selected={value === item.id ? "true" : "false"}
      style={item.color ? `--kind:${item.color}` : ""}
      onclick={() => onchange(item.id)}
    >
      {#if item.icon}<Icon name={item.icon} />{/if}<span>{item.label}</span>
    </button>
  {/each}
</div>
