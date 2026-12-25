<script>
  import { EASE, ms } from "../lib/motion.js";
  import { appById, phone } from "../lib/phone.svelte.js";
  import Frame from "../apps/Frame.svelte";
  import Rows from "../apps/Rows.svelte";

  let { id, active } = $props();
  const OWN = {
    calls: () => import("../apps/Calls.svelte"),
    messages: () => import("../apps/Messages.svelte"),
    contacts: () => import("../apps/Contacts.svelte"),
    feed: () => import("../apps/Feed.svelte"),
    photos: () => import("../apps/Photos.svelte"),
    camera: () => import("../apps/Camera.svelte"),
    music: () => import("../apps/Music.svelte"),
    clock: () => import("../apps/Clock.svelte"),
    bank: () => import("../apps/Bank.svelte"),
    bills: () => import("../apps/Bills.svelte"),
    calendar: () => import("../apps/Calendar.svelte"),
    weather: () => import("../apps/Weather.svelte"),
    notes: () => import("../apps/Notes.svelte"),
    calculator: () => import("../apps/Calculator.svelte"),
    store: () => import("../apps/Store.svelte"),
    settings: () => import("../apps/Settings.svelte"),
  };
  const app = appById(id);
  const View = app?.builtin ? OWN[id]?.() : null;

  let node = $state();
  let before = false;
  let place = null;
  $effect(() => {
    if (!node || active === before) return;
    before = active;
    if (active) place = phone.origin;
    const near = place
      ? { transform: `translate(${place.x}px, ${place.y}px) scale(${place.size / node.offsetWidth})`, clipPath: `inset(0 0 ${node.offsetHeight - node.offsetWidth}px 0 round 110px)`, opacity: 0 }
      : { transform: "translate(22px, 48px) scale(0.95)", clipPath: "inset(0 0 0 0 round 60px)", opacity: 0 };
    const full = { transform: "translate(0px, 0px) scale(1)", clipPath: "inset(0 0 0px 0 round 0px)", opacity: 1 };
    const mid = { opacity: 1, offset: active ? 0.3 : 0.45 };
    node.animate(active ? [near, mid, full] : [full, mid, near], { duration: ms("app"), easing: EASE });
  });
</script>

<div class="win" class:active class:closing={phone.closing === id} bind:this={node} inert={!active || phone.locked}>
  {#if app}
    {#if View}
      {#await View then module}<module.default {active} />{/await}
    {:else if app.ui}
      <Frame {app} {active} />
    {:else}
      <Rows {app} {active} />
    {/if}
  {/if}
</div>

<style>
  .win {
    position: absolute;
    inset: 0;
    z-index: 5;
    overflow: hidden;
    background: var(--bg);
    transform-origin: 0 0;
    visibility: hidden;
  }
  .win.active {
    z-index: 7;
    visibility: visible;
  }
  .win.closing {
    z-index: 6;
    visibility: visible;
  }
</style>
