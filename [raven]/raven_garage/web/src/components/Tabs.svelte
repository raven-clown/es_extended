<script>
  import { onMount, tick } from "svelte";
  import Icon from "./Icon.svelte";
  import { scrollFor } from "../lib/tabs.js";

  let { items, value, onchange } = $props();

  let bar = $state(null);
  let pill = $state(null);
  let space = $state(null);
  let before = $state(false);
  let after = $state(false);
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

  function ends() {
    if (!space) return;
    before = space.scrollLeft > 1;
    after = space.scrollLeft < space.scrollWidth - space.clientWidth - 1;
  }

  function show(animate) {
    const tab = bar?.querySelector('.t-tab[aria-selected="true"]');
    if (!tab || !space) return;
    space.scrollTo({ left: scrollFor(tab.offsetLeft, tab.offsetWidth, space.scrollLeft, space.clientWidth), behavior: animate ? "smooth" : "auto" });
    ends();
  }

  $effect(() => {
    value;
    items.map((i) => i.id + i.label + (i.count ?? "")).join();
    tick().then(() => {
      const animate = painted && !!bar && getComputedStyle(bar).visibility === "visible";
      moveTo(animate);
      show(animate);
    });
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
    const resize = () => {
      moveTo(false);
      show(false);
    };
    window.addEventListener("resize", resize);
    document.fonts?.ready.then(resize);
    return () => {
      cancelAnimationFrame(first);
      window.removeEventListener("resize", resize);
    };
  });
</script>

<div class="tabs-room" class:before class:after bind:this={space} onwheel={sideways} onscroll={ends}>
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
