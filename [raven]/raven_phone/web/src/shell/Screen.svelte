<script>
  import { drag } from "../lib/drag.js";
  import { drop, fade, lift } from "../lib/motion.js";
  import { goHome, isDark, phone, t, wallUrl } from "../lib/phone.svelte.js";
  import { onScreen, onTop } from "../lib/calls.svelte.js";
  import { answer, share } from "../lib/share.svelte.js";
  import Got from "../components/share/Got.svelte";
  import Banner from "./Banner.svelte";
  import Call from "./Call.svelte";
  import Code from "./Code.svelte";
  import Control from "./Control.svelte";
  import Home from "./Home.svelte";
  import Lock from "./Lock.svelte";
  import Notices from "./Notices.svelte";
  import Ring from "./Ring.svelte";
  import Status from "./Status.svelte";
  import Window from "./Window.svelte";

  const inApp = $derived(!phone.locked && phone.app && !phone.panel && !phone.ring && !onScreen());
  const ink = $derived(inApp && !isDark() && !["weather", "camera"].includes(phone.app) && !phone.over[phone.app] ? "#14171f" : "#fff");

  function bar(by, { moved }) {
    if (moved && by.y > -20) return;
    if (phone.panel) phone.panel = null;
    else goHome();
  }
</script>

<div class="under" class:back={phone.app}>
  <img class="wall" src={wallUrl(phone.settings?.home)} alt="" />
  <Home />
</div>

{#each phone.opened as id (id)}
  <Window {id} active={phone.app === id} />
{/each}

{#if phone.locked}
  <div class="layer" out:lift={{}}><Lock /></div>
{/if}
{#if share.offer && !phone.locked && !phone.ring}<div class="layer top" out:fade={{}}><Got card={share.offer.card} title={t(`share_gives_${share.offer.card.what}`, share.offer.name)} no={t("share_no_thanks")} onno={() => answer(false)} onyes={() => answer(true)} onclose={() => answer(false)} /></div>{/if}
{#if phone.code}<div class="layer top" transition:fade={{}}><Code /></div>{/if}
{#if phone.panel === "control"}<div class="layer top" transition:fade={{}}><Control /></div>{/if}
{#if phone.panel === "notices"}<div class="layer top" transition:fade={{}}><Notices /></div>{/if}
{#if onScreen()}<div class="layer call" transition:fade={{}}><Call /></div>{/if}
{#if phone.ring}<div class="layer ring" transition:fade={{}}><Ring /></div>{/if}

<Status {ink} />
{#if phone.banner && !phone.ring && (phone.shown || !onScreen())}{#key phone.banner.id}<div class="banner" class:low={onTop()} transition:drop={{}}><Banner notice={phone.banner} /></div>{/key}{/if}
{#if phone.toast}{#key phone.toast.id}<div class="toast gd" class:bad={phone.toast.bad} class:low={onTop()} transition:drop={{}} role="status">{phone.toast.text}</div>{/key}{/if}

{#if !phone.locked && !phone.ring && !phone.code && !onScreen() && (phone.app || phone.panel)}
  <div class="grab" use:drag={{ end: bar }}><i style:background={phone.panel ? "#fff" : ink}></i></div>
{/if}

<style>
  .under,
  .layer {
    position: absolute;
    inset: 0;
  }
  .under {
    transition: transform var(--d-app) var(--ease);
  }
  .under.back {
    transform: scale(0.95);
  }
  .wall {
    position: absolute;
    inset: 0;
    width: 100%;
    height: 100%;
    object-fit: cover;
  }
  .layer {
    z-index: 20;
  }
  .layer.top {
    z-index: 30;
  }
  .layer.call {
    z-index: 38;
  }
  .layer.ring {
    z-index: 40;
  }
  .banner {
    position: absolute;
    left: 12px;
    right: 12px;
    top: 58px;
    z-index: 60;
  }
  .toast {
    position: absolute;
    left: 50%;
    top: 60px;
    z-index: 70;
    width: max-content;
    max-width: 376px;
    margin-left: -188px;
    padding: 12px 20px;
    border-radius: 22px;
    text-align: center;
    font-weight: 500;
    font-size: 15.5px;
    background: rgba(18, 20, 27, 0.92);
    left: 0;
    right: 0;
    margin: 0 auto;
    pointer-events: none;
  }
  .toast.bad {
    box-shadow: inset 0 0 0 1.5px rgba(255, 93, 93, 0.65), 0 14px 30px -10px rgba(0, 0, 0, 0.6);
  }
  .banner,
  .toast {
    transition: top var(--dur) var(--ease);
  }
  .low {
    top: 114px;
  }
  .grab {
    position: absolute;
    left: 100px;
    right: 100px;
    bottom: 0;
    height: 26px;
    z-index: 35;
    display: grid;
    place-items: end center;
    padding-bottom: 8px;
    cursor: pointer;
  }
  .grab i {
    width: 148px;
    height: 5px;
    border-radius: 3px;
    opacity: 0.88;
    transition: transform var(--dur) var(--ease);
  }
  .grab:hover i {
    transform: scaleX(1.06);
  }
</style>
