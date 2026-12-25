<script>
  import { onMount } from "svelte";
  import Empty from "../Empty.svelte";
  import Icon from "../Icon.svelte";
  import Search from "../Search.svelte";
  import Skeleton from "../Skeleton.svelte";
  import Song from "./Song.svelte";
  import { findSongs } from "../../lib/music.svelte.js";
  import { t } from "../../lib/phone.svelte.js";

  // children: what is there as long as nothing is written
  let { onpick, onmore = null, children = null } = $props();
  let text = $state("");
  // { songs, further } or { why }
  let found = $state(null);
  let busy = $state(false);
  let turn = 0;
  const words = $derived(text.trim());

  async function look(far = false) {
    const mine = ++turn;
    busy = true;
    const got = await findSongs(words, far);
    if (mine !== turn) return;
    busy = false;
    found = got;
  }
  let first = true;
  $effect(() => {
    words;
    if (first) {
      first = false;
      return;
    }
    turn += 1;
    busy = true;
    const wait = setTimeout(look, 350);
    return () => clearTimeout(wait);
  });
  onMount(() => look());
</script>

<Search bind:value={text} most={300} hint={t("song_search")} />
{#if !words}{@render children?.()}{/if}
{#if found?.why}<Empty icon="music" title={t(found.why)}>{#if found.why === "no_answer"}<button class="btn press" onclick={() => look()}>{t("try_again")}</button>{/if}</Empty>
{:else if !found || (busy && !found.songs.length)}<Skeleton rows={5} height={68} />
{:else}
  {#if found.songs.length}
    {#if !words}<h3 class="lead">{t("song_city")}</h3>{/if}
    <div class="group" class:busy>{#each found.songs as song (song.id)}<Song {song} onclick={() => onpick(song, found.songs)} onmore={onmore && (() => onmore(song))} />{/each}</div>
  {:else if !words}<Empty icon="music" title={t("song_empty")} text={t("song_empty_text")} />
  {:else if !found.further}<Empty icon="search" title={t("song_none_found")} />{/if}
  {#if found.further && words}<button class="btn press far" disabled={busy} onclick={() => look(true)}><Icon name="search" size={19} width={2.1} /><span class="cut">{t("song_far", words)}</span></button>{/if}
{/if}

<style>
  .group {
    padding: 4px 0;
    transition: opacity var(--dur) var(--ease);
  }
  .group.busy {
    opacity: 0.55;
  }
  .far {
    width: 100%;
    margin-top: 14px;
  }
</style>
