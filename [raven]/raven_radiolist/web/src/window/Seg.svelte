<script>
  // transitions.dev, tabs sliding
  import { onMount } from "svelte";
  import Icon from "./Icon.svelte";
  let { items, value, onchange, label } = $props();
  let bar = $state(null);
  let pill = $state(null);
  let painted = false;

  function move() {
    const tab = bar?.querySelector('[aria-checked="true"]');
    if (!tab || !pill) return;
    if (!painted) pill.style.transition = "none";
    pill.style.transform = `translateX(${tab.offsetLeft}px)`;
    pill.style.width = `${tab.offsetWidth}px`;
    void pill.offsetWidth;
    pill.style.transition = "";
    painted = tab.offsetWidth > 0;
  }
  $effect(() => {
    value;
    items.map((item) => item.text).join();
    move();
  });
  onMount(() => {
    const again = () => {
      painted = false;
      move();
    };
    document.fonts?.ready.then(again);
    window.addEventListener("resize", again);
    return () => window.removeEventListener("resize", again);
  });
</script>

<div class="segs" role="radiogroup" aria-label={label} bind:this={bar}>
  <span class="seg-pill" bind:this={pill}></span>
  {#each items as item (item.id)}
    <button type="button" role="radio" aria-checked={value === item.id} onclick={() => onchange(item.id)}>
      {#if item.icon}<Icon name={item.icon} size={16} />{/if}<span>{item.text}</span>
    </button>
  {/each}
</div>
