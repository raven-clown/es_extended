<script>
  import Row from "../Row.svelte";
  import Sheet from "../Sheet.svelte";
  import Cover from "./Cover.svelte";
  import Into from "./Into.svelte";
  import { queueNext } from "../../lib/music.svelte.js";
  import { can, t } from "../../lib/phone.svelte.js";

  // What can be done with a song. ontake: it is in a playlist and can be taken out
  let { song, ontake = null, onstop = null, next = true, onclose } = $props();
  let into = $state(false);
  const then = (run) => () => {
    run();
    onclose();
  };
</script>

{#if into}<Into {song} {onclose} />
{:else}
  <Sheet {onclose}>
    <div class="what"><Cover id={song.id} size={58} round={13} /><span><b class="cut">{song.title}</b><small class="cut">{song.artist}</small></span></div>
    <div class="group">
      {#if next}<Row icon="list" label={t("music_next_up")} onclick={then(() => queueNext(song))} />{/if}
      {#if can("playlists")}<Row icon="plus" label={t("music_add")} onclick={() => (into = true)} />{/if}
      {#if ontake}<Row icon="trash" bad label={t("music_take")} onclick={then(() => ontake(song))} />{/if}
      {#if onstop}<Row icon="x" label={t("music_stop")} onclick={then(onstop)} />{/if}
    </div>
  </Sheet>
{/if}

<style>
  .what {
    display: flex;
    align-items: center;
    gap: 14px;
    margin: 4px 4px 16px;
  }
  span {
    min-width: 0;
  }
  b {
    display: block;
    font: 600 calc(17px * var(--t)) / 1.45 var(--head);
  }
  small {
    display: block;
    font-size: calc(14px * var(--t));
    color: var(--tx2);
  }
</style>
