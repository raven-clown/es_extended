<script>
  import Icon from "./Icon.svelte";
  import { digits } from "../lib/motion.js";

  let { value = $bindable(1), min = 1, max = 1000, step = 1, wide = false } = $props();

  const shown = $derived(Number(value || 0).toLocaleString("en-US"));

  function clamp(n) {
    n = Math.floor(Number(n));
    if (!Number.isFinite(n)) n = min;
    return Math.min(max, Math.max(min, n));
  }

  function bump(dir, e) {
    const mult = e.shiftKey ? 10 : 1;
    value = clamp(value + dir * step * mult);
  }

  function commit(e) {
    value = clamp(String(e.currentTarget.value).replace(/[^\d]/g, ""));
    e.currentTarget.value = value;
  }
</script>

<div class="stepper" class:wide>
  <button type="button" disabled={value <= min} onclick={(e) => bump(-1, e)}><Icon name="minus" size={12} /></button>
  <span class="sval">
    <span class="t-digit-group" aria-hidden="true" use:digits={shown}></span>
    <input inputmode="numeric" value={value} onchange={commit} onkeydown={(e) => e.key === "Enter" && commit(e)} />
  </span>
  <button type="button" disabled={value >= max} onclick={(e) => bump(1, e)}><Icon name="plus" size={12} /></button>
</div>
