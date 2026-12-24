<script>
  import { onMount, tick, untrack } from "svelte";
  import Icon from "../Icon.svelte";
  import Page from "../Page.svelte";
  import PickPicture from "../PickPicture.svelte";
  import Shots from "./Shots.svelte";
  import Skeleton from "../Skeleton.svelte";
  import Post from "./Post.svelte";
  import { alive, feed, keep, keepAll, posts, publish } from "../../lib/feed.svelte.js";
  import { fold } from "../../lib/motion.js";
  import { ask } from "../../lib/nui.js";
  import { photos } from "../../lib/photos.svelte.js";
  import { can, complain, phone, t } from "../../lib/phone.svelte.js";
  import { join, newest } from "../../lib/post.js";

  let { id, top, write = null, onback, onwho, onmenu, onpicture } = $props();
  let root = $state(id);
  let ids = $state(null);
  let next = $state(false);
  let to = $state(null);
  let text = $state("");
  let pictures = $state([]);
  let picking = $state(false);
  let busy = $state(false);
  let box = $state();
  const { length, pictures: most } = phone.cfg.feed;
  const post = $derived(posts[root]);
  const list = $derived(ids && alive(ids));
  // The newest answer the server told. The own one that was just sent can be newer than answers nobody loaded yet
  let told = 0;

  async function load(after = null) {
    const { value, why } = await ask("feed", "thread", root, after);
    if (why) {
      complain(why);
      if (!ids) onback();
      return;
    }
    root = keep(value[0]);
    const got = keepAll(value[1]);
    told = newest(got, after || 0);
    ids = join(after ? ids : [], got).sort((a, b) => a - b);
    next = value[2];
    feed.staff = value[3];
  }
  onMount(async () => {
    await load();
    if (write && posts[write]) answer(posts[write]);
  });
  $effect(() => {
    if (top) feed.root = root;
  });
  // Somebody answered while this is on the screen
  let poke = feed.poke;
  $effect(() => {
    if (feed.poke === poke) return;
    poke = feed.poke;
    if (top) untrack(() => ids && !next && load(told || null));
  });
  $effect(() => {
    if (post?.gone) onback();
  });

  async function answer(one) {
    to = one.root ? one.id : null;
    await tick();
    box?.focus();
  }
  function add(name) {
    if (!name || pictures.some((p) => p.name === name)) return;
    const { width, height } = photos.list?.find((p) => p.name === name) || { width: 1, height: 1 };
    pictures.push({ name, width, height });
  }
  async function send() {
    if (busy || (!text.trim() && !pictures.length)) return;
    busy = true;
    const made = await publish(text, pictures.map((p) => p.name), to || root);
    busy = false;
    if (!made) return;
    ids = join(ids || [], [made]);
    text = "";
    pictures = [];
    to = null;
    await tick();
    grow();
    document.getElementById(`post-${made}`)?.scrollIntoView({ block: "center", behavior: "smooth" });
  }
  function grow() {
    if (!box) return;
    box.style.height = "26px";
    box.style.height = `${Math.min(108, box.scrollHeight)}px`;
  }
  const keys = (e) => {
    if (e.key !== "Enter" || e.shiftKey || e.isComposing) return;
    e.preventDefault();
    send();
  };
</script>

{#snippet write_()}
  {#if to && posts[to]}<div transition:fold={{}}><p class="to bar"><span class="cut">{t("feed_answer_to", posts[to].name || t("feed_nobody"))}</span><button onclick={() => (to = null)} aria-label={t("cancel")}><Icon name="x" size={18} width={2.1} /></button></p></div>{/if}
  {#if pictures.length}<div class="pics" transition:fold={{}}><Shots {pictures} ondrop={(i) => pictures.splice(i, 1)} /></div>{/if}
  <div class="write">
    {#if can("feedPictures") && most > 0}<button class="rnd bar press" onclick={() => (picking = true)} disabled={pictures.length >= most} aria-label={t("feed_picture_add")}><Icon name="photo" size={23} /></button>{/if}
    <label class="bar"><textarea rows="1" bind:this={box} bind:value={text} oninput={grow} onkeydown={keys} maxlength={length} placeholder={t("feed_answer")}></textarea></label>
    <button class="rnd blue press" onclick={send} disabled={busy || (!text.trim() && !pictures.length)} aria-label={t("feed_answer")}><Icon name="up" size={24} width={2.4} /></button>
  </div>
{/snippet}

<Page title={t("feed_thread")} {onback} foot={can("feedReplies") ? write_ : null}>
  {#if post}<Post {post} whole {onwho} {onmenu} {onpicture} onanswer={answer} />{:else}<Skeleton rows={1} height={210} />{/if}
  {#if !list}
    <div style="margin-top:14px"><Skeleton rows={3} height={74} /></div>
  {:else if list.length}
    <h3 class="lead">{t("feed_answers")}</h3>
    {#each list as one (one)}<div class="one" id="post-{one}"><Post post={posts[one]} {onwho} {onmenu} {onpicture} onanswer={answer} /></div>{/each}
    {#if next}<button class="btn press more" onclick={() => load(next)}>{t("feed_rest")}</button>{/if}
  {:else if can("feedReplies")}<p class="none">{t("feed_answers_none")}</p>{/if}
</Page>
{#if picking}<PickPicture fit="post" onclose={() => (picking = false)} onpick={add} />{/if}

<style>
  .one {
    padding: 0 6px;
  }
  .one + .one {
    border-top: 1px solid var(--line);
  }
  .lead {
    margin-bottom: 0;
  }
  .none {
    padding: 44px 0;
    text-align: center;
    color: var(--tx2);
  }
  .more {
    width: 100%;
    margin-top: 12px;
  }
  .write {
    display: flex;
    align-items: flex-end;
    gap: 8px;
  }
  .write .rnd {
    width: 48px;
    height: 48px;
  }
  label {
    flex: 1;
    padding: 11px 17px;
    border-radius: 24px;
  }
  textarea {
    display: block;
    height: 26px;
    font-size: calc(16px * var(--t));
    line-height: 26px;
  }
  .to {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 10px;
    margin-bottom: 8px;
    padding: 9px 15px;
    border-radius: 16px;
    font-size: calc(14.5px * var(--t));
  }
  .to button {
    display: grid;
  }
  .pics {
    padding-bottom: 8px;
  }
</style>
