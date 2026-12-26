<script>
  import { onMount } from "svelte";
  import Big from "./components/big/Big.svelte";
  import Call from "./components/hud/Call.svelte";
  import Chat from "./components/hud/Chat.svelte";
  import Hud from "./components/hud/Hud.svelte";
  import Stands from "./components/watch/Stands.svelte";
  import Watch from "./components/watch/Watch.svelte";
  import Window from "./components/window/Window.svelte";
  import { load } from "./lib/arms.svelte.js";
  import { desk, take as board } from "./lib/desk.svelte.js";
  import { app, here, screen, skip, take } from "./lib/store.svelte.js";
  import { fetchNui, inGame, onNuiMessage } from "./lib/nui.js";

  // Built with the first opening and there from then on
  let built = $state(false);
  const big = $derived(app.config ? screen() : "");

  function hear(message) {
    if (message.action === "window") built = true;
    if (!board(message)) take(message);
  }

  onMount(() => {
    const stop = onNuiMessage(hear);
    (async () => {
      const mock = inGame || !import.meta.env.DEV ? null : await import("./lib/mock.js");
      const config = mock ? mock.config : await fetchNui("ready");
      app.look = config.look;
      app.config = config;
      load(config);
      document.documentElement.style.setProperty("--ui-scale", String(Math.max(0.8, Math.min(1.3, Number(config.scale) || 1))));
      mock?.play(hear, skip);
    })();
    return stop;
  });
</script>

{#if app.config}
  {#if here.match}
    <Hud match={here.match} covered={big !== ""} />
    <Big match={here.match} name={big} />
    {#if here.watch}<Watch match={here.match} L={app.config.locale} />{:else if here.stands}<Stands match={here.match} covered={big !== ""} L={app.config.locale} />{:else if app.config.features.chat || app.config.features.reports}<Chat match={here.match} covered={big !== ""} L={app.config.locale} />{/if}
  {/if}
  {#if here.ask && !desk.open}<Call ask={here.ask} L={app.config.locale} />{/if}
  {#if built}<Window />{/if}
{/if}
