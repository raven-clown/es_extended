<script>
  let { options, value, onchange, wide = true } = $props();
  let bar = $state();
  let pill = $state({ x: 0, w: 0 });
  const measure = () => {
    const tab = bar?.querySelector('[aria-selected="true"]');
    if (tab) pill = { x: tab.offsetLeft, w: tab.offsetWidth };
  };
  $effect(() => {
    value;
    options;
    measure();
  });
</script>

<div class="t-tabs" class:wide role="tablist" bind:this={bar} bind:clientWidth={null, measure}>
  <i class="t-tabs-pill" style:width="{pill.w}px" style:transform="translateX({pill.x}px)"></i>
  {#each options as option (option.value)}
    <button class="t-tab" role="tab" aria-selected={option.value === value} onclick={() => onchange(option.value)}>{option.label}</button>
  {/each}
</div>

<style>
  .t-tabs {
    --tabs-bar-bg: var(--card2);
    --tabs-pill-bg: var(--card);
    border-radius: 15px;
    padding: 4px;
  }
  .wide {
    display: flex;
  }
  .wide .t-tab {
    flex: 1 1 0;
    min-width: 0;
  }
  .t-tab {
    height: 38px;
    padding: 0 10px;
    border-radius: 11px;
    text-align: center;
    font-weight: 500;
    font-size: calc(15px * var(--t));
    white-space: nowrap;
  }
  .t-tabs-pill {
    top: 4px;
    height: 38px;
    border-radius: 11px;
    box-shadow: var(--card-hi), 0 0 0 1px var(--line);
  }
</style>
