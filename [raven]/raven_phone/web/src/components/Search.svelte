<script>
  import Icon from "./Icon.svelte";
  import { t } from "../lib/phone.svelte.js";
  let { value = $bindable(""), most = 60, hint = t("search") } = $props();
</script>

<label class="find">
  <Icon name="search" size={19} width={2} />
  <input bind:value maxlength={most} placeholder={hint} />
  {#if value}<button onclick={() => (value = "")} aria-label={t("cancel")}><Icon name="x" size={17} width={2.2} /></button>{/if}
</label>

<style>
  .find {
    display: flex;
    align-items: center;
    gap: 10px;
    height: 46px;
    padding: 0 14px;
    margin-bottom: 14px;
    border-radius: 15px;
    color: var(--tx3);
    background: var(--card);
    box-shadow: var(--card-hi);
  }
  input {
    color: var(--tx);
    font-size: calc(16.5px * var(--t));
  }
  button {
    display: grid;
  }
</style>
