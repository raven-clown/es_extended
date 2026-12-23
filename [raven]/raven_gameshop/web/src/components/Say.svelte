<script>
  import { note } from "../lib/game.svelte.js";
  import { dissolve } from "../lib/motion.js";

  const now = $derived(note());
  const id = $derived(now.text.replace(/\d+/g, "0"));
</script>

{#if now.text}<span class="say {now.kind}" role="status">{#key id}<span in:dissolve>{now.text}</span>{/key}</span>{/if}

<style>
  .say {
    font-size: calc(15 * var(--u));
    line-height: 1.4;
    color: var(--text-2);
  }
  .success {
    color: var(--ok);
  }
  .warning,
  .error {
    color: var(--red);
  }
</style>
