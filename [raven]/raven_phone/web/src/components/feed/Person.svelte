<script>
  import { onMount } from "svelte";
  import Avatar from "../Avatar.svelte";
  import Icon from "../Icon.svelte";
  import Page from "../Page.svelte";
  import Ring from "../story/Ring.svelte";
  import Row from "../Row.svelte";
  import Confirm from "../Confirm.svelte";
  import Skeleton from "../Skeleton.svelte";
  import Follow from "./Follow.svelte";
  import Post from "./Post.svelte";
  import { alive, canClose, feed, hideAuthor, keepAll, posts, setPrivate } from "../../lib/feed.svelte.js";
  import { ask } from "../../lib/nui.js";
  import { can, complain, phone, t } from "../../lib/phone.svelte.js";
  import { join, short } from "../../lib/post.js";
  import { openStories, ringOf } from "../../lib/stories.svelte.js";

  let { uid, onback, onopen, onwho, onmenu, onpicture, onanswer, onedit, onaway, onpeople, onclosest, onasks } = $props();
  let opening = $state(false);
  let card = $state(null);
  let ids = $state(null);
  let next = $state(false);
  let busy = false;
  const mine = uid === phone.me.uid;
  const list = $derived(ids && alive(ids));
  const name = $derived(mine ? phone.me.name : card?.name || "");
  const picture = $derived(mine ? phone.me.picture : card?.picture);
  const ring = $derived(ringOf(uid));
  // Private, and not for this player
  const locked = $derived(!mine && !!card?.private && !feed.follows[uid]);
  const about = $derived(mine ? phone.me.about : card?.about);

  const stats = $derived(card && [
    ["feed_count", card.count],
    ...(can("feedFollow") ? [["feed_followers", card.followers, "followers"], ["feed_follows", card.following, "following"]] : []),
    ...(can("feedLikes") ? [["feed_likes", card.likes]] : []),
  ]);

  onMount(load);
  async function load() {
    const [who, first] = await Promise.all([ask("feed", "who", uid), ask("feed", "list", null, uid)]);
    if (who.why || first.why) {
      complain(who.why || first.why);
      return onback();
    }
    const [, name, picture, about, count, away, blocked, likes, followers, following, followed, back, private_, asked, waiting] = who.value;
    card = { name: name || "", picture: picture || null, about: about || "", count, away, blocked, likes, followers, following, back, private: private_ };
    if (mine) feed.me = { private: private_, asks: waiting };
    feed.asked[uid] = asked;
    ids = keepAll(first.value[0]);
    feed.follows[uid] = followed;
    next = first.value[1];
    feed.staff = first.value[3];
  }
  // They allowed it while this is on the screen
  let was = null;
  $effect(() => {
    const now = !!feed.follows[uid];
    if (was === false && now && card?.private) load();
    was = now;
  });
  // The own number changes when somebody is followed from a page on top of this one
  const first = feed.turns;
  $effect(() => {
    if (!mine || feed.turns === first) return;
    ask("feed", "who", uid).then(({ value, why }) => {
      if (!why && card) Object.assign(card, { followers: value[8], following: value[9] });
    });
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
    const was = feed.follows[uid];
    if (!(await hideAuthor(uid, !card.away))) return;
    card.away = !card.away;
    if (card.away && was) card.followers -= 1;
  }
</script>

<Page {onback}>
  <div class="who">
    {#if ring}<button class="press" onclick={() => openStories(uid)} aria-label={t("story_of", name)}><Ring {name} {picture} size={112} look={ring.fresh ? (ring.close ? "close" : "new") : "seen"} /></button>{:else}<Avatar {name} {picture} size={112} />{/if}
    <h2>{name || t("feed_nobody")}{#if card?.private || (mine && feed.me.private)}<i><Icon name="lock" size={19} width={2} /></i>{/if}</h2>
    {#if about}<p>{about}</p>{/if}
    {#if card?.back}<small>{t("feed_follows_you")}</small>{/if}
  </div>
  {#if stats}
    <div class="stats">
      {#each stats as [label, count, side] (label)}
        <svelte:element this={side ? "button" : "div"} class:press={side && !locked} role={side ? undefined : "group"} disabled={side && locked ? true : undefined} onclick={side ? () => onpeople(side, name) : undefined}><b>{short(count, t("date_locale"))}</b><span class="cut">{t(label)}</span></svelte:element>
      {/each}
    </div>
  {/if}
  {#if mine}
    <div class="group own">
      <Row icon="edit" label={t("profile")} go onclick={onedit} />
      {#if can("feedFollow") && can("feedPrivate") && card}<Row icon="lock" label={t("feed_private")} text={t("feed_private_text")} on={feed.me.private === true} onclick={() => (feed.me.private ? (opening = true) : setPrivate(!feed.me.private))} />{/if}
      {#if feed.me.private && can("feedPrivate")}<Row icon="people" label={t("feed_asks")} value={feed.me.asks > 0 ? String(feed.me.asks) : ""} go onclick={onasks} />{/if}
      {#if canClose()}<Row icon="star" label={t("feed_close")} go onclick={onclosest} />{/if}
      <Row icon="hidden" label={t("feed_away")} go onclick={onaway} />
    </div>
  {:else if card?.blocked}<p class="note">{t("feed_blocked")}</p>
  {:else if card}
    <div class="do">
      {#if can("feedFollow") && !card.away}
        <Follow {uid} back={card.back} onchange={(on) => (card.followers += on ? 1 : -1)} />
        <button class="btn press only" onclick={hide} aria-label={t("feed_hide", name || t("feed_nobody"))}><Icon name="hidden" size={21} /></button>
      {:else}<button class="btn press" onclick={hide}><Icon name={card.away ? "eye" : "hidden"} size={20} /><span class="cut">{t(card.away ? "feed_show" : "feed_hide", name || t("feed_nobody"))}</span></button>{/if}
    </div>
  {/if}
  {#if locked}<div class="shut"><Icon name="lock" size={34} width={1.5} /><b>{t("feed_locked")}</b><p>{t("feed_locked_text")}</p></div>
  {:else if !list}<Skeleton rows={3} height={150} />
  {:else}
    <div class="list">
      {#each list as id (id)}<Post post={posts[id]} {onopen} {onwho} {onmenu} {onpicture} {onanswer} />{:else}<p class="note">{t("feed_posts_none")}</p>{/each}
    </div>
    {#if next}<button class="btn press more" onclick={more}>{t("feed_rest")}</button>{/if}
  {/if}
</Page>
{#if opening}<Confirm text={t("feed_open_text")} yes={t("feed_open_do")} bad={false} onyes={() => setPrivate(false)} onclose={() => (opening = false)} />{/if}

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
  h2 i {
    display: inline-grid;
    margin-left: 9px;
    vertical-align: -1px;
    color: var(--tx3);
  }
  .own {
    margin-bottom: 18px;
  }
  .shut {
    display: grid;
    justify-items: center;
    gap: 5px;
    padding: 46px 30px;
    text-align: center;
    color: var(--tx3);
  }
  .shut b {
    margin-top: 9px;
    font: 600 calc(18px * var(--t)) / 1.4 var(--head);
    color: var(--tx);
  }
  .stats {
    display: flex;
    margin-bottom: 16px;
    padding: 6px;
    border-radius: 20px;
    background: var(--card);
    box-shadow: var(--card-hi);
  }
  .stats > :global(*) {
    display: grid;
    flex: 1 1 0;
    gap: 1px;
    min-width: 0;
    padding: 8px 2px;
    border-radius: 15px;
    text-align: center;
  }
  .stats button:disabled {
    opacity: 1;
  }
  .stats button:hover:not(:disabled) {
    background: var(--line);
  }
  .stats b {
    font: 600 calc(19px * var(--t)) / 1.3 var(--head);
  }
  .stats span {
    font-size: calc(13px * var(--t));
    color: var(--tx2);
  }
  .do {
    display: flex;
    gap: 10px;
    margin-bottom: 18px;
  }
  .do > :global(.btn) {
    flex: 1;
  }
  .do .btn {
    min-width: 0;
    padding: 0 12px;
    background: var(--card);
    box-shadow: var(--card-hi);
    font-size: calc(15.5px * var(--t));
  }
  .do .only {
    flex: none;
    width: 58px;
    padding: 0;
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
