<script>
  import { untrack } from "svelte";
  import Avatar from "../components/Avatar.svelte";
  import Confirm from "../components/Confirm.svelte";
  import Empty from "../components/Empty.svelte";
  import Icon from "../components/Icon.svelte";
  import Page from "../components/Page.svelte";
  import Row from "../components/Row.svelte";
  import Segment from "../components/Segment.svelte";
  import Sheet from "../components/Sheet.svelte";
  import Away from "../components/feed/Away.svelte";
  import Asks from "../components/feed/Asks.svelte";
  import Close from "../components/feed/Close.svelte";
  import Compose from "../components/feed/Compose.svelte";
  import People from "../components/feed/People.svelte";
  import Person from "../components/feed/Person.svelte";
  import Post from "../components/feed/Post.svelte";
  import Thread from "../components/feed/Thread.svelte";
  import View from "../components/feed/View.svelte";
  import Bar from "../components/story/Bar.svelte";
  import Make from "../components/story/Make.svelte";
  import Show from "../components/story/Show.svelte";
  import Profile from "./Profile.svelte";
  import { copyText } from "../lib/copy.js";
  import { alive, dropPost, feed, follow, hideAuthor, leaveFeed, loadFeed, loadNear, lookAgain, moreFeed, posts, reportPost } from "../lib/feed.svelte.js";
  import { drop } from "../lib/motion.js";
  import { loadBar, openStories, stories } from "../lib/stories.svelte.js";
  import { can, phone, say, t } from "../lib/phone.svelte.js";

  let { active } = $props();
  // Pages on top of the list: { kind, id }
  let stack = $state([]);
  let menu = $state(null);
  let asking = $state(null);
  let view = $state(null);
  let list = $state();

  const here = $derived(active && phone.shown && !phone.locked);
  const near = $derived(feed.tab === "near" && can("feedFollow"));
  const shown = $derived(near ? feed.near : feed);
  const ids = $derived(shown.ids && alive(shown.ids));
  const reload = () => (near ? loadNear() : loadFeed());
  // Following somebody empties the list of their posts, it is read when somebody looks at it
  $effect(() => {
    if (near && here && !feed.near.ids && !feed.near.failed) untrack(() => loadNear());
  });

  let seen = false;
  $effect(() => {
    if (here && !seen) untrack(() => (lookAgain(), loadBar()));
    seen = here;
  });
  let was = false;
  $effect(() => {
    if (was && !active) leaveFeed();
    was = active;
  });
  $effect(() => {
    if (stack.at(-1)?.kind !== "post") feed.root = null;
  });
  $effect(() => {
    if (phone.go?.id !== "feed") return;
    const { page, data } = $state.snapshot(phone.go);
    phone.go = null;
    menu = view = stories.open = null;
    stack = [];
    if (page === "post" && data?.id) open("post", data.id);
    if (page === "who" && data?.id) open("who", data.id);
    if (page === "asks") open("asks");
    if (page === "new") open("new");
    if (page === "story") open("story", null, { picture: data });
    if (page === "mine") loadBar().then(() => openStories(phone.me.uid));
  });

  let turn = 0;
  function open(kind, id = null, more = {}) {
    const top = stack.at(-1);
    if (top && top.kind === kind && top.id === id) return;
    stack.push({ kind, id, key: ++turn, ...more });
  }
  const back = (key) => (stack = stack.filter((p) => p.key < key));
  const acts = {
    onwho: (uid) => open("who", uid),
    onmenu: (post) => (menu = post),
    onpicture: (pictures, at) => (view = { pictures, at }),
  };
  const thread = (post) => open("post", post.id);
  const answer = (post) => open("post", post.id, { write: post.id });

  const upTo = () => list?.closest(".scroll")?.scrollTo({ top: 0, behavior: "smooth" });
  async function fresh() {
    upTo();
    loadBar();
    await reload();
  }
  // The next posts come before the end of the list is reached
  function further(node) {
    const eye = new IntersectionObserver((seen) => seen[0].isIntersecting && (near ? loadNear(true) : moreFeed()), { root: node.closest(".scroll"), rootMargin: "500px" });
    eye.observe(node);
    return { destroy: () => eye.disconnect() };
  }
  function choose(tab) {
    feed.tab = tab;
    list?.closest(".scroll")?.scrollTo({ top: 0 });
  }
  const shut = (run) => () => {
    const post = menu;
    menu = null;
    run(post);
  };
  const own = $derived(menu?.author === phone.me.uid);
</script>

