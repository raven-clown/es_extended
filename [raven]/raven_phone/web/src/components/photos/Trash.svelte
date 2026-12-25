<script>
  import { onMount } from "svelte";
  import Confirm from "../Confirm.svelte";
  import Empty from "../Empty.svelte";
  import Page from "../Page.svelte";
  import Row from "../Row.svelte";
  import Sheet from "../Sheet.svelte";
  import Skeleton from "../Skeleton.svelte";
  import Tiles from "./Tiles.svelte";
  import { phone, pictureUrl, say, t } from "../../lib/phone.svelte.js";
  import { bringBack, forgetPhoto, loadTrash, photos } from "../../lib/photos.svelte.js";

  let { onback } = $props();
  let one = $state(null);
  let asking = $state(null);
  onMount(async () => (await loadTrash()) || onback());
  const days = (p) => Math.max(1, Math.ceil((p.until - phone.now) / 86400000));

  async function back() {
    const { id } = one;
    one = null;
    if (await bringBack(id)) say(t("photo_back"));
  }
</script>

<Page title={t("trash")} {onback}>
  {#if !photos.trash}<Skeleton rows={12} columns={3} height={145} />
  {:else if !photos.trash.length}<Empty icon="trash" title={t("trash_none")} text={t("trash_none_text", phone.cfg.pictures.days)} />
  {:else}
    <p class="hint">{t("trash_text", phone.cfg.pictures.days)}</p>
    <Tiles list={photos.trash} even note={(p) => t("trash_days", days(p))} onopen={(p) => (one = p)} />
    <button class="btn press" onclick={() => (asking = "all")}>{t("trash_empty")}</button>
  {/if}
</Page>
{#if one}
  <Sheet onclose={() => (one = null)}>
    <img src={pictureUrl(one.name)} alt="" />
    <div class="group">
      <Row icon="again" label={t("photo_bring_back")} onclick={back} />
      <Row icon="trash" label={t("photo_forget")} bad onclick={() => { asking = one.id; one = null; }} />
    </div>
  </Sheet>
{/if}
{#if asking}<Confirm text={t(asking === "all" ? "trash_sure_all" : "trash_sure")} yes={t("photo_forget")} onyes={() => forgetPhoto(asking === "all" ? null : asking)} onclose={() => (asking = null)} />{/if}

<style>
  .hint {
    margin: 0 4px 16px;
  }
  .btn {
    width: 100%;
    margin-top: 20px;
    color: var(--red);
  }
  img {
    width: 100%;
    height: 420px;
    margin-bottom: 14px;
    border-radius: 20px;
    object-fit: cover;
  }
</style>
