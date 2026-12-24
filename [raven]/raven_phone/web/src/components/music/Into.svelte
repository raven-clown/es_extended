<script>
  import { onMount } from "svelte";
  import Row from "../Row.svelte";
  import Sheet from "../Sheet.svelte";
  import Skeleton from "../Skeleton.svelte";
  import Cover from "./Cover.svelte";
  import Name from "./Name.svelte";
  import { changeList, loadLists, music } from "../../lib/music.svelte.js";
  import { say, t } from "../../lib/phone.svelte.js";

  let { song, onclose } = $props();
  let making = $state(false);
  onMount(() => music.lists || loadLists());
  async function add(id) {
    if ((await changeList("add", id, song.id)) === null) return;
    say(t("music_added"));
    onclose();
  }
  async function make(name) {
    if ((await changeList("make", name, song.id)) === null) return false;
    say(t("music_added"));
    return true;
  }
</script>

{#if making || music.lists?.length === 0}<Name title={t("music_list_new")} onsave={make} {onclose} />
{:else}
  <Sheet title={t("music_add")} {onclose}>
    {#if !music.lists}<Skeleton rows={3} height={62} />
    {:else}
      <div class="group">
        <Row icon="plus" label={t("music_list_new")} onclick={() => (making = true)} />
        {#each music.lists as list (list.id)}<Row label={list.name} text={t("music_count", list.count)} onclick={() => add(list.id)}>{#snippet lead()}<Cover id={list.cover} size={44} round={10} />{/snippet}</Row>{/each}
      </div>
    {/if}
  </Sheet>
{/if}

<style>
  .group {
    max-height: 520px;
    overflow: hidden auto;
  }
</style>
