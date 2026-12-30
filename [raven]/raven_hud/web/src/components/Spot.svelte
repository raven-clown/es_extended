<script>
  import Icon from "./Icon.svelte";

  // A round button on the car. Two faces lie on each other, the lit one fades in
  let { x, y, sign, size = 42, lit = false, off = false, name, press } = $props();
</script>

<button class="spot" class:off style="left:calc({x} * var(--u));top:calc({y} * var(--u));--size:{size}" aria-label={name} aria-disabled={off} aria-pressed={lit} onclick={press}>
  <i class="r-disc" class:hole={!off} class:off></i>
  <i class="r-disc top" class:lit></i>
  <Icon name={sign} size={Math.round(size * 0.56)} />
</button>

<style>
  .spot {
    position: absolute;
    display: grid;
    place-items: center;
    width: calc(var(--size) * var(--u));
    height: calc(var(--size) * var(--u));
    padding: 0;
    border: 0;
    border-radius: 50%;
    background: none;
    color: #ffffff;
    cursor: pointer;
    transition: transform var(--r-quick) var(--ease);
  }
  .spot.off {
    color: #9aa1b2;
    cursor: default;
  }
  .spot:active:not(.off) {
    transform: scale(0.94);
  }
  .spot > :global(*) {
    grid-area: 1 / 1;
  }
  .spot > :global(svg) {
    position: relative;
  }
  .top {
    opacity: 0;
    transition: opacity var(--r-dur) var(--ease);
  }
  .top.lit {
    opacity: 1;
  }
  .spot:hover:not(.off) .top:not(.lit) {
    opacity: 0.35;
  }
  .spot:focus-visible {
    outline: calc(2 * var(--u)) solid var(--lit);
    outline-offset: calc(5 * var(--u));
  }
</style>
