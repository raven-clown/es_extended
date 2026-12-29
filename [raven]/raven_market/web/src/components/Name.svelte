<script>
  import Close from "./Close.svelte";
  import { second, ui } from "../lib/ui.svelte.js";

  let { close } = $props();

  const other = $derived(second(ui.screen));
</script>

<div>
  <h1 class="r-name"><span>{ui.title}</span>{#if other}<span>{other}</span>{/if}</h1>
  <Close {close} />
</div>

<style>
  div {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: calc(20 * var(--u));
    min-width: 0;
    height: calc(38 * var(--u));
    margin-bottom: calc(12 * var(--u));
    padding-left: calc(6 * var(--u));
  }
</style>
