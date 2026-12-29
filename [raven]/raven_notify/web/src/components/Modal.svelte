<script>
  let { open, children } = $props();

  let mounted = $state(false);
  let phase = $state("");
  let timer = 0;
  let frame = 0;

  const closeTime = () => parseFloat(getComputedStyle(document.documentElement).getPropertyValue("--modal-close-dur")) || 150;

  $effect(() => {
    if (open) {
      clearTimeout(timer);
      mounted = true;
      cancelAnimationFrame(frame);
      frame = requestAnimationFrame(() => {
        frame = requestAnimationFrame(() => (phase = "is-open"));
      });
    } else if (mounted) {
      cancelAnimationFrame(frame);
      phase = "is-closing";
      clearTimeout(timer);
      timer = setTimeout(() => {
        mounted = false;
        phase = "";
      }, closeTime());
    }
  });

  $effect(() => () => {
    clearTimeout(timer);
    cancelAnimationFrame(frame);
  });
</script>

{#if mounted}
  <div class="layer">
    <div class="scrim" class:on={phase === "is-open"}></div>
    <div class="t-modal dialog r-win r-cap {phase}" role="dialog" aria-modal="true">
      {@render children()}
    </div>
  </div>
{/if}
