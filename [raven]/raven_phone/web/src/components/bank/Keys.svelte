<script>
  import Icon from "../Icon.svelte";
  import { awake } from "../../lib/awake.js";
  import { typeAmount } from "../../lib/money.js";
  import { t } from "../../lib/phone.svelte.js";

  let { value = $bindable(), still = false, low = false } = $props();
  let node = $state();
  const press = (v) => !still && (value = typeAmount(value, v));
  function key(e) {
    if (!awake(node) || /INPUT|TEXTAREA/.test(document.activeElement?.tagName)) return;
    if (/^\d$/.test(e.key)) press(e.key);
    else if (e.key === "Backspace") press("back");
  }
</script>

<svelte:window onkeydown={key} />
<div class="keys" class:low bind:this={node}>
  {#each ["1", "2", "3", "4", "5", "6", "7", "8", "9", "000", "0"] as k (k)}<button class="press" onclick={() => press(k)}>{k}</button>{/each}
  <button class="press small" onclick={() => press("back")} aria-label={t("delete")}><Icon name="erase" size={28} /></button>
</div>

<style>
  .keys {
    display: grid;
    grid-template-columns: repeat(3, 1fr);
    gap: 9px;
    margin: 2px 0 4px;
  }
  button {
    height: 69px;
    border-radius: 20px;
    font: 500 27px var(--head);
    text-align: center;
    background: var(--card);
    box-shadow: var(--card-hi);
  }
  .low button {
    height: 54px;
    border-radius: 17px;
    font-size: 24px;
  }
  .small {
    display: grid;
    place-items: center;
    color: var(--tx2);
    background: none;
    box-shadow: none;
  }
</style>
