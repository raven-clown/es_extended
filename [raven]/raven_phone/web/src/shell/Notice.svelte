<script>
  import AppIcon from "../components/AppIcon.svelte";
  import Avatar from "../components/Avatar.svelte";
  import { appById, openNotice, phone, t } from "../lib/phone.svelte.js";

  let { notice, glass = "gl", secret = false, onclick = () => openNotice(notice) } = $props();
  const app = $derived(appById(notice.app) || { id: "settings", builtin: true, label: "" });
  const age = $derived(Math.floor((phone.now - notice.at) / 60000));
  const when = $derived(age < 1 ? t("now") : age < 60 ? t("minutes_ago", age) : new Date(notice.at).toLocaleTimeString(t("date_locale"), { hour: "2-digit", minute: "2-digit" }));
  const closed = $derived(notice.hidden && secret);
</script>

<button class="nt {glass}" {onclick}>
  {#if notice.face && !closed}
    <span class="face"><Avatar name={notice.face.name} picture={notice.face.picture} size={46} /><i><AppIcon {app} size={21} /></i></span>
  {:else}<AppIcon {app} size={46} />{/if}
  <span class="x">
    <b><span class="cut">{closed ? app.label : notice.title || app.label}</span><small>{when}</small></b>
    <span class="text">{closed ? t("notice_hidden") : notice.text}</span>
  </span>
</button>

<style>
  .nt {
    display: flex;
    align-items: center;
    gap: 12px;
    width: 100%;
    min-height: 74px;
    padding: 12px 15px;
    border-radius: 26px;
    transition: filter var(--dur-fast) var(--ease);
  }
  .nt:hover {
    filter: brightness(1.1);
  }
  .face {
    position: relative;
    flex: none;
  }
  .face i {
    position: absolute;
    right: -4px;
    bottom: -3px;
  }
  .x {
    flex: 1;
    min-width: 0;
  }
  b {
    display: flex;
    justify-content: space-between;
    align-items: baseline;
    gap: 10px;
    font: 600 calc(16px * var(--t)) / 1.4 var(--head);
  }
  small {
    flex: none;
    font: 400 13px var(--body);
    opacity: 0.75;
  }
  .text {
    display: -webkit-box;
    -webkit-line-clamp: 2;
    -webkit-box-orient: vertical;
    overflow: hidden;
    font-size: calc(15px * var(--t));
    line-height: 1.4;
    overflow-wrap: anywhere;
  }
</style>
