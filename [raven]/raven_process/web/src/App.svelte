<script>
  import { onMount } from "svelte";
  import Oven from "./components/Oven.svelte";
  import Work from "./components/Work.svelte";
  import { post } from "./lib/nui.js";
  import { listen, ui } from "./lib/state.svelte.js";

  onMount(() => {
    const off = listen();
    post("ready");
    return off;
  });
</script>

{#if ui.work}<Work />{/if}
{#if ui.oven}<Oven />{/if}
