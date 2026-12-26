<script>
  import Icon from "../Icon.svelte";

  // text is what stands between both buttons
  let { text, less, more, onless, onmore, label = "", width = 96 } = $props();
</script>

<span class="stepper">
  <button type="button" disabled={!less} onclick={onless} aria-label="{label} -"><Icon name="minus" size={15} width={2.2} /></button>
  <b style="--w:{width}">{text}</b>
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
  b {
    width: calc(var(--w) * var(--u));
    text-align: center;
    font: 600 calc(16 * var(--u)) / 1.5 var(--font-head);
    white-space: nowrap;
  }
</style>
