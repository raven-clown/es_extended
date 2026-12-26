<script>
  import Sign from "./Sign.svelte";

  let { value = $bindable(""), hint = "" } = $props();

  let input;
</script>

<label class="field">
  <Sign name="search" size={18} />
  <input bind:this={input} bind:value placeholder={hint} aria-label={hint} maxlength="40" spellcheck="false" autocomplete="off" />
  <button type="button" class:on={value} tabindex={value ? 0 : -1} onclick={() => ((value = ""), input.focus())} aria-label="x"><Sign name="x" size={15} /></button>
</label>

<style>
  label {
    position: relative;
    display: flex;
    align-items: center;
    gap: calc(12 * var(--u));
    height: calc(46 * var(--u));
    padding: 0 calc(8 * var(--u)) 0 calc(17 * var(--u));
    color: var(--muted);
    cursor: text;
  }
  input {
    flex: 1;
    min-width: 0;
    height: 100%;
    padding: 0;
    border: 0;
    outline: none;
    background: none;
    color: var(--text);
    font: 500 calc(15.5 * var(--u)) / 1.5 var(--font-body);
  }
  input::placeholder {
    color: var(--muted);
  }
  button {
    display: grid;
    place-items: center;
    width: calc(32 * var(--u));
    height: calc(32 * var(--u));
    border: 0;
    border-radius: calc(6 * var(--u));
    background: none;
    color: var(--text-2);
    cursor: pointer;
    opacity: 0;
    visibility: hidden;
    transition: opacity var(--dur-fast) var(--ease), visibility 0s 150ms;
  }
  button.on {
    opacity: 1;
    visibility: visible;
    transition-delay: 0s;
  }
</style>
