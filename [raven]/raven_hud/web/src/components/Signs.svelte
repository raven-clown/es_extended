<script>
  import Icon from "./Icon.svelte";

  let { list, size = 17, style = "" } = $props();
</script>

<div class="signs" {style}>
  {#each list as { sign, how } (sign)}
    <span class="sign {how}"><Icon name={sign} {size} /></span>
  {/each}
</div>
