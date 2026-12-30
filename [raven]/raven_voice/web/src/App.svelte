<script>
  import { onMount } from "svelte";
  import Plate from "./Plate.svelte";
  import { click } from "./lib/click.js";
  import { mockSetup } from "./lib/mock.js";
  import { fetchNui, inGame, onNuiMessage } from "./lib/nui.js";

  let setup = $state.raw(null);
  let now = $state({});

  function take(message) {
    if (message.action === "set") {
      const { action, ...changes } = message;
      Object.assign(now, changes);
    } else if (message.action === "click" && setup) {
      click(message.on ? setup.clicks?.on : setup.clicks?.off, message.volume);
    }
  }

  onMount(() => {
    const stop = onNuiMessage(take);
    (inGame ? fetchNui("ready") : mockSetup()).then((given) => {
      if (!given) return;
      now = { ...given.now, ...now };
      setup = given;
    });
    return stop;
  });
</script>

{#if setup}
  <Plate plate={setup.plate} texts={setup.texts} {now} />
{/if}
