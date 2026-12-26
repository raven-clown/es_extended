<script>
  import Icon from "../Icon.svelte";

  // text is what stands between both buttons, with onedit it can be typed as well
  let { text, less, more, onless, onmore, onedit, label = "", width = 96 } = $props();
</script>

<span class="stepper">
  <button type="button" disabled={!less} onclick={onless} aria-label="{label} -"><Icon name="minus" size={15} width={2.2} /></button>
  {#if onedit}<input style="--w:{width}" value={text} maxlength="5" aria-label={label} onfocus={(e) => e.target.select()} onblur={(e) => (onedit(e.target.value), (e.target.value = text))} onkeydown={(e) => e.key === "Enter" && e.target.blur()} />{:else}<b style="--w:{width}">{text}</b>{/if}
  <button type="button" disabled={!more} onclick={onmore} aria-label="{label} +"><Icon name="plus" size={15} width={2.2} /></button>
</span>

<style>
  .stepper {
    display: inline-flex;
    flex: none;
    align-items: center;
  }
  button {
    display: grid;
    place-items: center;
    width: calc(30 * var(--u));
    height: calc(30 * var(--u));
    padding: 0;
    border: 0;
    border-radius: calc(7 * var(--u));
    background: rgba(255, 255, 255, 0.075);
    color: var(--text);
    cursor: pointer;
    transition: background-color var(--dur-fast) var(--ease), opacity var(--dur-fast) var(--ease);
  }
  button:hover:not(:disabled) {
    background-color: rgba(255, 255, 255, 0.14);
  }
  button:disabled {
    opacity: 0.35;
    cursor: default;
  }
  input {
    height: calc(30 * var(--u));
    margin: 0 calc(6 * var(--u));
    padding: 0;
    border: 0;
    border-radius: calc(7 * var(--u));
    outline: none;
    background: rgba(0, 0, 0, 0.24);
    color: var(--text);
  }
  input:focus {
    box-shadow: 0 0 0 1px var(--accent);
  }
  b,
  input {
    width: calc(var(--w) * var(--u));
    text-align: center;
    font: 600 calc(16 * var(--u)) / 1.5 var(--font-head);
    white-space: nowrap;
  }
</style>
