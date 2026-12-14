<script>
  import Icon from "./Icon.svelte";

  let { options = [], value = $bindable() } = $props();
  let buttons = $state({});
  let pill = $state({ x: 0, w: 0, ready: false });

  function measure() {
    const el = buttons[value];
    if (!el) return;
    pill = { x: el.offsetLeft, w: el.offsetWidth, ready: true };
  }

  $effect(() => {
    value;
    options.length;
    requestAnimationFrame(measure);
  });
</script>

<div class="tabs" role="tablist">
  <span class="pill" class:ready={pill.ready} style="width:{pill.w}px;transform:translateX({pill.x}px)"></span>
  {#each options as o (o.value)}
    <button type="button" role="tab" class:on={o.value === value} bind:this={buttons[o.value]} onclick={() => (value = o.value)}>
      <Icon name={o.icon} size={14} />
      <span>{o.label}</span>
      {#if o.count != null}<em>{o.count}</em>{/if}
    </button>
  {/each}
</div>
