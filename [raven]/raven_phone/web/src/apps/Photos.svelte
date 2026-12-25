<script>
  import { onMount, untrack } from "svelte";
  import AddPicture from "../components/AddPicture.svelte";
  import Confirm from "../components/Confirm.svelte";
  import Empty from "../components/Empty.svelte";
  import Icon from "../components/Icon.svelte";
  import Page from "../components/Page.svelte";
  import Row from "../components/Row.svelte";
  import Segment from "../components/Segment.svelte";
  import Sheet from "../components/Sheet.svelte";
  import Skeleton from "../components/Skeleton.svelte";
  import Albums from "../components/photos/Albums.svelte";
  import Name from "../components/photos/Name.svelte";
  import PickAlbum from "../components/photos/PickAlbum.svelte";
  import Tiles from "../components/photos/Tiles.svelte";
  import Trash from "../components/photos/Trash.svelte";
  import Viewer from "../components/photos/Viewer.svelte";
  import { rise } from "../lib/motion.js";
  import { appById, can, openApp, phone, t } from "../lib/phone.svelte.js";
  import { added, canAdd, canSee, dropAlbum, inside, loadPhotos, loadShelf, photos, removePhotos, saveAlbum, star, starred } from "../lib/photos.svelte.js";

  let { active } = $props();
  const P = phone.cfg.pictures;
  let tab = $state("all");
  // An album that is open, 0 is the favourites
  let album = $state(null);
  let trash = $state(false);
  let at = $state(null);
  let chosen = $state(null);
  let layer = $state(null);

  const load = () => {
    loadPhotos();
    if (canSee()) loadShelf();
  };
  onMount(load);
  $effect(() => {
    if (active && !photos.list && !photos.failed) untrack(load);
  });
  $effect(() => {
    if (phone.go?.id !== "photos" || !photos.list) return;
    const { page } = phone.go;
    phone.go = null;
    if (page !== "last") return;
    [album, trash, chosen, layer] = [null, false, null, null];
    tab = "all";
    at = photos.list[0]?.id ?? null;
  });

  const row = $derived(album === 0 ? { id: 0, name: t("album_stars"), ids: photos.shelf?.stars || [] } : photos.shelf?.albums.find((a) => a.id === album));
  const list = $derived(album === null ? photos.list || [] : row ? inside(row) : []);
  const plus = $derived(canAdd() || appById("camera"));

  function tap(p) {
    if (!chosen) return (at = p.id);
    chosen = chosen.includes(p.id) ? chosen.filter((id) => id !== p.id) : [...chosen, p.id];
  }
  const stop = () => {
    chosen = null;
    layer = null;
  };
  const allStars = $derived(!!chosen?.length && chosen.every(starred));
  async function stars() {
    const ids = chosen;
    const on = !allStars;
    stop();
    await star(ids, on);
  }
  async function drop() {
    const names = photos.list.filter((p) => chosen.includes(p.id)).map((p) => p.name);
    stop();
    await removePhotos(names);
  }
  function choose(value) {
    tab = value;
    stop();
  }
</script>

