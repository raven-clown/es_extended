<script>
  import Icon from "./Icon.svelte";
  import Sheet from "./Sheet.svelte";
  import { awake } from "../lib/awake.js";
  import { fade } from "../lib/motion.js";
  import { FITS } from "../lib/sizes.js";
  import { phone, t } from "../lib/phone.svelte.js";
  import { pictureOf, saveLink, savePicture } from "../lib/picture.js";

  // fit: where the picture goes, a name of FITS
  let { onclose, ondone, fit = null } = $props();
  const { ways, side, linkSize } = phone.cfg.pictures;
  let link = $state("");
  let step = $state(null);
  let wrong = $state(null);
  let file = $state();
  let node = $state();

  async function run(work) {
    if (step) return;
    wrong = null;
    step = "photo_loading";
    const row = await work((s) => (step = s));
    step = null;
    if (row.why) wrong = row.why;
    else ondone(row);
  }
  const load = () => link.trim() && run((s) => saveLink(link, s));
  function paste(e) {
    if (!awake(node)) return;
    const picture = ways.paste && pictureOf(e);
    if (picture) {
      e.preventDefault();
      return run((s) => savePicture(picture, s));
    }
    const text = e.clipboardData?.getData("text")?.trim();
    if (ways.link && /^https:\/\/\S+$/.test(text || "")) {
      e.preventDefault();
      link = text;
      load();
    }
  }
</script>

<svelte:window onpaste={paste} />

<Sheet title={t("photo_add")} onclose={() => !step && onclose()}>
  <div class="add" bind:this={node}>
    {#if fit}<p class="fit"><Icon name="photo" size={20} />{t(...FITS[fit])}</p>{/if}
    {#if ways.link}
      <label class="group link">
        <Icon name="link" size={21} />
        <input bind:value={link} maxlength="1000" placeholder={t("photo_link")} spellcheck="false" onkeydown={(e) => e.key === "Enter" && load()} />
        <button class="blue press" onclick={load} disabled={!link.trim()}>{t("photo_load")}</button>
      </label>
    {/if}
    {#if wrong}<p class="wrong" role="alert">{t(wrong)}</p>{:else if ways.link}<p class="hint">{t("photo_link_text")}</p>{/if}
    <div class="ways">
      {#if ways.paste}<div class="group way"><Icon name="copy" size={26} /><b>{t("photo_paste")}</b><small>{t("photo_paste_text")}</small></div>{/if}
      {#if ways.file}
        <button class="group way press" onclick={() => file.click()}><Icon name="file" size={26} /><b>{t("photo_file")}</b><small>PNG, JPG, WEBP, GIF</small></button>
        <input bind:this={file} type="file" accept="image/png,image/jpeg,image/webp,image/gif" hidden onchange={(e) => { const f = e.currentTarget.files[0]; e.currentTarget.value = ""; if (f) run((s) => savePicture(f, s)); }} />
      {/if}
    </div>
    <p class="hint most">{t("photo_most", side)}{#if ways.link}{" "}{t("photo_most_link", Math.floor(linkSize / 1024))}{/if}</p>
    {#if ways.link}<p class="hint sites"><b>{t("photo_allowed")}</b> {phone.cfg.pictures.hosts.join(", ")}</p>{/if}
    {#if step}<div class="busy" transition:fade={{}} role="status"><i></i>{t(step)}</div>{/if}
  </div>
</Sheet>

<style>
  .add {
    position: relative;
  }
  .fit {
    display: flex;
    align-items: center;
    gap: 8px;
    margin: 0 6px 14px;
    font-size: calc(14.5px * var(--t));
    line-height: 1.5;
  }
  .fit > :global(svg) {
    flex: none;
    color: var(--link);
  }
  .most {
    margin-top: 16px;
  }
  .link {
    display: flex;
    align-items: center;
    gap: 11px;
    height: 58px;
    padding: 0 7px 0 17px;
    color: var(--tx3);
  }
  .link input {
    color: var(--tx);
  }
  .link button {
    flex: none;
    height: 44px;
    padding: 0 18px;
    border-radius: 14px;
    font: 600 16px var(--head);
  }
  .wrong {
    margin: 9px 8px 0;
    font-size: calc(14.5px * var(--t));
    color: var(--red);
  }
  .ways {
    display: grid;
    grid-auto-flow: column;
    grid-auto-columns: 1fr;
    gap: 12px;
    margin-top: 18px;
  }
  .way {
    display: grid;
    justify-items: start;
    gap: 2px;
    padding: 17px 18px;
  }
  .way b {
    margin-top: 12px;
    font: 600 calc(16.5px * var(--t)) / 1.35 var(--head);
  }
  .way small {
    font-size: 13.5px;
    color: var(--tx2);
  }
  .sites {
    margin-top: 6px;
    font-size: 12.5px;
    overflow-wrap: anywhere;
  }
  .busy {
    position: absolute;
    inset: -8px;
    display: grid;
    place-content: center;
    justify-items: center;
    gap: 16px;
    font-weight: 500;
    background: var(--bg);
  }
  .busy i {
    width: 40px;
    height: 40px;
    border-radius: 50%;
    border: 3.5px solid var(--card2);
    border-top-color: var(--accent);
    animation: turn 900ms linear infinite;
  }
  @keyframes turn {
    to {
      transform: rotate(360deg);
    }
  }
</style>
