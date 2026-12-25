<script>
  import { onMount } from "svelte";
  import AddPicture from "./AddPicture.svelte";
  import Icon from "./Icon.svelte";
  import Sheet from "./Sheet.svelte";
  import Skeleton from "./Skeleton.svelte";
  import { added, canAdd, loadPhotos, photos } from "../lib/photos.svelte.js";
  import { FITS, sizeText } from "../lib/sizes.js";
  import { pictureUrl, t } from "../lib/phone.svelte.js";

  // onpick gets the name of a picture, or null for none
  let { onclose, onpick, none = false, fit = null } = $props();
  let adding = $state(false);
  onMount(loadPhotos);
  const pick = (name) => {
    onpick(name);
    onclose();
  };
</script>

{#if adding}
  <AddPicture {fit} onclose={() => (adding = false)} ondone={(row) => { added(row); pick(row.name); }} />
{:else}
  <Sheet title={t("photo_pick")} {onclose}>
    {#if fit}<p class="fit">{t(...FITS[fit])}</p>{/if}
    {#if photos.list}
      <div class="grid">
        {#if canAdd()}<button class="new press" onclick={() => (adding = true)}><Icon name="plus" size={30} />{t("add")}</button>{/if}
        {#if !photos.list.length && !canAdd()}<p class="hint">{t("photos_none")}</p>{/if}
        {#each photos.list as p (p.name)}<button class="press" onclick={() => pick(p.name)}><img src={pictureUrl(p.name, true)} alt="" loading="lazy" /><small>{sizeText(p.width, p.height)}</small></button>{/each}
      </div>
    {:else}<Skeleton rows={6} columns={3} height={126} />{/if}
    {#if none}<button class="btn press" onclick={() => pick(null)}>{t("photo_no")}</button>{/if}
  </Sheet>
{/if}

<style>
  .grid {
    display: grid;
    grid-template-columns: repeat(3, 1fr);
    gap: 6px;
    max-height: 520px;
    overflow: hidden auto;
    border-radius: 18px;
  }
  .fit {
    margin: -8px 6px 14px;
    font-size: calc(14.5px * var(--t));
    line-height: 1.5;
    color: var(--tx2);
  }
  .grid button {
    position: relative;
    height: 126px;
    border-radius: 14px;
    overflow: hidden;
    background: var(--card);
  }
  .grid .new {
    display: grid;
    place-content: center;
    justify-items: center;
    gap: 5px;
    color: var(--link);
    font-weight: 500;
    font-size: 14.5px;
  }
  small {
    position: absolute;
    left: 6px;
    bottom: 6px;
    padding: 1px 7px;
    border-radius: 7px;
    font: 500 11.5px/17px var(--head);
    color: #fff;
    background: rgba(6, 9, 16, 0.62);
  }
  img {
    width: 100%;
    height: 100%;
    object-fit: cover;
  }
  .btn {
    width: 100%;
    margin-top: 14px;
  }
</style>
