<script>
  import Icon from "./Icon.svelte";

  let { value = $bindable(1), min = 1, max = 1, disabled = false, maxLabel = "Max" } = $props();

  function clamp(n) {
    n = Math.floor(Number(n));
    if (!Number.isFinite(n)) n = min;
    return Math.min(Math.max(max, min), Math.max(min, n));
  }

  function bump(dir, e) {
    value = clamp(value + dir * (e.shiftKey ? 10 : 1));
  }

  function commit(e) {
    value = clamp(String(e.currentTarget.value).replace(/[^\d]/g, ""));
    e.currentTarget.value = value;
  }
</script>

<div class="stepper" class:disabled>
  <button type="button" disabled={disabled || value <= min} onclick={(e) => bump(-1, e)}><Icon name="minus" size={14} /></button>
  <input inputmode="numeric" {disabled} value={value} onchange={commit} onkeydown={(e) => e.key === "Enter" && commit(e)} />
  <button type="button" disabled={disabled || value >= max} onclick={(e) => bump(1, e)}><Icon name="plus" size={14} /></button>
  <button type="button" class="max" disabled={disabled || value >= max} onclick={() => (value = clamp(max))}>{maxLabel}</button>
</div>
