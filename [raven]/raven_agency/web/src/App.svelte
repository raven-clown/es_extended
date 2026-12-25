<script>
  import { onMount } from "svelte";
  import Invite from "./components/Invite.svelte";
  import Window from "./components/Window.svelte";
  import { news, open, shut } from "./lib/agency.svelte.js";
  import { fetchNui, inGame, onNuiMessage } from "./lib/nui.js";

  let config = $state.raw(null);
  let invite = $state.raw(null);
  // Built with the first opening and there from then on
  let built = $state(false);
  let early = [];

  function take(message) {
    if (!config) {
      early.push(message);
      return;
    }
    const { action, value } = message;
    if (action === "open") {
      built = true;
      open(value, config);
    } else if (action === "close") shut();
    else if (action === "news") news(value, config);
    else if (action === "invite") invite = value || null;
  }

  onMount(() => {
    const stop = onNuiMessage(take);
    (async () => {
      const mock = inGame ? null : await import("./lib/mock.js");
      config = mock ? mock.config : await fetchNui("ready");
      if (!config) return;
      mock?.play(take);
      for (const message of early) take(message);
      early = [];
    })();
    return stop;
  });
</script>

{#if config}
  {#if built}<Window {config} />{/if}
  <Invite {config} {invite} />
{/if}
