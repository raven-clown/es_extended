<script>
  import { onMount } from "svelte";
  import Avatar from "../Avatar.svelte";
  import Empty from "../Empty.svelte";
  import Page from "../Page.svelte";
  import Row from "../Row.svelte";
  import Skeleton from "../Skeleton.svelte";
  import { ask } from "../../lib/nui.js";
  import { complain, t } from "../../lib/phone.svelte.js";

  let { onback, onwho } = $props();
  let list = $state(null);
  onMount(async () => {
    const { value, why } = await ask("feed", "away");
    if (why) return complain(why), onback();
    list = Array.isArray(value) ? value : [];
  });
</script>

<Page title={t("feed_away")} {onback}>
  {#if !list}<Skeleton rows={4} height={64} />
  {:else if !list.length}<Empty icon="hidden" title={t("feed_away_none")} />
  {:else}
    <div class="group">
      {#each list as [uid, name, picture] (uid)}<Row label={name || t("feed_nobody")} go onclick={() => onwho(uid)}>{#snippet lead()}<Avatar name={name || ""} picture={picture || null} size={44} />{/snippet}</Row>{/each}
    </div>
  {/if}
</Page>
