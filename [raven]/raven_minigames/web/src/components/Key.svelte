<script>
  import At from "./At.svelte";
  import Cap from "./Cap.svelte";

  let { x, y, ...cap } = $props();
</script>

<At {x} {y}><Cap {...cap} /></At>
