<script>
  import { untrack } from "svelte";
  import Avatar from "../Avatar.svelte";
  import Confirm from "../Confirm.svelte";
  import Icon from "../Icon.svelte";
  import Empty from "../Empty.svelte";
  import Page from "../Page.svelte";
  import Segment from "../Segment.svelte";
  import Skeleton from "../Skeleton.svelte";
  import Follow from "./Follow.svelte";
  import { feed } from "../../lib/feed.svelte.js";
  import { ask } from "../../lib/nui.js";
  import { complain, phone, t } from "../../lib/phone.svelte.js";

  let { uid, name = "", start = "followers", onback, onwho } = $props();
  let which = $state(untrack(() => start));
  let lists = $state({ followers: null, following: null });
  let next = $state({ followers: false, following: false });
  let busy = false;
  let leaving = $state(null);
  const list = $derived(lists[which]);
  const own = $derived(uid === phone.me.uid && which === "followers");

  async function remove([id]) {
    const { why } = await ask("feed", "remove", id);
    if (why) return complain(why);
    lists.followers = lists.followers.filter((one) => one[0] !== id);
    feed.turns += 1;
  }

  async function load(side, further = false) {
    if (busy && further) return;
    busy = true;
    const { value, why } = await ask("feed", "people", uid, side === "followers", further ? next[side] : null);
    busy = false;
    if (why) {
      complain(why);
      if (!lists[side]) onback();
      return;
    }
    for (const [id, , , followed] of value[0]) feed.follows[id] = followed;
    const old = further ? lists[side] : [];
    lists[side] = [...old, ...value[0].filter(([id]) => !old.some((o) => o[0] === id))];
    next[side] = value[1];
  }
  $effect(() => {
    const side = which;
    untrack(() => lists[side] || load(side));
  });
</script>

<Page title={name} {onback}>
  <div class="tabs"><Segment options={[{ value: "followers", label: t("feed_followers") }, { value: "following", label: t("feed_follows") }]} value={which} onchange={(value) => (which = value)} /></div>
  {#if !list}<Skeleton rows={5} height={64} />
  {:else if !list.length}<Empty icon="people" title={t("feed_followers_none")} />
  {:else}
    <div class="group">
      {#each list as one (one[0])}
        {@const [id, name, picture] = one}
        <div class="one">
          <button class="press" onclick={() => onwho(id)}><Avatar name={name || ""} picture={picture || null} size={46} /><b class="cut">{name || t("feed_nobody")}</b></button>
          {#if id !== phone.me.uid}<Follow uid={id} small />{/if}
          {#if own}<button class="rnd press out" onclick={() => (leaving = one)} aria-label={t("feed_remove", name || t("feed_nobody"))}><Icon name="x" size={18} width={2.2} /></button>{/if}
        </div>
      {/each}
    </div>
    {#if next[which]}<button class="btn press more" onclick={() => load(which, true)}>{t("feed_rest")}</button>{/if}
  {/if}
</Page>
{#if leaving}<Confirm text={t("feed_remove_text")} yes={t("feed_remove_do")} onyes={() => remove(leaving)} onclose={() => (leaving = null)} />{/if}

<style>
  .tabs {
    margin-bottom: 16px;
  }
  .one {
    display: flex;
    align-items: center;
    gap: 12px;
    padding: 9px 14px;
  }
  .one > button:first-child {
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
  .out {
    width: 38px;
    height: 38px;
    margin: 0 -6px 0 -6px;
    color: var(--tx3);
  }
  .more {
    width: 100%;
    margin-top: 14px;
  }
</style>
