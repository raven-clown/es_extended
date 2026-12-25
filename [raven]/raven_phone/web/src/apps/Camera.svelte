<script>
  import { onMount, untrack } from "svelte";
  import Empty from "../components/Empty.svelte";
  import { onScreen, onTop } from "../lib/calls.svelte.js";
  import { lens } from "../lib/lens.svelte.js";
  import { fade } from "../lib/motion.js";
  import { send } from "../lib/nui.js";
  import { loadPhotos } from "../lib/photos.svelte.js";
  import { goHome, phone, t } from "../lib/phone.svelte.js";
  import { share } from "../lib/share.svelte.js";

  // The phone goes away while the camera is on. What is in here is only seen when the camera can not start
  let { active } = $props();
  let off = $state(false);
  // A call or somebody nearby with an offer needs the phone, the camera waits until that is over
  const here = $derived(active && phone.shown && !phone.locked && !phone.ring && !onScreen() && !onTop() && !share.offer);

  async function start() {
    off = false;
    const got = await send("camera", { on: true });
    if (!here) return;
    if (got.on === true) lens.run += 1;
    lens.on = got.on === true;
    off = !lens.on;
  }
  $effect(() => {
    if (!here) return;
    untrack(start);
    return () => {
      lens.on = false;
      send("camera", { on: false });
    };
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
