<script>
  // items = { name, label, off }. plain has no ground of its own, for the header
  let { items = [], value, onchange, plain = false } = $props();

  let bar;
  let pill;
  let painted = false;

  function moveTo(animate) {
    if (!bar || !pill) return;
    const tab = bar.querySelector('.t-tab[aria-selected="true"]');
    pill.style.opacity = tab ? "1" : "0";
    if (!tab) return;
    const prev = pill.style.transition;
    if (!animate) pill.style.transition = "none";
    pill.style.transform = `translateX(${tab.offsetLeft}px)`;
    pill.style.width = `${tab.offsetWidth}px`;
    if (animate) return;
    void pill.offsetWidth;
    pill.style.transition = prev;
  }

  $effect(() => {
    void value;
    void items.length;
    moveTo(painted);
    painted = true;
  });

  $effect(() => {
    const sizes = new ResizeObserver(() => moveTo(false));
    sizes.observe(bar);
    document.fonts?.ready.then(() => moveTo(false));
    return () => sizes.disconnect();
  });
</script>

<div class="t-tabs" class:plain role="tablist" bind:this={bar}>
  <span class="t-tabs-pill" bind:this={pill}></span>
  {#each items as item (item.name)}
    <button type="button" class="t-tab" role="tab" disabled={item.off} aria-selected={value === item.name ? "true" : "false"} onclick={() => value !== item.name && onchange(item.name)}>{item.label}</button>
  {/each}
</div>
