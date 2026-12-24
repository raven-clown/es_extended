<script>
  import { bank, t } from "../lib/bank.svelte.js";
  import { dissolve } from "../lib/motion.js";

  let { text, yes, no = t("back"), run, back } = $props();
</script>

<div class="sure" in:dissolve>
  <span>{text}</span>
  <button type="button" class="act bad" disabled={bank.busy} onclick={run}>{yes}</button>
  <button type="button" class="act" onclick={back}>{no}</button>
</div>

<style>
  .sure {
    display: grid;
    gap: calc(8 * var(--u));
    font-size: calc(13 * var(--u));
    line-height: 1.55;
    color: var(--text-2);
  }
</style>
