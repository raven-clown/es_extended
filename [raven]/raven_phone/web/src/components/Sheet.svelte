<script>
  import { awake } from "../lib/awake.js";
  import { fade, sheet } from "../lib/motion.js";
  let { title = "", onclose, children } = $props();
  let node = $state();
  const key = (e) => {
    if (e.key === "Escape" && awake(node)) {
      e.stopPropagation();
      onclose();
    }
  };
</script>

<svelte:window onkeydowncapture={key} />
<div class="hold" bind:this={node}>
  <button class="scrim" tabindex="-1" aria-hidden="true" onclick={onclose} transition:fade={{ time: 220 }}></button>
  <div class="sheet" role="dialog" aria-label={title} in:sheet={{}} out:sheet={{}}>
    <i class="grip"></i>
    {#if title}<h3>{title}</h3>{/if}
    {@render children()}
  </div>
</div>

<style>
  .hold {
    position: absolute;
    inset: 0;
    z-index: 8;
    overflow: hidden;
  }
  .scrim {
    position: absolute;
    inset: 0;
    background: rgba(4, 6, 10, 0.55);
    cursor: default;
  }
  .sheet {
    position: absolute;
    left: 8px;
    right: 8px;
    bottom: 8px;
    max-height: 800px;
    overflow: hidden auto;
    padding: 12px 16px 34px;
    border-radius: 34px 34px 57px 57px;
    background: var(--bg);
    box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.1), 0 -20px 50px -20px rgba(0, 0, 0, 0.6);
  }
  .grip {
    display: block;
    width: 40px;
    height: 5px;
    margin: 0 auto 12px;
    border-radius: 3px;
    background: var(--tx3);
    opacity: 0.5;
  }
  h3 {
    margin: 0 6px 14px;
    font: 600 calc(21px * var(--t)) / 1.35 var(--head);
  }
</style>
