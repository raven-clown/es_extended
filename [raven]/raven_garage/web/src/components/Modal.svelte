<script>
  import { cssMs } from "../lib/motion.js";

  let { open, scrim = true, onscrim, kind = "", children } = $props();

  let mounted = $state(false);
  let phase = $state("");
  let timer = 0;
  let frame = 0;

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
      }, cssMs("--modal-close-dur", 150));
    }
  });

  $effect(() => () => {
    clearTimeout(timer);
    cancelAnimationFrame(frame);
  });
</script>

{#if mounted}
  <div class="modal-layer {kind}" class:with-scrim={scrim} oncontextmenu={(e) => e.preventDefault()}>
    {#if scrim}
      <div class="scrim" class:on={phase === "is-open"} onclick={() => onscrim?.()}></div>
    {/if}
    <div class="t-modal r-win r-cap dialog {kind} {phase}" role="dialog">
      {@render children()}
    </div>
  </div>
{/if}
