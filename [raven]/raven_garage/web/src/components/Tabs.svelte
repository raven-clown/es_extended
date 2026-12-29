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
    if (!animate) {
      const prev = pill.style.transition;
      pill.style.transition = "none";
      pill.style.transform = `translateX(${tab.offsetLeft}px)`;
      pill.style.width = `${tab.offsetWidth}px`;
      void pill.offsetWidth;
      pill.style.transition = prev;
    } else {
      pill.style.transform = `translateX(${tab.offsetLeft}px)`;
      pill.style.width = `${tab.offsetWidth}px`;
    }
  }

  $effect(() => {
    value;
    items.map((i) => i.id + i.label + (i.count ?? "")).join();
    tick().then(() => moveTo(painted && !!bar && getComputedStyle(bar).visibility === "visible"));
  });

  function sideways(e) {
    const room = e.currentTarget;
    if (room.scrollWidth > room.clientWidth) room.scrollLeft += e.deltaY || e.deltaX;
  }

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

<div class="tabs-room" onwheel={sideways}>
  <div class="t-tabs r-tabs" role="tablist" bind:this={bar}>
    <span class="t-tabs-pill" aria-hidden="true" bind:this={pill}></span>
    {#each items as item (item.id)}
      <button class="t-tab" class:starred={item.icon === "star-fill"} role="tab" aria-selected={value === item.id ? "true" : "false"} onclick={() => onchange(item.id)}>
        {#if item.icon}<Icon name={item.icon} />{/if}
        <span>{item.label}</span>
        {#if item.count != null}<span class="tab-count">{item.count}</span>{/if}
      </button>
    {/each}
  </div>
</div>
