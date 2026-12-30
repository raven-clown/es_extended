<script>
  // The round picture of somebody: a given one, a file, or the first letter of the name
  import Emblem from "./Emblem.svelte";
  import { initial } from "./state.js";

  let { picture = 0, name = "", size = 28, talking = false } = $props();
  let broken = $state(null);
  const url = $derived(typeof picture === "string" && picture !== broken ? picture : null);
</script>

<span class="face" class:heard={talking} style:--size={size}>
  <span class="face-in">
    {#if url}
      <img src={url} alt="" draggable="false" onerror={() => (broken = url)} />
    {:else if typeof picture === "number" && picture > 0}
      <Emblem number={picture} />
    {:else}
      <b>{initial(name)}</b>
    {/if}
  </span>
</span>
