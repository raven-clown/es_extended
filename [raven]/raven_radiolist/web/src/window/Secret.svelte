<script>
  // A password. taken is the state of a room that has one: the field stays empty until something is typed, and the cross takes it away
  import Icon from "./Icon.svelte";
  import Swap from "./Swap.svelte";

  let { value = $bindable(""), gone = $bindable(false), taken = false, hint, setup } = $props();
  const texts = $derived(setup.texts);
  let seen = $state(false);
  let field = $state(null);

  export const focus = () => field?.focus({ preventScroll: true });
  export const hide = () => (seen = false);
</script>

<label class="entry">
  <Icon name="key" size={17} />
  <input bind:this={field} type={seen ? "text" : "password"} bind:value oninput={() => (gone = false)} placeholder={gone ? texts.password_gone : taken ? texts.password_keep : hint} aria-label={texts.password} maxlength={setup.window.password.max} spellcheck="false" autocomplete="off" />
  {#if taken && !gone && value === ""}
    <button class="small plain" type="button" aria-label={texts.password_drop} title={texts.password_drop} onclick={() => (gone = true)}><Icon name="x" size={15} /></button>
  {/if}
  <button class="small plain" type="button" aria-label={seen ? texts.password_hide : texts.password_show} onclick={() => (seen = !seen)}><Swap a="eye" b="eye-off" on={seen} size={16} /></button>
</label>
