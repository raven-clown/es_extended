<script>
  import { bank, t } from "../../lib/bank.svelte.js";
  import { rgb } from "../../lib/format.js";

  let { name = $bindable(), color = $bindable(), label = "" } = $props();
</script>

<label class="cap" for="name">{t("name")}<em>{t("optional")}</em></label>
<input id="name" class="field" maxlength={bank.nameMost} placeholder={label || t("name_hint")} bind:value={name} />
<span class="cap">{t("color")}</span>
<div class="colors" role="radiogroup" aria-label={t("color")}>
  {#each bank.colors as entry, i (i)}
    <button type="button" role="radio" aria-checked={color === i + 1} aria-label={entry.name} class:on={color === i + 1} style="--c:{rgb(entry.hex)}" onclick={() => (color = i + 1)}></button>
  {/each}
</div>

<style>
  em {
    font-style: normal;
    color: var(--faint);
  }
  .colors {
    display: grid;
    grid-template-columns: repeat(6, 1fr);
    gap: calc(7 * var(--u));
  }
  button {
    height: calc(38 * var(--u));
    border: 0;
    border-radius: calc(4 * var(--u));
    background: linear-gradient(180deg, rgba(255, 255, 255, 0.16), rgba(255, 255, 255, 0)) rgb(var(--c));
    opacity: 0.55;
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
      0 0 0 calc(2 * var(--u)) #161a25,
      0 0 0 calc(4 * var(--u)) rgb(var(--c));
  }
</style>
