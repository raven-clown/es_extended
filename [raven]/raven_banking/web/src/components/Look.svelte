<script>
  import { bank, t } from "../lib/bank.svelte.js";
  import { rgb } from "../lib/format.js";

  let { name = $bindable(), color = $bindable(), label = "" } = $props();
</script>

<input class="field" maxlength={bank.nameMost} placeholder="{t('name')}, {label || t('name_hint')}" aria-label={t("name")} bind:value={name} />
<div class="colors" role="radiogroup" aria-label={t("color")}>
  {#each bank.colors as entry, i (i)}
    <button type="button" role="radio" aria-checked={color === i + 1} aria-label={entry.name} class:on={color === i + 1} style="--c:{rgb(entry.hex)}" onclick={() => (color = i + 1)}></button>
  {/each}
</div>

<style>
  .colors {
    display: flex;
    justify-content: space-between;
    padding: calc(4 * var(--u)) calc(6 * var(--u));
  }
  button {
    width: calc(30 * var(--u));
    height: calc(30 * var(--u));
    border: 0;
    border-radius: 50%;
    background: linear-gradient(180deg, rgba(255, 255, 255, 0.18), rgba(255, 255, 255, 0)) rgb(var(--c));
    opacity: 0.6;
    cursor: pointer;
    transition:
      opacity var(--dur-fast) var(--ease),
      box-shadow var(--dur-fast) var(--ease);
  }
  button:hover {
    opacity: 0.85;
  }
  button.on {
    opacity: 1;
    box-shadow:
      0 0 0 calc(2 * var(--u)) #0c0f17,
      0 0 0 calc(4 * var(--u)) rgb(var(--c));
  }
</style>
