<script>
  import { tick, untrack } from "svelte";
  import { reduced, cssMs } from "../lib/motion.js";

  let { value, children, class: cls = "" } = $props();

  let el;
  let shown = $state(untrack(() => value));
  let target = untrack(() => value);
  let timer = 0;

  function swap(next) {
    if (next === target) return;
    target = next;
    clearTimeout(timer);
    if (!el || reduced()) {
      shown = next;
      return;
    }
    el.classList.remove("is-enter-start");
    el.classList.add("is-exit");
    timer = setTimeout(async () => {
      shown = target;
      await tick();
      if (!el) return;
      el.classList.remove("is-exit");
      el.classList.add("is-enter-start");
      void el.offsetWidth;
      el.classList.remove("is-enter-start");
    }, cssMs("--text-swap-dur", 150));
  }

  $effect(() => {
    const next = value;
    untrack(() => swap(next));
  });

  $effect(() => () => clearTimeout(timer));
</script>

<span class="t-text-swap {cls}" bind:this={el}>{@render children(shown)}</span>
