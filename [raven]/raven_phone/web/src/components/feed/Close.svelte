<script>
  import { onMount } from "svelte";
  import Avatar from "../Avatar.svelte";
  import Empty from "../Empty.svelte";
  import Icon from "../Icon.svelte";
  import Page from "../Page.svelte";
  import Skeleton from "../Skeleton.svelte";
  import { ask } from "../../lib/nui.js";
  import { complain, phone, t } from "../../lib/phone.svelte.js";

  // The people on the list first, then the other followers
  let { onback } = $props();
  let list = $state(null);
  let on = $state({});
  let next = $state(false);
  let busy = $state({});
  const add = (rows) => (list = [...(list || []), ...rows.filter(([uid]) => !list?.some((one) => one[0] === uid))]);

  onMount(async () => {
    const [close, first] = await Promise.all([ask("feed", "close"), ask("feed", "people", phone.me.uid, true)]);
    if (close.why || first.why) {
      complain(close.why || first.why);
      return onback();
    }
    const friends = Array.isArray(close.value) ? close.value : [];
    for (const [uid] of friends) on[uid] = true;
    add(friends);
    add(first.value[0]);
    next = first.value[1];
  });
  async function more() {
    const { value, why } = await ask("feed", "people", phone.me.uid, true, next);
    if (why) return complain(why);
    add(value[0]);
    next = value[1];
  }
  async function turn(uid) {
    if (busy[uid]) return;
    busy[uid] = true;
    on[uid] = !on[uid];
    const { why } = await ask("feed", "setClose", uid, on[uid]);
    busy[uid] = false;
    if (!why) return;
    on[uid] = !on[uid];
    complain(why);
  }
</script>

<Page title={t("feed_close")} {onback}>
  {#if !list}<Skeleton rows={5} height={64} />
  {:else if !list.length}<Empty icon="star" title={t("feed_close_none")} />
  {:else}
    <div class="group">
      {#each list as [uid, name, picture] (uid)}
        <button class="one press" role="checkbox" aria-checked={!!on[uid]} onclick={() => turn(uid)}>
          <Avatar name={name || ""} picture={picture || null} size={46} /><b class="cut">{name || t("feed_nobody")}</b>
          <i class="rnd" class:on={on[uid]}><Icon name="star" size={18} solid={on[uid]} /></i>
        </button>
      {/each}
    </div>
    <p class="hint">{t("feed_close_text")}</p>
    {#if next}<button class="btn press more" onclick={more}>{t("feed_rest")}</button>{/if}
  {/if}
</Page>

<style>
  .one {
    display: flex;
    align-items: center;
    gap: 13px;
    width: 100%;
    padding: 9px 14px;
    text-align: left;
  }
  b {
    flex: 1;
    font: 600 calc(16.5px * var(--t)) / 1.4 var(--head);
  }
  i {
    width: 36px;
    height: 36px;
    color: var(--tx3);
    background: var(--card2);
    transition: background-color var(--dur) var(--ease), color var(--dur) var(--ease);
  }
  i.on {
    color: #fff;
    background: #2fae78;
  }
  .more {
    width: 100%;
    margin-top: 14px;
  }
</style>
