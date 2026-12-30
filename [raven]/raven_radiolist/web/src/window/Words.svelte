<script>
  // A line that gets other words: the old one goes up and out while the new one comes, in the same place
  let { text } = $props();

  let now = $state("");
  let old = $state(null);
  let turn = $state(0);

  $effect.pre(() => {
    if (text === now) return;
    if (now !== "") {
      old = now;
      turn += 1;
    }
    now = text;
  });
</script>

<span class="words-swap">
  {#key turn}
    {#if old !== null}<span class="words-old" aria-hidden="true" onanimationend={() => (old = null)}>{old}</span>{/if}
    <span class="words-now" class:fresh={turn > 0}>{now}</span>
  {/key}
</span>
