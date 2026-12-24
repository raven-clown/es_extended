<script>
  let { on = false, locked = false, label = "", onchange } = $props();
</script>

<button type="button" class="switch" class:on class:locked role="switch" aria-checked={on ? "true" : "false"} aria-label={label} disabled={locked} onclick={() => onchange?.(!on)}></button>
