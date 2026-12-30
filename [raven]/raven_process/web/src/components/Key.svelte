<script>
  import Icon from "./Icon.svelte";

  let { name, size = 30 } = $props();
  const ARROWS = { LEFT: "before", RIGHT: "after", UP: "up", DOWN: "down" };
  const arrow = $derived(ARROWS[name]);
</script>

<i class="r-disc hole key" class:wide={!arrow && name.length > 2} style="--h:{size}">{#if arrow}<Icon name={arrow} size="62%" />{:else}{name}{/if}</i>

<style>
  .key {
    width: calc(var(--h) * var(--k));
    height: calc(var(--h) * var(--k));
    font-style: normal;
    font-weight: 600;
    font-size: calc(14 * var(--k));
  }
  .wide {
    width: auto;
    padding: 0 calc(11 * var(--k));
    border-radius: 999px;
  }
</style>
