<script>
  import SubtleNumber from "./SubtleNumber.svelte";
  import { clock } from "../lib/format.js";
  import { dissolve, rise } from "../lib/motion.js";

  // Seconds that run down: count = { what: "chase" | "curfew", ends }
  let { config, count, shown } = $props();

  let now = $state(performance.now());
  const left = $derived(Math.max(0, Math.ceil((count.ends - now) / 1000)));

  $effect(() => {
    const timer = setInterval(() => (now = performance.now()), 100);
    return () => clearInterval(timer);
  });
</script>

<div class="hud count {count.what}" class:off={!shown} in:rise|global={{ far: -12 }} out:dissolve|global={{ duration: 150 }}>
  <div class="text">
    <b>{config.locale[`${count.what}_title`]}</b>
    <p>{config.locale[`${count.what}_text`]}</p>
  </div>
  <strong><SubtleNumber value={left} format={count.what === "curfew" ? clock : String} even /></strong>
</div>

<style>
  .count {
    display: flex;
    align-items: center;
    gap: calc(16 * var(--u));
    width: calc(300 * var(--u));
    height: calc(76 * var(--u));
    padding: 0 calc(20 * var(--u));
    transition: opacity 150ms var(--ease);
  }
  .curfew {
    width: calc(400 * var(--u));
  }
  .off {
    opacity: 0;
  }
  .text {
    flex: 1;
    min-width: 0;
  }
  b,
  p {
    display: block;
    margin: 0;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
  }
  b {
    font: 600 calc(16.5 * var(--u)) / 1.5 var(--font-head);
  }
  p {
    font-size: calc(14 * var(--u));
    line-height: 1.55;
    color: var(--text-2);
  }
  strong {
    flex: none;
    font: 600 calc(42 * var(--u)) / 1 var(--font-head);
  }
  .curfew strong {
    font-size: calc(33 * var(--u));
    color: var(--warn);
  }
</style>
