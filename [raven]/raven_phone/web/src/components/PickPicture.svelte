<script>
  import { onMount } from "svelte";
  import AddPicture from "./AddPicture.svelte";
  import Icon from "./Icon.svelte";
  import Sheet from "./Sheet.svelte";
  import Skeleton from "./Skeleton.svelte";
  import { added, loadPhotos, photos } from "../lib/photos.svelte.js";
  import { phone, pictureUrl, t } from "../lib/phone.svelte.js";

  // onpick gets the name of a picture, or null for none
  let { onclose, onpick, none = false } = $props();
  let adding = $state(false);
  onMount(loadPhotos);
  const pick = (name) => {
    onpick(name);
    onclose();
  };
</script>

{#if adding}
  <AddPicture onclose={() => (adding = false)} ondone={(row) => { added(row); pick(row.name); }} />
{:else}
  <Sheet title={t("photo_pick")} {onclose}>
    {#if photos.list}
      <div class="grid">
        {#if phone.cfg.pictures.enable}<button class="new press" onclick={() => (adding = true)}><Icon name="plus" size={30} />{t("add")}</button>{/if}
        {#each photos.list as p (p.name)}<button class="press" onclick={() => pick(p.name)}><img src={pictureUrl(p.name, true)} alt="" loading="lazy" /></button>{/each}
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
  .grid button {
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
