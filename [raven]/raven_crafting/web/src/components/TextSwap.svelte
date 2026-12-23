<script>
  import { tick, untrack } from "svelte";
  import { reduced, cssMs } from "../lib/motion.js";

  let { value, still = null, children, class: cls = "" } = $props();

  let el;
  let shown = $state(untrack(() => value));
  let target = untrack(() => value);
  let timer = 0;
  let about = untrack(() => still);

  const same = (a, b) => typeof a === "string" && typeof b === "string" && a.replace(/\d+/g, "0") === b.replace(/\d+/g, "0");

  function swap(next, moved) {
    if (next === target) return;
    target = next;
    clearTimeout(timer);
    if (!el || moved || reduced() || same(next, shown)) {
      el?.classList.remove("is-exit");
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
    const moved = still !== about;
    about = still;
    untrack(() => swap(next, moved));
  });

  $effect(() => () => clearTimeout(timer));
</script>

<span class="t-text-swap {cls}" bind:this={el}>{@render children(shown)}</span>
