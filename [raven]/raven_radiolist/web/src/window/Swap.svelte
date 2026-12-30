<script>
  // transitions.dev, icon swap: a while it is off, b while it is on
  import Icon from "./Icon.svelte";
  let { a, b, on, size = 18 } = $props();
</script>

<span class="t-icon-swap" data-state={on ? "b" : "a"}>
  <span class="t-icon" data-icon="a"><Icon name={a} {size} /></span>
  <span class="t-icon" data-icon="b"><Icon name={b} {size} /></span>
</span>
