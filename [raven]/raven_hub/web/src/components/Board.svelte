<script>
  import Banners from "./Banners.svelte";
  import Buttons from "./Buttons.svelte";
  import Close from "./Close.svelte";
  import Events from "./Events.svelte";
  import Icon from "./Icon.svelte";
  import News from "./News.svelte";
  import Profile from "./Profile.svelte";
  import Report from "./Report.svelte";
  import Settings from "./Settings.svelte";
  import Tabs from "./Tabs.svelte";
  import { dissolve } from "../lib/motion.js";
  import { overview, pages, t, turn, ui } from "../lib/ui.svelte.js";

  let { close } = $props();

  const all = $derived(pages());
  const has = $derived(overview());
  const at = $derived(all.indexOf(ui.at));
  const categories = $derived(new Map(ui.parts.categories.map((page) => [page.name, page])));
  const tabs = $derived(all.filter((name) => name === "home" || categories.has(name)).map((name) => ({ name, label: name === "home" ? t("overview") : categories.get(name).label })));
</script>

<section class="r-win r-lit" class:low={!has.events}>
  <header>
    <div class="r-pill name">
      <i class="r-disc" style="--size:34"><Icon name="grid" size={18} /></i>
      <div class="r-head">
        <div class="words">
          <h2><span class="r-blue">{t("title")}</span> {t("title_accent")}</h2>
          <p>{t("about")}</p>
        </div>
      </div>
    </div>
    <div class="tabs">
      {#if tabs.length > 1}<Tabs items={tabs} value={ui.at} onchange={turn} label={t("title_accent")} />{/if}
    </div>
    <Close {close} />
  </header>

  <div class="r-well pages">
    {#each all as name, i (name)}
      <div class="page" class:on={i === at} style="--from:{Math.sign(i - at)}" inert={i !== at}>
        {#if name === "home"}
          <div class="home" class:one={!has.side || !has.banners}>
            {#if has.side}<Profile wide={!has.banners} />{/if}
            {#if has.banners}<Banners on={i === at} />{/if}
          </div>
        {:else if name === "news"}
          <News />
        {:else if name === "report"}
          <Report />
        {:else if name === "settings"}
          <Settings />
        {:else}
          <Buttons list={categories.get(name)?.buttons ?? []} />
        {/if}
      </div>
    {:else}
      <p class="none"><i class="r-disc off" style="--size:46"><Icon name="grid" size={24} /></i>{t("no_buttons")}</p>
    {/each}
  </div>

  {#if has.events}<Events />{/if}

  {#if ui.word}
    {#key ui.word}
      <p class="word" role="status" in:dissolve={{ duration: 200 }} out:dissolve={{ duration: 150 }}><span>{ui.word.text}</span></p>
    {/key}
  {/if}
</section>

<style>
  section {
    display: flex;
    flex-direction: column;
    width: calc(1080 * var(--u));
    height: calc(714 * var(--u));
    padding: 0 calc(24 * var(--u));
  }
  .low {
    height: calc(500 * var(--u));
  }
  header {
    display: flex;
    flex: none;
    align-items: center;
    gap: calc(18 * var(--u));
    height: calc(84 * var(--u));
  }
  .name {
    flex: none;
    justify-content: flex-start;
    gap: calc(14 * var(--u));
    max-width: calc(300 * var(--u));
    height: calc(50 * var(--u));
    padding: 0 calc(24 * var(--u)) 0 calc(9 * var(--u));
  }
  .name :global(h2),
  .name :global(p) {
    line-height: 1.32;
  }
  .words {
    min-width: 0;
  }
  .tabs {
    display: flex;
    flex: 1;
    justify-content: flex-end;
    min-width: 0;
  }
  .pages {
    position: relative;
    flex: none;
    overflow: hidden;
    height: calc(388 * var(--u));
    border-radius: calc(22 * var(--u));
  }
  .page {
    position: absolute;
    inset: 0;
    opacity: 0;
    transform: translateX(calc(var(--from) * 14 * var(--u)));
    pointer-events: none;
    transition:
      opacity var(--dur) var(--ease),
      transform var(--dur) var(--ease);
  }
  .page.on {
    opacity: 1;
    transform: none;
    pointer-events: auto;
  }
  .home {
    display: grid;
    grid-template-columns: calc(312 * var(--u)) minmax(0, 1fr);
    gap: calc(12 * var(--u));
    height: 100%;
    padding: calc(12 * var(--u));
  }
  .home.one {
    grid-template-columns: minmax(0, 1fr);
  }
  .word {
    position: absolute;
    right: 0;
    bottom: calc(-26 * var(--u));
    left: 0;
    display: grid;
    justify-items: center;
    pointer-events: none;
  }
  .word span {
    max-width: calc(560 * var(--u));
    padding: calc(9 * var(--u)) calc(22 * var(--u));
    border-radius: calc(22 * var(--u));
    background: linear-gradient(rgba(var(--red-rgb), 0.2), rgba(var(--red-rgb), 0.32)), #080b12;
    box-shadow:
      inset 0 0 0 calc(1.5 * var(--u)) rgba(var(--red-rgb), 0.85),
      0 0 0 calc(4 * var(--u)) rgba(5, 7, 12, 0.7);
    font-size: calc(14.5 * var(--u));
    line-height: 1.5;
    text-align: center;
  }
</style>
