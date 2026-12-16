<script>
  import { ART } from "../lib/art.js";

  let { kind = "sedan" } = $props();

  const shapes = $derived(ART[kind] || ART.sedan);
</script>

<svg class="va" viewBox="0 0 160 80" aria-hidden="true">
  {#each shapes as s, i (i)}
    {#if s[0] === "w"}
      <circle class="va-w" cx={s[1]} cy={s[2]} r={s[3]} />
      <circle class="va-h" cx={s[1]} cy={s[2]} r={Math.max(1.6, s[3] * 0.32)} />
    {:else}
      <path class="va-{s[0]}" d={s[1]} />
    {/if}
  {/each}
</svg>
