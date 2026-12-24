<script>
  import Sheet from "./Sheet.svelte";
  import { t } from "../lib/phone.svelte.js";
  let { text, yes, bad = true, onyes, onclose } = $props();
</script>

<Sheet {onclose}>
  <p>{text}</p>
  <button class="btn press" class:bad class:main={!bad} onclick={() => { onyes(); onclose(); }}>{yes}</button>
  <button class="btn press" onclick={onclose}>{t("cancel")}</button>
</Sheet>

<style>
  p {
    margin: 6px 10px 20px;
    text-align: center;
    font-size: calc(17px * var(--t));
  }
  button {
    width: 100%;
    margin-top: 10px;
  }
</style>
