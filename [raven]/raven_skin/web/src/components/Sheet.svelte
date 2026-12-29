<script>
  import Icon from "./Icon.svelte";
  import { t } from "../lib/ui.svelte.js";

  // A page that comes over the one before it, inside the same frame
  let { open, title = "", back, children } = $props();
</script>

<div class="sheet" class:open inert={!open}>
  <header><button type="button" onclick={back} aria-label={t("back")}><Icon name="back" /></button><h3 class="cut">{title}</h3></header>
  <div class="body">{@render children()}</div>
</div>

<style>
  .sheet {
    position: absolute;
    inset: 0;
    z-index: 2;
    display: grid;
    grid-template: auto minmax(0, 1fr) / minmax(0, 1fr);
    gap: calc(14 * var(--u));
    padding: calc(16 * var(--u));
    border-radius: inherit;
    background: radial-gradient(calc(300 * var(--u)) calc(180 * var(--u)) at 6% 0, var(--wash), transparent 72%), var(--surface-1);
    opacity: 0;
    visibility: hidden;
    transform: translateX(calc(14 * var(--u)));
    transition:
      opacity var(--dur-fast) var(--ease),
      transform var(--dur) var(--ease),
      visibility 0s var(--dur-fast);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--edge);
  }
  .open {
    opacity: 1;
    visibility: visible;
    transform: none;
    transition:
      opacity var(--dur) var(--ease),
      transform var(--dur) var(--ease),
      visibility 0s;
  }
  header {
    display: flex;
    align-items: center;
    gap: calc(10 * var(--u));
  }
  button {
    display: grid;
    place-items: center;
    width: calc(36 * var(--u));
    height: calc(36 * var(--u));
    padding: 0;
    border: 0;
    border-radius: 50%;
    background: var(--surface-2);
    color: var(--text);
    cursor: pointer;
    transition: box-shadow var(--dur-fast) var(--ease);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--line-strong);
  }
  button:hover {
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.26);
  }
  h3 {
    margin: 0;
    font-family: var(--font-head);
    font-size: calc(18 * var(--u));
    font-weight: 600;
  }
  .body {
    min-height: 0;
  }
</style>
