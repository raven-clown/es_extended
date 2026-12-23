<script>
  import Mark from "./Mark.svelte";
  import { ui } from "../lib/state.svelte.js";

  let { set, center = false, about = true } = $props();
</script>

<div class="head" class:center>
  <span class="ic"><Mark icon={set.icon ?? "gift"} size={21} /></span>
  <span class="names"><b>{ui.title || set.label}</b>{#if about && set.description}<small>{set.description}</small>{/if}</span>
</div>

<style>
  .head {
    display: flex;
    align-items: center;
    gap: calc(13 * var(--u));
    min-width: 0;
  }
  .center {
    flex-direction: column;
    text-align: center;
  }
  .ic {
    width: calc(44 * var(--u));
    height: calc(44 * var(--u));
    flex-shrink: 0;
    display: grid;
    place-items: center;
    border-radius: calc(11 * var(--u));
    background: linear-gradient(rgba(var(--accent-rgb), 0.16), rgba(var(--accent-rgb), 0.16)), #0d1119;
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(var(--accent-rgb), 0.28);
    color: var(--accent);
  }
  .names {
    min-width: 0;
    display: flex;
    flex-direction: column;
    line-height: 1.3;
  }
  b {
    font-family: var(--font-head);
    font-size: calc(26 * var(--u));
    font-weight: 600;
  }
  small {
    font-size: calc(15.5 * var(--u));
    color: var(--text-2);
  }
</style>
