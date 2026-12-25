<script>
  import Row from "../Row.svelte";
  import Sheet from "../Sheet.svelte";
  import Name from "./Name.svelte";
  import { complain, phone, say, t } from "../../lib/phone.svelte.js";
  import { fill, photos, saveAlbum } from "../../lib/photos.svelte.js";

  // ids: the pictures that go in. A picture that is in an album already comes out again
  let { ids, onclose, ondone = () => {} } = $props();
  let naming = $state(false);
  const has = (album) => ids.every((id) => album.ids.includes(id));

  async function pick(album) {
    const on = !has(album);
    if (!(await fill(album.id, ids, on))) return;
    say(t(on ? "album_put" : "album_taken", album.name));
    ondone();
    onclose();
  }
  async function make(name) {
    const id = await saveAlbum(null, name);
    if (id === null) return false;
    if (await fill(id, ids, true)) say(t("album_put", name));
    ondone();
    onclose();
    return true;
  }
  const more = () => (photos.shelf.albums.length < phone.cfg.pictures.albums ? (naming = true) : complain("album_most"));
</script>

{#if naming}
  <Name title={t("album_new")} onsave={make} onclose={() => (naming = false)} />
{:else}
  <Sheet title={t("album_add")} {onclose}>
    <div class="group">
      <Row icon="plus" label={t("album_new")} onclick={more} />
      {#each photos.shelf?.albums || [] as album (album.id)}<Row icon="album" label={album.name} text={t("album_count", album.ids.length)} check={has(album)} onclick={() => pick(album)} />{/each}
    </div>
  </Sheet>
{/if}
