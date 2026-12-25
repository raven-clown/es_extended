<script>
  import { onMount } from "svelte";
  import Avatar from "../Avatar.svelte";
  import Empty from "../Empty.svelte";
  import Icon from "../Icon.svelte";
  import Page from "../Page.svelte";
  import Skeleton from "../Skeleton.svelte";
  import { feed } from "../../lib/feed.svelte.js";
  import { fold } from "../../lib/motion.js";
  import { ask } from "../../lib/nui.js";
  import { complain, t } from "../../lib/phone.svelte.js";

  let { onback, onwho } = $props();
  let list = $state(null);
  let next = $state(false);
  async function load(after = null) {
    const { value, why } = await ask("feed", "asks", after);
    if (why) return complain(why), list || onback();
    list = [...(after ? list : []), ...value[0]];
    next = value[1];
  }
  onMount(() => load());
  async function answer(uid, yes) {
    const { why } = await ask("feed", "allow", uid, yes);
    if (why && why !== "ask_gone") return complain(why);
    list = list.filter((one) => one[0] !== uid);
    feed.me.asks = Math.max(0, feed.me.asks - 1);
    feed.turns += 1;
  }
</script>

<Page title={t("feed_asks")} {onback}>
  {#if !list}<Skeleton rows={3} height={64} />
  {:else if !list.length}<Empty icon="people" title={t("feed_asks_none")} />
  {:else}
    <div class="group">
      {#each list as [uid, name, picture] (uid)}
        <div class="one" out:fold={{}}>
          <button class="press who" onclick={() => onwho(uid)}><Avatar name={name || ""} picture={picture || null} size={46} /><b class="cut">{name || t("feed_nobody")}</b></button>
          <button class="btn main press" onclick={() => answer(uid, true)}>{t("feed_allow")}</button>
          <button class="rnd press" onclick={() => answer(uid, false)} aria-label={t("feed_refuse", name || t("feed_nobody"))}><Icon name="x" size={20} width={2.2} /></button>
        </div>
      {/each}
    </div>
    {#if next}<button class="btn press more" onclick={() => load(next)}>{t("feed_rest")}</button>{/if}
  {/if}
</Page>

<style>
  .one {
    display: flex;
    align-items: center;
    gap: 9px;
    padding: 9px 12px 9px 14px;
  }
  .who {
    display: flex;
    flex: 1;
    align-items: center;
    gap: 12px;
    min-width: 0;
    text-align: left;
  }
  b {
    font: 600 calc(16.5px * var(--t)) / 1.4 var(--head);
  }
  .one .btn {
    flex: none;
    min-height: 0;
    height: 38px;
    padding: 0 16px;
    border-radius: 13px;
    font-size: calc(14px * var(--t));
  }
  .rnd {
    width: 38px;
    height: 38px;
    color: var(--tx2);
    background: var(--card2);
  }
  .more {
    width: 100%;
    margin-top: 14px;
  }
</style>
