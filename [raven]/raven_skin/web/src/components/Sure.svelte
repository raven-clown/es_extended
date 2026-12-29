<script>
  import Icon from "./Icon.svelte";

  // The first click asks, the second one does it. Both texts lie in the same place, so nothing moves
  let { label, ask, icon = null, tone = "", disabled = false, wide = false, onclick } = $props();

  let sure = $state(false);
  let timer;

  function press() {
    clearTimeout(timer);
    if (sure) {
      sure = false;
      return onclick();
    }
    sure = true;
    timer = setTimeout(() => (sure = false), 2600);
  }
  $effect(() => () => clearTimeout(timer));
</script>

<button type="button" title={label ? null : ask} aria-label={label || ask} class="act {tone}" class:sure {disabled} onclick={press} onblur={() => (sure = false)}>
  <span class="first">{#if icon}<Icon name={icon} size={17} />{/if}{#if label}<b class="cut">{label}</b>{/if}</span>
  <span class="second">{#if label || wide}<b class="cut">{ask}</b>{:else}<Icon name="check" size={17} />{/if}</span>
</button>

<style>
  .act {
    display: grid;
    width: 100%;
  }
  span {
    grid-area: 1 / 1;
    display: flex;
    align-items: center;
    justify-content: center;
    gap: calc(8 * var(--u));
    min-width: 0;
    transition:
      opacity var(--dur-fast) var(--ease),
      transform var(--dur) var(--ease);
  }
  b {
    font-weight: 600;
  }
  .second {
    opacity: 0;
    transform: translateY(calc(6 * var(--u)));
  }
  .sure .first {
    opacity: 0;
    transform: translateY(calc(-6 * var(--u)));
  }
  .sure .second {
    opacity: 1;
    transform: none;
  }
  .sure:not(.go) {
    color: #ffb3b3;
    background: linear-gradient(180deg, rgba(var(--red-rgb), 0.12), rgba(var(--red-rgb), 0.3)), #080b12;
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) rgba(var(--red-rgb), 0.7);
  }
</style>
