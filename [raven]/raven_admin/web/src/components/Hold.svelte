<script>
  import { onDestroy } from "svelte";

  let { label, ms = 900, danger = false, disabled = false, ondone, children } = $props();

  let fill;
  let timer;
  let holding = $state(false);

  onDestroy(() => clearTimeout(timer));

  $effect(() => {
    if (disabled && holding) reset();
  });

  function start(e) {
    if (disabled || holding) return;
    if (e.type === "keydown" && e.key !== "Enter" && e.key !== " ") return;
    e.preventDefault();
    holding = true;
    fill.style.transition = `transform ${ms}ms linear`;
    fill.style.transform = "scaleX(1)";
    timer = setTimeout(() => {
      reset();
      ondone?.();
    }, ms);
  }

  function reset() {
    holding = false;
    clearTimeout(timer);
    if (fill) {
      fill.style.transition = "transform 180ms var(--ease)";
      fill.style.transform = "scaleX(0)";
    }
  }

  function stop(e) {
    if (e.type === "keyup" && e.key !== "Enter" && e.key !== " ") return;
    if (holding) reset();
  }
</script>

<button
  type="button"
  class="btn hold"
  class:primary={!danger}
  class:danger
  {disabled}
  onpointerdown={start}
  onpointerup={stop}
  onpointerleave={stop}
  onkeydown={start}
  onkeyup={stop}
>
  <i class="fill" bind:this={fill}></i>
  <span>{#if children}{@render children()}{:else}{label}{/if}</span>
</button>
