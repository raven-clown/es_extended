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
    border-radius: 50%;
    background: var(--surface-2);
    color: var(--text);
    cursor: pointer;
    transition: color var(--dur-fast) var(--ease), opacity var(--dur-fast) var(--ease);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--line-strong);
  }
  button:hover:not(:disabled) {
    color: #ffffff;
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--accent);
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
    border-radius: 999px;
    outline: none;
    background: rgba(3, 5, 9, 0.6);
    color: var(--text);
  }
  input:focus {
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--accent);
  }
  b,
  input {
    width: calc(var(--w) * var(--u));
    text-align: center;
    font: 600 calc(16 * var(--u)) / 1.5 var(--font-head);
    white-space: nowrap;
  }
</style>
