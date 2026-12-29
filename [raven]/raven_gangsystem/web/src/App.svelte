<script>
  import { onMount } from "svelte";
  import Banner from "./components/Banner.svelte";
  import Icon from "./components/Icon.svelte";
  import Invitation from "./components/Invitation.svelte";
  import Stay from "./components/Stay.svelte";
  import Tabs from "./components/Tabs.svelte";
  import Dialogs from "./dialogs/Dialogs.svelte";
  import Board from "./pages/Board.svelte";
  import Council from "./pages/Council.svelte";
  import Mine from "./pages/Mine.svelte";
  import Ranking from "./pages/Ranking.svelte";
  import Stories from "./pages/Stories.svelte";
  import { app } from "./lib/store.svelte.js";
  import { fade, pop, rise } from "./lib/motion.js";
  import { inGame, onGame, send } from "./lib/nui.js";

  const t = $derived(app.t);
  const pages = $derived(app.pages.map((id) => ({ id, label: t[`page_${id}`] })));

  const HEAR = {
    open: (m) => app.open(m),
    close: () => app.close(),
    logout: () => app.logout(),
    changed: (m) => app.changed(m),
    office: (m) => app.officeChanged(m),
    board: (m) => app.boardChanged(m),
    mine: (m) => app.mine(m),
    story: (m) => app.storyChanged(m),
    cars: () => app.carsChanged(),
    vault: () => app.vaultChanged(),
    welfare: () => app.welfareChanged(),
    rank: () => app.rankChanged(),
    away: (m) => (app.away = m.parts || {}),
    config: (m) => app.reconfigure(m),
    banner: (m) => app.showBanner(m),
    invite: (m) => (app.invite = m.gang ? m : null),
  };

  onMount(() => {
    const stop = onGame((message) => HEAR[message.action]?.(message));
    const boot = async () => {
      if (!inGame) await import("./lib/mock.js").then((mock) => mock.start());
      app.boot(await send("ready"));
    };
    boot();
    return stop;
  });

  function key(event) {
    if (event.key !== "Escape" || !app.shown) return;
    event.preventDefault();
    if (app.dialog) app.back();
    else app.close(true);
  }
</script>

<svelte:window onkeydown={key} />

{#if app.shown}
  <div class="stage" transition:fade={{ duration: 150 }}>
    <i class="r-shards"></i>
    <div class="window r-win r-lit" role="dialog" in:pop>
      <div class="inside">
        <header class="top">
          <div class="pages">
            <span class="r-disc"><Icon name="guard" /></span>
            {#if pages.length > 1}
              <Tabs items={pages} value={app.page} onchange={(id) => app.go(id)} look="nav" />
            {:else}
              <h1 class="r-shine">{pages[0]?.label}</h1>
            {/if}
          </div>
          <button type="button" class="r-pill close" aria-label={t.close} onclick={() => app.close(true)}><b>ESC</b><Icon name="x" /></button>
        </header>
        <div class="body">
          <Stay ids={app.pages} at={app.page}>
            {#snippet page(id, shown)}
              <div class="page">
                {#if id === "board"}
                  <Board />
                {:else if id === "rank"}
                  <Ranking {shown} />
                {:else if id === "story"}
                  <Stories {shown} />
                {:else if id === "council"}
                  <Council {shown} />
                {:else}
                  <Mine {shown} />
                {/if}
              </div>
            {/snippet}
          </Stay>
        </div>
        <Dialogs />
        {#if app.toast}
          {#key app.toast.id}
            <div class="toast" role="alert" in:rise out:fade>{app.toast.text}</div>
          {/key}
        {/if}
      </div>
    </div>
  </div>
{/if}

<Banner />

{#if app.invite}
  <Invitation />
{/if}
