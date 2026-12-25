<script>
  import { untrack } from "svelte";
  import Icon from "../components/Icon.svelte";
  import Page from "../components/Page.svelte";
  import Cover from "../components/music/Cover.svelte";
  import Find from "../components/music/Find.svelte";
  import List from "../components/music/List.svelte";
  import Menu from "../components/music/Menu.svelte";
  import Mini from "../components/music/Mini.svelte";
  import Name from "../components/music/Name.svelte";
  import Now from "../components/music/Now.svelte";
  import { changeList, loadLists, music, playSongs } from "../lib/music.svelte.js";
  import { can, phone, t } from "../lib/phone.svelte.js";
  import { sideways } from "../lib/sideways.js";

  let { active } = $props();
  let list = $state(null);
  let menu = $state(null);
  let making = $state(false);
  let now = $state(false);
  const here = $derived(active && phone.shown && !phone.locked);

  $effect(() => {
    if (active && !music.lists) untrack(loadLists);
  });
  $effect(() => {
    if (phone.go?.id !== "music") return;
    const { page } = $state.snapshot(phone.go);
    phone.go = null;
    if (page === "now" && music.song) now = true;
  });
  $effect(() => {
    if (!music.song) now = false;
  });
</script>

{#snippet foot()}{#if music.song}<Mini onopen={() => (now = true)} />{/if}{/snippet}

<Page title={t("app_music")} {foot}>
  <Find onpick={(song, songs) => playSongs(songs, song.id)} onmore={(song) => (menu = song)}>
    {#if can("playlists")}
      <h3 class="lead">{t("music_lists")}</h3>
      <div class="lists" use:sideways>
        <button class="one press" onclick={() => (making = true)}><i class="new"><Icon name="plus" size={34} width={1.9} /></i><b class="cut">{t("music_list_new")}</b></button>
        {#each music.lists || [] as one (one.id)}
          <button class="one press" onclick={() => (list = one.id)}><Cover id={one.cover} size={132} round={20} /><b class="cut">{one.name}</b><small>{t("music_count", one.count)}</small></button>
        {/each}
      </div>
    {/if}
  </Find>
</Page>

{#if list}{#key list}<List id={list} {foot} onback={() => (list = null)} />{/key}{/if}
{#if menu}<Menu song={menu} onclose={() => (menu = null)} />{/if}
{#if making}<Name title={t("music_list_new")} onsave={async (name) => (await changeList("make", name)) !== null} onclose={() => (making = false)} />{/if}
{#if now}<Now {here} onclose={() => (now = false)} />{/if}

<style>
  .lead {
    margin-top: 10px;
  }
  .lists {
    display: flex;
    align-items: flex-start;
    gap: 14px;
    margin: 0 -16px;
    padding: 0 18px 4px;
    overflow: auto hidden;
  }
  .one {
    flex: none;
    width: 132px;
    text-align: left;
  }
  .one > :global(.cov),
  .new {
    box-shadow: 0 16px 24px -16px rgba(0, 0, 0, 0.55);
  }
  .new {
    display: grid;
    place-items: center;
    width: 132px;
    height: 132px;
    border-radius: 20px;
    color: var(--link);
    background: var(--card);
  }
  b {
    display: block;
    margin-top: 9px;
    font: 600 calc(15.5px * var(--t)) / 1.4 var(--head);
  }
  small {
    font-size: calc(13px * var(--t));
    color: var(--tx2);
  }
</style>
