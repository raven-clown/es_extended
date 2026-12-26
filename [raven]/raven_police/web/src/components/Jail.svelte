<script>
  import SubtleNumber from "./SubtleNumber.svelte";
  import { brief } from "../lib/charge.js";
  import { clock } from "../lib/format.js";
  import { dissolve, rise } from "../lib/motion.js";

  // The own time in jail. The server counts, this goes along with it
  let { config, jail, shown } = $props();

  let now = $state(performance.now());
  const left = $derived(Math.max(0, Math.ceil((jail.ends - now) / 1000)));
  const text = $derived(brief(jail.charges, config.charges, config.locale));

  $effect(() => {
    const timer = setInterval(() => (now = performance.now()), 1000);
    return () => clearInterval(timer);
  });

  $effect(() => {
    void jail;
    now = performance.now();
  });
</script>

<div class="hud jail" class:off={!shown} in:rise={{ far: -12 }} out:dissolve={{ duration: 150 }}>
  <div class="text">
    <b>{jail.place}</b>
    <p>{text || config.locale.in_jail}</p>
  </div>
  <strong><SubtleNumber value={left} format={clock} even /></strong>
  <i style="transform:scaleX({Math.min(1, left / Math.max(1, jail.total))})"></i>
</div>

<style>
  .jail {
    position: absolute;
    left: calc(50% - 165 * var(--u));
    top: calc(28 * var(--u));
    display: flex;
    align-items: center;
    gap: calc(16 * var(--u));
    width: calc(330 * var(--u));
    height: calc(76 * var(--u));
    padding: 0 calc(20 * var(--u));
    overflow: hidden;
    transition: opacity 150ms var(--ease);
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
    font: 600 calc(33 * var(--u)) / 1 var(--font-head);
  }
  i {
    position: absolute;
    left: 0;
    right: 0;
    bottom: 0;
    height: calc(3 * var(--u));
    background: var(--accent);
    transform-origin: left;
    transition: transform 1s linear;
  }
</style>
