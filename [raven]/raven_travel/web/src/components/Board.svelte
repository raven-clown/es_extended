<script>
  import Close from "./Close.svelte";
  import Icon from "./Icon.svelte";
  import Tabs from "./Tabs.svelte";
  import Zone from "./Zone.svelte";
  import { dissolve } from "../lib/motion.js";
  import { visible } from "../lib/rules.js";
  import { states, t, ui } from "../lib/ui.svelte.js";

  let { close } = $props();

  let picked = $state("");

  const zones = $derived(visible(ui.zones, states));
  const at = $derived(Math.max(0, zones.findIndex((zone) => zone.name === picked)));
</script>

<section class="r-win r-lit" class:single={zones.length < 2}>
  <header>
    <i class="r-disc" style="--size:40"><Icon name="pin" size={21} /></i>
    <div class="r-head">
      <div class="words">
        <h2><span class="r-blue">{t("title")}</span> {t("title_accent")}</h2>
        <p>{t("about")}</p>
      </div>
    </div>
    <Close {close} />
  </header>

  <nav>
    {#if zones.length > 1}<Tabs items={zones} value={zones[at].name} onchange={(name) => (picked = name)} label={t("title_accent")} />{/if}
  </nav>

  <div class="pages">
    {#each zones as zone, i (zone.name)}
      <div class="page" class:on={i === at} style="--from:{Math.sign(i - at)}" inert={i !== at}><Zone cards={zone.list} /></div>
    {:else}
      <p class="empty"><i class="r-disc off" style="--size:46"><Icon name="pin" size={24} /></i>{t("empty")}</p>
    {/each}
  </div>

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
    width: calc(640 * var(--u));
    height: calc(612 * var(--u));
  }
  header {
    display: flex;
    align-items: center;
    gap: calc(16 * var(--u));
    height: calc(76 * var(--u));
    padding: 0 calc(20 * var(--u)) 0 calc(22 * var(--u));
    border-radius: calc(20 * var(--u)) calc(20 * var(--u)) 0 0;
    background: rgba(5, 7, 12, 0.62);
    box-shadow: 0 calc(1 * var(--u)) 0 rgba(255, 255, 255, 0.07);
  }
  .r-head {
    flex: 1;
  }
  .words {
    min-width: 0;
  }
  nav {
    display: flex;
    align-items: center;
    justify-content: center;
    height: calc(66 * var(--u));
    padding: 0 calc(22 * var(--u));
  }
  .single {
    height: calc(566 * var(--u));
  }
  .single nav {
    height: calc(20 * var(--u));
  }
  .pages {
    position: relative;
    flex: 1;
    min-height: 0;
    overflow: hidden;
    border-radius: 0 0 calc(20 * var(--u)) calc(20 * var(--u));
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
  p {
    margin: 0;
  }
  .empty {
    display: grid;
    place-content: center;
    justify-items: center;
    gap: calc(16 * var(--u));
    height: 80%;
    font-size: calc(15 * var(--u));
    color: var(--text-2);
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
