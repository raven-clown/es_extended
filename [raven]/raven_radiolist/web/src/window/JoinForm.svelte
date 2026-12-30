<script>
  import Dial from "./Dial.svelte";
  import Icon from "./Icon.svelte";
  import Secret from "./Secret.svelte";
  import { read } from "./frequency.js";

  let { setup, busy, onsave, onback } = $props();
  const texts = $derived(setup.texts);
  let frequency = $state("");
  let password = $state("");
  let dial = $state(null);
  let secret = $state(null);
  const good = $derived(read(frequency, 0, Infinity) !== null);

  export function fresh(text = "") {
    frequency = text;
    password = "";
    secret?.hide();
  }
  export const focus = () => (frequency && secret ? secret.focus() : dial?.focus());
  export function wrong() {
    password = "";
    secret?.focus();
  }

  function save(event) {
    event.preventDefault();
    if (good && !busy) onsave({ frequency, password: password || false });
  }
</script>

<form class="form" onsubmit={save}>
  <h4>{texts.frequency}</h4>
  <Dial bind:this={dial} bind:value={frequency} {setup} label={texts.frequency} />
  {#if setup.window.features.password}
    <h4>{texts.password}</h4>
    <Secret bind:this={secret} bind:value={password} hint={texts.password_if_any} {setup} />
  {/if}
  <div class="ends">
    <button class="r-pill back" type="button" onclick={onback}>{texts.back}</button>
    <button class="r-go does" type="submit" disabled={!good || busy}><Icon name="enter" size={18} />{texts.enter}</button>
  </div>
</form>