{#snippet side(shown, more)}
  <div class="side">
    <div class="set" class:gone={!!chosen} inert={!!chosen}>
      <button class="bar text press" class:gone={!shown} inert={!shown} onclick={() => (chosen = [])}>{t("photos_pick")}</button>
      {@render more()}
    </div>
    <div class="set" class:gone={!chosen} inert={!chosen}><button class="bar text press" onclick={stop}>{t("cancel")}</button></div>
  </div>
{/snippet}
{#snippet plusButton()}
  {#if plus}<button class="rnd bar press add" onclick={() => (layer = canAdd() ? "add" : openApp("camera") && null)} aria-label={t("photo_add")}><Icon name={canAdd() ? "plus" : "camera"} size={25} width={canAdd() ? 2 : 1.8} /></button>{/if}
{/snippet}
{#snippet moreButton()}
  {#if album}<button class="rnd bar press add" onclick={() => (layer = "album")} aria-label={t("chat_more")}><Icon name="more" size={25} width={2.6} /></button>{/if}
{/snippet}
{#snippet acts()}
  {#if chosen}
    <div class="acts bar" transition:rise={{}}>
      <span>{t("photos_chosen", chosen.length)}</span>
      {#if can("albums") && photos.shelf}
        <button class="rnd press" class:lit={allStars} onclick={stars} disabled={!chosen.length} aria-label={t("photo_star")}><Icon name="heart" size={25} solid={allStars} /></button>
        <button class="rnd press" onclick={() => (layer = "put")} disabled={!chosen.length} aria-label={t("album_add")}><Icon name="album" size={25} /></button>
      {/if}
      <button class="rnd press" onclick={() => (layer = "drop")} disabled={!chosen.length} aria-label={t("delete")}><Icon name="trash" size={24} /></button>
    </div>
  {/if}
{/snippet}

<Page title={t("app_photos")} foot={album === null ? acts : null}>
  {#snippet right()}{@render side(tab === "all" && list.length > 0, plusButton)}{/snippet}
  {#if canSee()}<div class="seg"><Segment options={[{ value: "all", label: t("photos_all") }, { value: "albums", label: t(can("albums") ? "photos_albums" : "photos_space") }]} value={tab} onchange={choose} /></div>{/if}
  <div class="views">
    <div class="tab" class:on={tab === "all"} inert={tab !== "all"}>
      {#if photos.failed}
        <Empty icon="photo" title={t("no_answer")}><button class="btn press" onclick={load}>{t("try_again")}</button></Empty>
      {:else if !photos.list}
        <Skeleton rows={12} columns={3} height={145} />
      {:else if !photos.list.length}
        <Empty icon="photo" title={t("photos_none")} text={t(canAdd() ? "photos_none_text" : "photos_none_camera")}>{#if plus}<button class="btn main press" onclick={() => (canAdd() ? (layer = "add") : openApp("camera"))}>{t(canAdd() ? "photo_add" : "app_camera")}</button>{/if}</Empty>
      {:else}
        <Tiles list={photos.list} {chosen} onopen={tap} />
        {#if !canSee()}<p class="hint most">{t("photos_count", photos.list.length, P.most)}</p>{/if}
      {/if}
    </div>
    {#if canSee()}<div class="tab" class:on={tab === "albums"} inert={tab !== "albums"}><Albums onopen={(id) => { stop(); album = id; }} onnew={() => (layer = "new")} ontrash={() => (trash = true)} /></div>{/if}
  </div>
</Page>

{#if album !== null && row}
  <Page title={row.name} onback={() => { stop(); album = null; }} foot={acts}>
    {#snippet right()}{@render side(list.length > 0, moreButton)}{/snippet}
    {#if list.length}<Tiles {list} {chosen} onopen={tap} />
    {:else}<Empty icon={album ? "album" : "heart"} title={t(album ? "album_empty" : "album_stars_empty")} text={t(album ? "album_empty_text" : "album_stars_text")} />{/if}
  </Page>
{/if}
{#if trash}<Trash onback={() => (trash = false)} />{/if}
{#if at !== null && (list.length || photos.list?.length)}<Viewer list={list.some((p) => p.id === at) ? list : photos.list} bind:at onclose={() => (at = null)} onnew={(made) => { added(made); at = made.id; }} />{/if}

{#if layer === "add"}<AddPicture onclose={() => (layer = null)} ondone={(made) => { added(made); layer = null; }} />
{:else if layer === "new"}<Name title={t("album_new")} onsave={async (name) => (await saveAlbum(null, name)) !== null} onclose={() => (layer = null)} />
{:else if layer === "put"}<PickAlbum ids={chosen || []} ondone={() => (chosen = null)} onclose={() => (layer = null)} />
{:else if layer === "drop"}<Confirm text={can("trash") ? t("photos_trash", chosen?.length, P.days) : t("photos_delete", chosen?.length)} yes={t("delete")} onyes={drop} onclose={() => (layer = null)} />
{:else if layer === "album"}
  <Sheet title={row?.name} onclose={() => (layer = null)}>
    <div class="group">
      <Row icon="edit" label={t("album_rename")} onclick={() => (layer = "name")} />
      <Row icon="trash" label={t("album_drop")} text={t("album_drop_text")} bad onclick={() => { const id = album; layer = null; dropAlbum(id).then((done) => done && album === id && (album = null)); }} />
    </div>
  </Sheet>
{:else if layer === "name"}<Name title={t("album_rename")} value={row?.name} onsave={async (name) => (await saveAlbum(album, name)) !== null} onclose={() => (layer = null)} />{/if}

<style>
  .side {
    display: grid;
    justify-items: end;
  }
  .set {
    grid-area: 1 / 1;
    display: flex;
    gap: 8px;
  }
  .set,
  .set .text {
    transition: opacity var(--dur) var(--ease), visibility var(--dur), transform var(--dur-fast) var(--ease);
  }
  .side .gone {
    opacity: 0;
    visibility: hidden;
  }
  .text {
    height: 46px;
    padding: 0 18px;
    border-radius: 23px;
    font: 500 calc(15.5px * var(--t)) var(--head);
  }
  .add {
    width: 46px;
    height: 46px;
  }
  .seg {
    position: relative;
    z-index: 1;
    margin-bottom: 14px;
  }
  .views {
    position: relative;
    min-height: 690px;
    margin: 0 -16px;
    overflow: clip;
  }
  .tab {
    position: absolute;
    left: 0;
    right: 0;
    top: 0;
    padding: 0 16px;
    opacity: 0;
    visibility: hidden;
    transition: opacity var(--dur) var(--ease), visibility var(--dur);
  }
  .tab.on {
    position: relative;
    opacity: 1;
    visibility: visible;
  }
  .acts {
    display: flex;
    align-items: center;
    gap: 4px;
    height: 62px;
    padding: 0 8px 0 22px;
    border-radius: 31px;
  }
  .acts span {
    flex: 1;
    font: 500 calc(16px * var(--t)) var(--head);
  }
  .acts .rnd {
    width: 46px;
    height: 46px;
  }
  .lit {
    color: var(--link);
  }
  .most {
    text-align: center;
  }
</style>
