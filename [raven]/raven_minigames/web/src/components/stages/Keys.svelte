<script>
  import Cap from "../Cap.svelte";

  let { view } = $props();

  const stateOf = (i) => (i < view.at || view.reason === "won" ? "good" : i === view.at && view.mark === "miss" ? "bad" : "");
</script>

<div class="row">
  {#each view.row as key, i (i)}
    <Cap {key} state={stateOf(i)} now={i === view.at && view.mark !== "miss"} />
  {/each}
</div>
