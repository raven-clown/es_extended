<script>
  // How much of the text is left, shown once it gets close
  let { length, text } = $props();
  const used = $derived([...text].length / length);
</script>

{#if used >= 0.7}
  <span class:near={used >= 0.95}>
    <svg width="30" height="30" viewBox="0 0 30 30" aria-hidden="true"><circle cx="15" cy="15" r="12" /><circle cx="15" cy="15" r="12" pathLength="1" stroke-dasharray="1" stroke-dashoffset={1 - Math.min(1, used)} /></svg>
    {length - [...text].length}
  </span>
{/if}

<style>
  span {
    display: flex;
    align-items: center;
    gap: 8px;
    font-size: 14.5px;
    color: var(--tx2);
  }
  circle {
    fill: none;
    stroke: var(--line);
    stroke-width: 3;
  }
  circle + circle {
    stroke: var(--link);
    stroke-linecap: round;
    transform: rotate(-90deg);
    transform-origin: center;
    transition: stroke-dashoffset var(--dur) var(--ease);
  }
  .near circle + circle {
    stroke: var(--warn);
  }
</style>
