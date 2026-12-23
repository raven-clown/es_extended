<script>
  import Icon from "./Icon.svelte";

  let { icon = "box", size = 14 } = $props();

  const picture = $derived(/[/.:]/.test(icon));
</script>

{#if picture}
  <img src={icon} alt="" style="width:calc({size} * var(--u));height:calc({size} * var(--u))" />
{:else}
  <Icon name={icon} {size} />
{/if}

<style>
  img {
    display: block;
    flex-shrink: 0;
    object-fit: contain;
  }
</style>
