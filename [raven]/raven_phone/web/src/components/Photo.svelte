<script>
  import { pop } from "../lib/motion.js";
  import { pictureUrl, t } from "../lib/phone.svelte.js";

  // A picture of a chat over the whole screen: { name, text }
  let { photo, onclose } = $props();
</script>

<button class="full" onclick={onclose} aria-label={t("back")} transition:pop={{}}><img src={pictureUrl(photo.name)} alt="" />{#if photo.text}<p>{photo.text}</p>{/if}</button>

<style>
  .full {
    position: absolute;
    inset: 0;
    z-index: 9;
    display: grid;
    align-content: center;
    background: #000;
    color: #fff;
  }
  img {
    width: 100%;
    max-height: 800px;
    object-fit: contain;
  }
  p {
    padding: 16px 24px;
    text-align: center;
    overflow-wrap: anywhere;
  }
</style>