<Page title={t("app_feed")}>
  {#snippet right()}
    <button class="rnd bar press" style="width:46px;height:46px" onclick={fresh} disabled={shown.busy} aria-label={t("feed_refresh")}><Icon name="again" size={22} width={2} /></button>
    <button class="press" onclick={() => open("who", phone.me.uid)} aria-label={t("feed_mine")}><Avatar name={phone.me.name} picture={phone.me.picture} size={46} /></button>
  {/snippet}
  {#snippet foot()}
    {#if ids}<button class="say bar press" onclick={() => open("new")}><Avatar name={phone.me.name} picture={phone.me.picture} size={36} /><span class="cut">{feed.draft.text.trim() || t("feed_write")}</span><i class="rnd blue"><Icon name="edit" size={20} width={2} /></i></button>{/if}
  {/snippet}
  <div class="list" bind:this={list}>
    {#if can("stories")}{#if stories.bar}<Bar onnew={() => open("story")} />{:else}<i class="ghosts">{#each { length: 5 } as _, i (i)}<i class="wait" style:animation-delay="{i * 80}ms"></i>{/each}</i>{/if}{/if}
    {#if can("feedFollow")}<Segment options={[{ value: "all", label: t("feed_all") }, { value: "near", label: t("feed_follows") }]} value={near ? "near" : "all"} onchange={choose} />{/if}
    {#if shown.failed}<Empty icon="chat" title={t("no_answer")}><button class="btn press" onclick={reload}>{t("try_again")}</button></Empty>
    {:else if !ids}{#each [150, 330, 130, 190] as height, i (i)}<i class="wait" style:height="{height}px" style:animation-delay="{i * 80}ms"></i>{/each}
    {:else}
      {#each ids as id (id)}<Post post={posts[id]} listed {...acts} onopen={thread} onanswer={answer} />{:else}<Empty icon={near ? "people" : "chat"} title={t(near ? "feed_follows_none" : "feed_none")} text={t(near ? "feed_follows_none_text" : "feed_none_text")} />{/each}
      {#if shown.next}{#key shown.next}<i class="wait" style="height:120px" use:further></i>{/key}{/if}
    {/if}
  </div>
</Page>
{#if feed.fresh > 0 && !near && !stack.length}<button class="fresh blue press" onclick={fresh} transition:drop={{}}><Icon name="up" size={17} width={2.4} />{t("feed_fresh", feed.fresh)}</button>{/if}

{#each stack as p, i (p.key)}
  {#if p.kind === "post"}<Thread id={p.id} write={p.write} top={i === stack.length - 1} onback={() => back(p.key)} {...acts} />
  {:else if p.kind === "who"}<Person uid={p.id} onback={() => back(p.key)} {...acts} onopen={thread} onanswer={answer} onedit={() => open("me")} onaway={() => open("away")} onpeople={(start, name) => open("people", p.id, { start, name })} onclosest={() => open("close")} onasks={() => open("asks")} />
  {:else if p.kind === "people"}<People uid={p.id} name={p.name} start={p.start} onback={() => back(p.key)} onwho={acts.onwho} />
  {:else if p.kind === "away"}<Away onback={() => back(p.key)} onwho={acts.onwho} />
  {:else if p.kind === "close"}<Close onback={() => back(p.key)} />
  {:else if p.kind === "asks"}<Asks onback={() => back(p.key)} onwho={acts.onwho} />
  {:else if p.kind === "story"}<Make picture={p.picture} onback={() => back(p.key)} onfriends={() => open("close")} />
  {:else if p.kind === "me"}<Profile onback={() => back(p.key)} />
  {:else}<Compose onback={() => back(p.key)} ondone={() => { back(p.key); upTo(); }} onfriends={() => open("close")} />{/if}
{/each}

{#if menu}
  <Sheet onclose={() => (menu = null)}>
    <div class="group">
      {#if menu.body}<Row icon="copy" label={t("chat_copy")} onclick={shut((post) => { copyText(post.body); say(t("copied")); })} />{/if}
      {#if !own}
        {#if can("feedFollow")}<Row icon={feed.follows[menu.author] ? "minus" : "plus"} label={t(feed.asked[menu.author] ? "feed_asked_one" : feed.follows[menu.author] ? "feed_unfollow_one" : "feed_follow_one", menu.name || t("feed_nobody"))} onclick={shut((post) => follow(post.author, !feed.follows[post.author] && !feed.asked[post.author]))} />{/if}
        <Row icon="hidden" label={t("feed_hide", menu.name || t("feed_nobody"))} text={t("feed_hide_text")} onclick={shut((post) => hideAuthor(post.author, true))} />
        {#if can("feedReport")}<Row icon="flag" label={t("feed_report")} text={t("feed_report_text")} onclick={shut((post) => reportPost(post.id))} />{/if}
      {/if}
      {#if own || feed.staff}<Row icon="trash" bad label={t("feed_delete")} onclick={shut((post) => (asking = post))} />{/if}
    </div>
  </Sheet>
{/if}
{#if asking}<Confirm text={t(asking.root ? "feed_delete_answer" : "feed_delete_text")} yes={t("delete")} onyes={() => dropPost(asking.id)} onclose={() => (asking = null)} />{/if}
{#if stories.open}<Show {here} onclose={() => (stories.open = null)} onwho={acts.onwho} />{/if}
{#if view}<View pictures={view.pictures} start={view.at} onclose={() => (view = null)} />{/if}

<style>
  .list {
    display: grid;
    grid-template-columns: minmax(0, 1fr);
    gap: 12px;
  }
  .wait {
    display: block;
    border-radius: 20px;
    background: var(--card);
    animation: wait 1000ms ease-in-out infinite;
  }
  @keyframes wait {
    50% {
      opacity: 0.5;
    }
  }
  .ghosts {
    display: flex;
    gap: 16px;
    padding: 6px 4px;
  }
  .ghosts .wait {
    width: 74px;
    height: 74px;
    border-radius: 50%;
  }
  .say {
    display: flex;
    align-items: center;
    gap: 12px;
    width: 100%;
    height: 58px;
    padding: 0 8px 0 11px;
    border-radius: 29px;
    color: var(--tx2);
  }
  .say span {
    flex: 1;
  }
  .say i {
    width: 42px;
    height: 42px;
  }
  .fresh {
    position: absolute;
    top: 132px;
    left: 50%;
    z-index: 2;
    display: flex;
    align-items: center;
    gap: 7px;
    height: 40px;
    padding: 0 17px 0 13px;
    margin-left: -64px;
    border-radius: 20px;
    font: 600 calc(15px * var(--t)) / 1 var(--head);
    box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.35), 0 14px 24px -12px rgba(0, 0, 0, 0.6);
  }
</style>
