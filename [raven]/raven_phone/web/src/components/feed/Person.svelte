<script>
  import { onMount } from "svelte";
  import Avatar from "../Avatar.svelte";
  import Icon from "../Icon.svelte";
  import Page from "../Page.svelte";
  import Skeleton from "../Skeleton.svelte";
  import Post from "./Post.svelte";
  import { alive, feed, hideAuthor, keepAll, posts } from "../../lib/feed.svelte.js";
  import { ask } from "../../lib/nui.js";
  import { complain, phone, t } from "../../lib/phone.svelte.js";
  import { join } from "../../lib/post.js";

  let { uid, onback, onopen, onwho, onmenu, onpicture, onanswer, onedit, onaway } = $props();
  let card = $state(null);
  let ids = $state(null);
  let next = $state(false);
  let busy = false;
  const mine = uid === phone.me.uid;
  const list = $derived(ids && alive(ids));
  const name = $derived(mine ? phone.me.name : card?.name || "");
  const picture = $derived(mine ? phone.me.picture : card?.picture);
  const about = $derived(mine ? phone.me.about : card?.about);

  onMount(async () => {
    const [who, first] = await Promise.all([ask("feed", "who", uid), ask("feed", "list", null, uid)]);
    if (who.why || first.why) {
      complain(who.why || first.why);
      return onback();
    }
    const [, name, picture, about, count, away, blocked] = who.value;
    card = { name: name || "", picture: picture || null, about: about || "", count, away, blocked };
    ids = keepAll(first.value[0]);
    next = first.value[1];
    feed.staff = first.value[3];
  });
  async function more() {
    if (busy || !next) return;
    busy = true;
    const { value, why } = await ask("feed", "list", next, uid);
    busy = false;
    if (why) return complain(why);
    ids = join(ids, keepAll(value[0]));
    next = value[1];
  }
  async function hide() {
    if (await hideAuthor(uid, !card.away)) card.away = !card.away;
  }
</script>

<Page {onback}>
  <div class="who">
    <Avatar {name} {picture} size={112} />
    <h2>{name || t("feed_nobody")}</h2>
    {#if about}<p>{about}</p>{/if}
    {#if card}<small>{t("feed_posts", card.count)}</small>{/if}
  </div>
  {#if mine}
    <div class="do"><button class="btn press" onclick={onedit}><Icon name="edit" size={20} />{t("profile")}</button><button class="btn press" onclick={onaway}><Icon name="hidden" size={20} />{t("feed_away")}</button></div>
  {:else if card?.blocked}<p class="note">{t("feed_blocked")}</p>
  {:else if card}
    <div class="do"><button class="btn press" onclick={hide}><Icon name={card.away ? "eye" : "hidden"} size={20} /><span class="cut">{t(card.away ? "feed_show" : "feed_hide", name || t("feed_nobody"))}</span></button></div>
  {/if}
  {#if !list}<Skeleton rows={3} height={150} />
  {:else}
    <div class="list">
      {#each list as id (id)}<Post post={posts[id]} {onopen} {onwho} {onmenu} {onpicture} {onanswer} />{:else}<p class="note">{t("feed_posts_none")}</p>{/each}
    </div>
    {#if next}<button class="btn press more" onclick={more}>{t("feed_rest")}</button>{/if}
  {/if}
</Page>

<style>
  .who {
    display: grid;
    justify-items: center;
    gap: 2px;
    padding: 0 20px 18px;
    text-align: center;
  }
  h2 {
    margin-top: 12px;
    font: 600 calc(25px * var(--t)) / 1.35 var(--head);
    overflow-wrap: anywhere;
  }
  p {
    color: var(--tx2);
    overflow-wrap: anywhere;
  }
  small {
    margin-top: 4px;
    font-size: calc(14px * var(--t));
    color: var(--tx3);
  }
  .do {
    display: flex;
    gap: 10px;
    margin-bottom: 18px;
  }
  .do .btn {
    flex: 1;
    min-width: 0;
    padding: 0 12px;
    background: var(--card);
    box-shadow: var(--card-hi);
    font-size: calc(15.5px * var(--t));
  }
  .list {
    display: grid;
    grid-template-columns: minmax(0, 1fr);
    gap: 12px;
  }
  .note {
    padding: 26px 20px;
    text-align: center;
  }
  .more {
    width: 100%;
    margin-top: 14px;
  }
</style>
