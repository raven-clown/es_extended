<script>
  import SubtleNumber from "./SubtleNumber.svelte";

  let { tpl = "", value = 0, format = (n) => String(n) } = $props();

  const parts = $derived(String(tpl ?? "").split(/%[sd]/));
</script>

{parts[0]}<SubtleNumber {value} {format} />{parts.slice(1).join("")}
