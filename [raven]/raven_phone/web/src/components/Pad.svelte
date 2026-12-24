<script>
  import { awake } from "../lib/awake.js";
  import { t } from "../lib/phone.svelte.js";
  let { title, size = 4, disabled = false, check, oncancel } = $props();
  let code = $state("");
  let wrong = $state(false);
  let busy = false;
  let node = $state();

  async function add(digit) {
    if (disabled || busy || code.length >= size) return;
    wrong = false;
    code += digit;
    if (code.length < size) return;
    busy = true;
    const right = await check(code);
    busy = false;
    code = "";
    wrong = !right;
  }
  function key(e) {
    if (!awake(node)) return;
    if (/^\d$/.test(e.key)) add(e.key);
    else if (e.key === "Backspace") code = code.slice(0, -1);
  }
</script>

<svelte:window onkeydown={key} />

<div class="pad" class:disabled bind:this={node}>
  <h3>{title}</h3>
  <div class="dots" class:wrong>{#each { length: size } as _, i (i)}<i class:on={i < code.length}></i>{/each}</div>
  <div class="keys">
    {#each ["1", "2", "3", "4", "5", "6", "7", "8", "9"] as digit (digit)}<button class="rnd press" onclick={() => add(digit)}>{digit}</button>{/each}
    <button class="word" onclick={oncancel}>{t("cancel")}</button>
    <button class="rnd press" onclick={() => add("0")}>0</button>
    <button class="word" onclick={() => (code = code.slice(0, -1))}>{t("delete")}</button>
  </div>
</div>

<style>
  .pad {
    position: relative;
    display: grid;
    justify-items: center;
    width: 100%;
  }
  h3 {
    font: 500 19px/1.4 var(--body);
  }
  .dots {
    display: flex;
    gap: 20px;
    margin: 24px 0 46px;
  }
  .dots i {
    width: 14px;
    height: 14px;
    border-radius: 50%;
    box-shadow: inset 0 0 0 1.6px currentColor;
    transition: background-color var(--dur-fast) var(--ease), box-shadow var(--dur-fast) var(--ease);
  }
  .dots i.on {
    background-color: currentColor;
  }
  .dots.wrong i {
    box-shadow: inset 0 0 0 1.6px #ff5d5d;
  }
  .keys {
    display: grid;
    grid-template-columns: repeat(3, 82px);
    gap: 16px 26px;
  }
  .keys button {
    height: 82px;
    text-align: center;
  }
  .keys .rnd {
    font: 500 34px var(--head);
    background: rgba(130, 138, 155, 0.24);
    box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.18);
  }
  .word {
    font-weight: 500;
    font-size: 15.5px;
  }
  .disabled .keys {
    opacity: 0.35;
    pointer-events: none;
  }
</style>
