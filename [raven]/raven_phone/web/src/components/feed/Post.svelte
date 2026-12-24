<script>
  import Avatar from "../Avatar.svelte";
  import Icon from "../Icon.svelte";
  import Shots from "./Shots.svelte";
  import { mark } from "../../lib/feed.svelte.js";
  import { can, phone, t } from "../../lib/phone.svelte.js";
  import { audienceIcon, audienceName } from "./audience.js";
  import { ago, isLoud, LIKE, REPOST, short } from "../../lib/post.js";

  let { post, listed = false, whole = false, onopen = null, onwho, onmenu, onanswer, onpicture } = $props();
  const minute = $derived(Math.floor(phone.now / 30000) * 30000);
  const when = $derived.by(() => {
    const far = ago(post.at, Math.max(minute, post.at));
    if (far) return t(...far);
    return new Date(post.at).toLocaleDateString(t("date_locale"), { day: "numeric", month: "short" });
  });
  const exact = $derived(new Date(post.at).toLocaleString(t("date_locale"), { day: "numeric", month: "short", hour: "2-digit", minute: "2-digit" }));
  const name = $derived(post.name || t("feed_nobody"));
  const count = (n) => (n ? short(n, t("date_locale")) : "");
  const answers = $derived(can("feedReplies"));
  let hit = $state(false);
  const like = () => {
    hit = true;
    mark(post.id, LIKE);
  };
  const stop = (run) => (e) => {
    e.stopPropagation();
    run();
  };
</script>

<article class:answer={post.root} class:open={onopen} onclick={() => onopen?.(post)}>
  {#if listed && post.by}<p class="by cut"><Icon name="repost" size={16} width={2} />{t("feed_by", post.by)}</p>{/if}
  <header>
    <button class="press" onclick={stop(() => onwho(post.author))} aria-label={name}><Avatar name={post.name} picture={post.picture} size={post.root ? 38 : 46} /></button>
    <span><b class="cut">{name}</b><small class="cut">{whole ? exact : when}{#if post.audience && !post.root}<em title={t(audienceName(post.audience))}><Icon name={audienceIcon(post.audience)} size={15} width={2} /></em>{/if}{#if post.to}<i>{t("feed_to", post.to)}</i>{/if}</small></span>
    <button class="dots press" onclick={stop(() => onmenu(post))} aria-label={t("feed_more")}><Icon name="more" size={23} width={2.6} /></button>
  </header>
  {#if post.body}<p class="text" class:loud={isLoud(post)}>{post.body}</p>{/if}
  {#if post.pictures.length}<div class="pics"><Shots pictures={post.pictures} onopen={(i) => onpicture(post.pictures, i)} /></div>{/if}
  <footer>
    {#if can("feedLikes")}<button class="press" class:liked={post.liked} onclick={stop(like)} aria-label={t(post.liked ? "feed_unlike" : "feed_like")}>{#key post.liked}<i class:beat={hit && post.liked}><Icon name="heart" size={21} solid={post.liked} /></i>{/key}{count(post.likes)}</button>{/if}
    {#if answers}<button class="press" onclick={stop(() => onanswer(post))} aria-label={t("feed_answer")}><i><Icon name="chat" size={21} /></i>{count(post.replies)}</button>{/if}
    {#if can("feedReposts") && !post.root && !post.audience && (post.author !== phone.me.uid || post.reposts > 0)}<button class="press" class:again={post.reposted} disabled={post.author === phone.me.uid} onclick={stop(() => mark(post.id, REPOST))} aria-label={t("feed_repost")}><i><Icon name="repost" size={21} width={post.reposted ? 2.3 : 1.8} /></i>{count(post.reposts)}</button>{/if}
  </footer>
</article>

<style>
  article {
    position: relative;
    padding: 15px 16px 11px;
    border-radius: 20px;
    background: var(--card);
    box-shadow: var(--card-hi);
  }
  article.open {
    cursor: pointer;
  }
  article.answer {
    padding: 14px 2px 10px 0;
    border-radius: 0;
    background: none;
    box-shadow: none;
  }
  article.answer .text,
  article.answer .pics {
    margin-left: 50px;
  }
  article.answer footer {
    margin-left: 39px;
  }
  .by {
    display: flex;
    align-items: center;
    gap: 7px;
    margin: -2px 0 9px 2px;
    font-size: calc(13.5px * var(--t));
    color: var(--tx2);
  }
  header {
    display: flex;
    align-items: center;
    gap: 12px;
  }
  header span {
    flex: 1;
    min-width: 0;
  }
  b {
    display: block;
    font: 600 calc(16.5px * var(--t)) / 1.4 var(--head);
  }
  small {
    display: block;
    font-size: calc(13.5px * var(--t));
    line-height: 1.4;
    color: var(--tx2);
  }
  small i {
    margin-left: 9px;
    font-style: normal;
    color: var(--link);
  }
  small em {
    display: inline-grid;
    margin-left: 8px;
    vertical-align: -2px;
    color: var(--tx3);
  }
  .dots {
    display: grid;
    place-items: center;
    width: 38px;
    height: 38px;
    margin-right: -8px;
    color: var(--tx3);
  }
  .text {
    margin-top: 10px;
    font-size: calc(16.5px * var(--t));
    line-height: 1.55;
    white-space: pre-wrap;
    overflow-wrap: anywhere;
  }
  .answer .text {
    margin-top: 3px;
  }
  .text.loud {
    font: 500 calc(24px * var(--t)) / 1.42 var(--head);
    letter-spacing: -0.2px;
  }
  .pics {
    margin-top: 12px;
  }
  footer {
    display: flex;
    gap: 6px;
    margin: 9px 0 0 -10px;
  }
  footer:empty {
    display: none;
  }
  footer button {
    display: flex;
    align-items: center;
    gap: 7px;
    min-width: 62px;
    height: 38px;
    padding: 0 11px;
    border-radius: 13px;
    font-size: calc(14.5px * var(--t));
    font-weight: 500;
    color: var(--tx2);
  }
  footer button:disabled {
    opacity: 1;
  }
  footer button:hover:not(:disabled) {
    background: var(--line);
  }
  footer i {
    display: grid;
  }
  .liked {
    color: #ff5a86;
  }
  .again {
    color: var(--ok);
  }
  .beat {
    animation: beat var(--dur) var(--ease);
  }
  @keyframes beat {
    from {
      transform: scale(0.5);
      opacity: 0.3;
    }
  }
</style>
