<script>
  import { onMount } from "svelte";
  import Avatar from "../Avatar.svelte";
  import Icon from "../Icon.svelte";
  import Sheet from "../Sheet.svelte";
  import Skeleton from "../Skeleton.svelte";
  import { ask } from "../../lib/nui.js";
  import { complain, t } from "../../lib/phone.svelte.js";

  let { id, count, onclose, onwho } = $props();
  let list = $state(null);
  let next = $state(false);
  async function load(after = null) {
    const { value, why } = await ask("story", "seen", id, after);
    if (why) return complain(why), onclose();
    list = [...(after ? list : []), ...value[0]];
    next = value[1];
  }
  onMount(() => load());
</script>

<Sheet title={t("story_seen", count)} {onclose}>
  {#if !list}<Skeleton rows={3} height={64} />
  {:else if !list.length}<p>{t("story_seen_none")}</p>
  {:else}
    <div class="group">
      {#each list as [uid, name, picture, heart] (uid)}
        <button class="one" onclick={() => onwho(uid)}><Avatar name={name || ""} picture={picture || null} size={44} /><b class="cut">{name || t("feed_nobody")}</b>{#if heart}<i><Icon name="heart" size={22} solid /></i>{/if}</button>
      {/each}
    </div>
    {#if next}<button class="btn press" onclick={() => load(next)}>{t("feed_rest")}</button>{/if}
  {/if}
</Sheet>

<style>
  p {
    padding: 30px 0 40px;
    text-align: center;
    color: var(--tx2);
  }
  .group {
    max-height: 480px;
    overflow: hidden auto;
  }
  .one {
    display: flex;
    align-items: center;
    gap: 13px;
    width: 100%;
    padding: 9px 16px;
  }
  b {
    flex: 1;
    font: 600 calc(16.5px * var(--t)) / 1.4 var(--head);
    text-align: left;
  }
  i {
    display: grid;
    color: #ff5a86;
  }
  .btn {
    width: 100%;
    margin-top: 12px;
    background: var(--card);
    box-shadow: var(--card-hi);
  }
</style>
