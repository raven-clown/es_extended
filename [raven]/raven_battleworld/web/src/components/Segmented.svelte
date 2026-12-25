<script>
  // accent for tabs inside of a page, width is the least one of a tab
  let { items = [], value, onchange, accent = false, width = 0 } = $props();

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

<div class="t-tabs" class:accent style="--tab:{width}" role="tablist" bind:this={bar}>
  <span class="t-tabs-pill" bind:this={pill}></span>
  {#each items as item (item.name)}
    <button type="button" class="t-tab" role="tab" aria-selected={value === item.name ? "true" : "false"} onclick={() => value !== item.name && onchange(item.name)}>{item.label}</button>
  {/each}
</div>
