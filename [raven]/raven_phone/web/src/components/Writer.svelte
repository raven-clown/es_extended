<script>
  import Icon from "./Icon.svelte";
  import { phone, t } from "../lib/phone.svelte.js";

  // The line a message is written in. onadd opens what can be sent besides text, without it there is no plus
  let { value = $bindable(""), onsend, onadd = null, ontype = null } = $props();
  let box = $state();
  export const focus = () => box?.focus();

  const LINE = 26;
  export function grow() {
    if (!box) return;
    // Thai letters reach over their line, so the height goes by whole lines and one line stays as high as the buttons
    box.style.height = `${LINE}px`;
    requestAnimationFrame(() => box && (box.style.height = `${Math.min(5, Math.max(1, Math.floor(box.scrollHeight / LINE))) * LINE}px`));
  }
  const typed = () => {
    grow();
    ontype?.();
  };
  const keys = (e) => {
    if (e.key !== "Enter" || e.shiftKey || e.isComposing) return;
    e.preventDefault();
    onsend();
  };
</script>

<div class="write">
  {#if onadd}<button class="rnd bar press" onclick={onadd} aria-label={t("add")}><Icon name="plus" size={25} width={2} /></button>{/if}
  <label class="bar"><textarea rows="1" bind:this={box} bind:value oninput={typed} onkeydown={keys} maxlength={phone.cfg.messages.length} placeholder={t("chat_write")}></textarea></label>
  <button class="rnd blue press" onclick={onsend} disabled={!value.trim()} aria-label={t("chat_send")}><Icon name="up" size={24} width={2.4} /></button>
</div>

<style>
  .write {
    display: flex;
    align-items: flex-end;
    gap: 8px;
  }
  .rnd {
    width: 46px;
    height: 46px;
  }
  :global(.themed) .blue {
    background: linear-gradient(180deg, var(--own1), var(--own2));
    box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.35);
  }
  label {
    flex: 1;
    min-width: 0;
    padding: 10px 17px;
    border-radius: 23px;
    cursor: text;
  }
  textarea {
    display: block;
    height: 26px;
    font-size: calc(16px * var(--t));
    line-height: 26px;
  }
</style>
