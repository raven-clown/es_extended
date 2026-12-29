<script>
  let { value, min = 0, max = 100, step = 1, label = "", onchange, onend = null } = $props();
  const share = $derived(((value - min) / (max - min)) * 100);
</script>

<input type="range" {min} {max} {step} {value} aria-label={label} style:--p="{share}%" oninput={(e) => onchange(Number(e.currentTarget.value))} onchange={() => onend?.()} />

<style>
  input {
    appearance: none;
    height: 34px;
    cursor: pointer;
  }
  input::-webkit-slider-runnable-track {
    height: 8px;
    border-radius: 4px;
    background: linear-gradient(90deg, var(--accent) var(--p), var(--card2) var(--p));
    box-shadow: inset 0 0 0 1px var(--line);
  }
  input::-webkit-slider-thumb {
    appearance: none;
    width: 28px;
    height: 28px;
    margin-top: -10px;
    border-radius: 50%;
    background: #fff;
    box-shadow: 0 4px 9px -1px rgba(0, 0, 0, 0.45), 0 0 0 0.5px rgba(0, 0, 0, 0.12);
  }
</style>
