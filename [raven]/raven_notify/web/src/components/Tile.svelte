<script>
  import Icon from "./Icon.svelte";

  // bare leaves out the box around it
  let { icon, bare = false } = $props();

  let bad = $state(null);
</script>

<div class={bare ? "mark" : "tile"}>
  {#if icon?.includes("/") && bad !== icon}
    <img src={icon} alt="" onerror={() => (bad = icon)} />
  {:else}
    <Icon name={icon} />
  {/if}
</div>
