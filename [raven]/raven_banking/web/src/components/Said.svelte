<script>
  import Icon from "./Icon.svelte";

  let { line } = $props();
</script>

<p class:bad={line?.bad} class:waits={line?.waits} class:in={line} role="status">{#if line}<Icon name={line.bad ? "alert" : line.waits ? "history" : "check"} size={16} /><span>{line.text}</span>{/if}</p>

<style>
  p {
    display: flex;
    gap: calc(8 * var(--u));
    margin: 0;
    font-size: calc(13 * var(--u));
    line-height: 1.5;
    color: var(--money);
    opacity: 0;
    transition: opacity var(--dur) var(--ease);
  }
  p :global(svg) {
    margin-top: calc(2 * var(--u));
  }
  p.in {
    opacity: 1;
  }
  p.waits {
    color: var(--text-2);
  }
  p.bad {
    color: #ff9c9c;
  }
  @media (prefers-reduced-motion: reduce) {
    p {
      transition: none;
    }
  }
</style>
