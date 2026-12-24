<script>
  import { onMount } from "svelte";
  import PickPicture from "../components/PickPicture.svelte";
  import Skeleton from "../components/Skeleton.svelte";
  import { send } from "../lib/nui.js";
  import { goHome, isDark, notify, phone, pictureUrl, t } from "../lib/phone.svelte.js";

  // The web page of another resource. It only talks through messages, see addon.js, and only its own frame is listened to
  let { app, active } = $props();
  let frame = $state();
  let ready = $state(false);
  let picking = $state(null);
  const origin = new URL(app.ui, location.href).origin;
  const post = (name, data) => frame?.contentWindow?.postMessage({ phone: name, data }, origin);

  const look = $derived({
    dark: isDark(),
    text: [0.93, 1, 1.09, 1.18][phone.settings.text],
    hour24: phone.settings.hour24,
    locale: t("date_locale"),
    me: { number: phone.me.number, name: phone.me.name, picture: pictureUrl(phone.me.picture) },
  });
  const plain = (value, most) => (typeof value === "string" ? value.slice(0, most) : "");

  function hear(event) {
    if (event.source !== frame?.contentWindow || event.origin !== origin) return;
    const { phone: name, data } = event.data || {};
    if (name === "ready") {
      ready = true;
      post("look", look);
      post("active", active);
    } else if (name === "home") goHome();
    else if (name === "typing") send("typing", { on: data === true });
    else if (name === "badge") phone.badges = { ...phone.badges, [app.id]: Math.max(0, Math.min(999, Math.floor(Number(data) || 0))) };
    else if (name === "notify" && data) notify({ app: app.id, title: plain(data.title, 60), text: plain(data.text, 200), silent: data.sound === false, page: plain(data.page, 40) || undefined });
    else if (name === "picture") picking = data;
  }
  onMount(() => {
    const to = (event) => event.detail.id === app.id && post("data", event.detail.data);
    window.addEventListener("message", hear);
    window.addEventListener("phone:to-app", to);
    return () => {
      window.removeEventListener("message", hear);
      window.removeEventListener("phone:to-app", to);
    };
  });
  $effect(() => {
    if (ready) post("look", $state.snapshot(look));
  });
  $effect(() => {
    if (ready) post("active", active && phone.shown);
  });
  $effect(() => {
    if (!ready || phone.go?.id !== app.id) return;
    const { page, data } = $state.snapshot(phone.go);
    phone.go = null;
    post("open", { page, data });
  });
</script>

<iframe bind:this={frame} src={app.ui} title={app.label} class:ready></iframe>
{#if !ready}<div class="load"><Skeleton rows={7} height={72} /></div>{/if}
{#if picking !== null}<PickPicture onclose={() => { if (picking !== null) post("picture", { id: picking, name: null }); picking = null; }} onpick={(name) => { post("picture", { id: picking, name, link: pictureUrl(name), small: pictureUrl(name, true) }); picking = null; }} />{/if}

<style>
  iframe {
    position: absolute;
    inset: 0;
    width: 100%;
    height: 100%;
    border: 0;
    opacity: 0;
    transition: opacity var(--dur) var(--ease);
  }
  iframe.ready {
    opacity: 1;
  }
  .load {
    position: absolute;
    inset: 80px 16px auto;
    pointer-events: none;
  }
</style>
