<script>
  import Cap from "../Cap.svelte";

  let { view, note } = $props();
</script>

<div class="line center">
  <Cap key={note.keys[0]} down={view.held.length > 0} />
  <div class="digits">
    {#each view.target as digit, i (i)}
      {@const done = i < view.at || view.reason === "won"}
      <div class="digit" class:done class:now={i === view.at && !done} class:bad={i === view.at && view.mark === "miss"}>
        <span>{digit}</span>
        <b>{done ? digit : i === view.at ? view.digit : ""}</b>
      </div>
    {/each}
  </div>
</div>
