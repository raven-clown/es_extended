<script>
  import { onMount } from "svelte";
  import Confirm from "../Confirm.svelte";
  import Empty from "../Empty.svelte";
  import Icon from "../Icon.svelte";
  import Page from "../Page.svelte";
  import Row from "../Row.svelte";
  import Sheet from "../Sheet.svelte";
  import Skeleton from "../Skeleton.svelte";
  import Cover from "./Cover.svelte";
  import Menu from "./Menu.svelte";
  import Name from "./Name.svelte";
  import Song from "./Song.svelte";
  import { changeList, mixSongs, music, playSongs, readSongs } from "../../lib/music.svelte.js";
  import { ask } from "../../lib/nui.js";
  import { complain, t } from "../../lib/phone.svelte.js";

  let { id, foot, onback } = $props();
  let songs = $state(null);
  let menu = $state(null);
  let sheet = $state(null);
  const list = $derived(music.lists?.find((one) => one.id === id));

  async function load() {
    const { value, why } = await ask("music", "list", id);
    if (why) return complain(why), songs || onback();
    songs = readSongs(value);
  }
  onMount(load);
  let changes = music.changes;
  $effect(() => {
    if (music.changes === changes) return;
    changes = music.changes;
    load();
  });
  async function take(song) {
    songs = songs.filter((one) => one.id !== song.id);
    await changeList("take", id, song.id);
  }
  async function drop() {
    if ((await changeList("drop", id)) !== null) onback();
  }
</script>

<Page title="" {onback} {foot}>
  {#snippet right()}<button class="rnd bar press" style="width:46px;height:46px" onclick={() => (sheet = "menu")} aria-label={t("feed_more")}><Icon name="more" size={23} width={2.6} /></button>{/snippet}
  <div class="top">
    <Cover id={songs?.[0]?.id || list?.cover || null} size={150} round={24} />
    <span><h2>{list?.name || ""}</h2><small>{t("music_count", songs?.length ?? list?.count ?? 0)}</small></span>
  </div>
  {#if !songs}<Skeleton rows={5} height={68} />
  {:else if !songs.length}<Empty icon="music" title={t("music_list_empty")} text={t("music_list_empty_text")} />
  {:else}
    <div class="do">
      <button class="btn main press" onclick={() => playSongs(songs, songs[0].id)}><Icon name="play" size={21} solid />{t("music_play")}</button>
      <button class="btn press" onclick={() => mixSongs(songs)}><Icon name="shuffle" size={21} width={2} />{t("music_shuffle")}</button>
    </div>
    <div class="group">{#each songs as song (song.id)}<Song {song} onclick={() => playSongs(songs, song.id)} onmore={() => (menu = song)} />{/each}</div>
  {/if}
</Page>
{#if menu}<Menu song={menu} ontake={take} onclose={() => (menu = null)} />{/if}
{#if sheet === "menu"}
  <Sheet onclose={() => (sheet = null)}>
    <div class="group">
      <Row icon="edit" label={t("music_list_rename")} onclick={() => (sheet = "name")} />
      <Row icon="trash" bad label={t("music_list_drop")} onclick={() => (sheet = "drop")} />
    </div>
  </Sheet>
{:else if sheet === "name"}<Name value={list?.name} title={t("music_list_rename")} onsave={async (name) => (await changeList("rename", id, name)) !== null} onclose={() => (sheet = null)} />
{:else if sheet === "drop"}<Confirm text={t("music_list_drop_text")} yes={t("delete")} onyes={drop} onclose={() => (sheet = null)} />{/if}

<style>
  .top {
    display: flex;
    align-items: flex-end;
    gap: 18px;
    margin: 2px 4px 20px;
  }
  .top :global(.cov) {
    box-shadow: 0 22px 34px -18px rgba(0, 0, 0, 0.7);
  }
  .top span {
    min-width: 0;
    padding-bottom: 4px;
  }
  h2 {
    display: -webkit-box;
    -webkit-box-orient: vertical;
    -webkit-line-clamp: 3;
    overflow: hidden;
    font: 600 calc(26px * var(--t)) / 1.35 var(--head);
    overflow-wrap: anywhere;
  }
  small {
    font-size: calc(15px * var(--t));
    color: var(--tx2);
  }
  .do {
    display: flex;
    gap: 10px;
    margin-bottom: 16px;
  }
  .do .btn {
    flex: 1;
  }
  .do .btn:not(.main) {
    background: var(--card);
    box-shadow: var(--card-hi);
  }
  .group {
    padding: 4px 0;
  }
</style>
