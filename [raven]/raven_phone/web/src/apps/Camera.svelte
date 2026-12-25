<script>
  import { onMount, untrack } from "svelte";
  import Empty from "../components/Empty.svelte";
  import { onScreen, onTop } from "../lib/calls.svelte.js";
  import { lens } from "../lib/lens.svelte.js";
  import { fade } from "../lib/motion.js";
  import { send } from "../lib/nui.js";
  import { loadPhotos } from "../lib/photos.svelte.js";
  import { comeBack } from "../lib/look.js";
  import { goHome, openApp, phone, t } from "../lib/phone.svelte.js";
  import { share } from "../lib/share.svelte.js";

  // The phone goes away while the camera is on. What is in here is only seen when the camera can not start
  let { active } = $props();
  let off = $state(false);
  let ran = false;
  // An alarm, a call or somebody nearby with an offer needs the phone
  const wanted = $derived(!!phone.ring || onScreen() || onTop() || !!share.offer);
  const seen = $derived(phone.shown && !phone.locked);
  const here = $derived(active && seen && !wanted);

  async function start() {
    off = false;
    if (!here) return;
    const got = await send("camera", { on: true });
    if (!here) return;
    if (got.on === true) lens.run += 1;
    lens.on = got.on === true;
    off = !lens.on;
  }
  $effect(() => {
    if (!here) return;
    ran = true;
    untrack(start);
    return () => {
      lens.on = false;
      send("camera", { on: false });
    };
  });
  // The home screen is there meanwhile. The camera comes back when it is over and the player did nothing else
  let waits = $state(false);
  $effect(() => {
    if (!active || !seen || !wanted || off) return;
    untrack(goHome);
    // Nothing of the camera was seen yet, so there is nothing to close
    if (!ran) phone.closing = null;
    ran = false;
    waits = true;
  });
  $effect(() => {
    if (!waits || active) return;
    const next = comeBack({ seen, wanted, busy: !!(phone.app || phone.panel || phone.search || phone.edit) });
    if (next === "wait") return;
    waits = false;
    if (next === "open") untrack(() => openApp("camera"));
  });
  function told(e) {
    if (e.detail.on !== false || !here) return;
    lens.on = false;
    if (e.detail.left) goHome();
    else off = true;
  }
  onMount(loadPhotos);
</script>

<svelte:window onphone:camera={told} />

<div class="camera screen dark">
  {#if off}<div class="off" transition:fade={{}}><Empty icon="camera" title={t("camera_not_now")} text={t("camera_not_now_text")}><button class="btn press" onclick={start}>{t("try_again")}</button></Empty></div>{/if}
</div>

<style>
  .camera {
    position: absolute;
    inset: 0;
    color: #fff;
    background: #07080c;
  }
  .off {
    position: absolute;
    inset: 0;
    display: grid;
    align-content: center;
  }
</style>
