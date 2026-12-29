<script>
  import { onDestroy, untrack } from "svelte";
  import Confirm from "../Confirm.svelte";
  import Icon from "../Icon.svelte";
  import Row from "../Row.svelte";
  import Sheet from "../Sheet.svelte";
  import Avatar from "../Avatar.svelte";
  import Card from "./Card.svelte";
  import Seen from "./Seen.svelte";
  import { awake } from "../../lib/awake.js";
  import { filled } from "../../lib/bar.js";
  import { drag } from "../../lib/drag.js";
  import { feed, hideAuthor } from "../../lib/feed.svelte.js";
  import { pop } from "../../lib/motion.js";
  import { holdMusic, strength } from "../../lib/music.svelte.js";
  import { can, darkens, phone, t } from "../../lib/phone.svelte.js";
  import { ago } from "../../lib/post.js";
  import { lasts, startAt, turn } from "../../lib/story.js";
  import { dropStory, heartStory, loadStories, reportStory, ringOf, seeStory, stories } from "../../lib/stories.svelte.js";
  import { tube } from "../../lib/tube.js";
  import { audienceIcon } from "../feed/audience.js";

  let { here, onclose, onwho } = $props();
  const TICK = 50;
  let node = $state();
  let list = $state(null);
  let at = $state(0);
  let time = $state(0);
  let seen_ = $state(false);
  let sung = $state(false);
  let held = $state(false);
  let sheet = $state(null);
  const uid = $derived(stories.open.people[stories.open.at]);
  const mine = $derived(uid === phone.me.uid);
  const story = $derived(list?.[at] || null);
  const who = $derived(mine ? phone.me : ringOf(uid) || {});
  const runs = $derived(here && !!story && seen_ && sung && !held && !sheet);
  const when = $derived(story ? ago(story.at, Math.max(phone.now, story.at)) : null);

  let asked = 0;
  $effect(() => {
    const id = uid;
    untrack(async () => {
      const turn_ = ++asked;
      list = null;
      const got = await loadStories(id);
      if (turn_ !== asked) return;
      if (!got.length) return person(1);
      list = stories.of[id];
      at = id === phone.me.uid ? 0 : startAt(got);
    });
  });

  // Every story starts anew, with its own song
  let song = null;
  let wait = null;
  function quiet() {
    clearTimeout(wait);
    song?.close();
    song = null;
  }
  $effect(() => {
    const { id } = story || {};
    untrack(() => {
      quiet();
      time = 0;
      seen_ = !story?.picture;
      sung = !story?.song;
      holdMusic("story", !!story?.song);
      if (!id) return;
      seeStory(uid, story);
      if (!story.song) return;
      const go = () => (sung = true);
      song = tube({ onplay: go, onbad: go });
      song.volume(strength(phone.device.volume));
      song.load(story.song.id, story.song.start);
      // Without an answer of the site it goes on without the song
      wait = setTimeout(go, 6000);
    });
  });
  $effect(() => {
    const volume = strength(phone.device.volume);
    song?.volume(volume);
  });
  let ran = false;
  $effect(() => {
    if (runs === ran) return;
    ran = runs;
    if (!song || !sung) return;
    if (runs) song.play();
    else song.pause();
  });
  $effect(() => {
    if (!runs) return;
    const beat = setInterval(() => {
      time += TICK;
      if (time >= lasts(story, phone.cfg.stories.seconds)) go(1);
    }, TICK);
    return () => clearInterval(beat);
  });
  $effect(() => {
    if (!here) onclose();
  });
  onDestroy(() => {
    asked += 1;
    quiet();
    holdMusic("story", false);
  });

  function person(by) {
    const next = stories.open.at + by;
    if (next >= stories.open.people.length) return onclose();
    if (next < 0) return (time = 0);
    stories.open.at = next;
  }
  function go(by) {
    const to = turn(at, list?.length || 0, by);
    if (to.person) person(to.person);
    else at = to.at;
  }

  let from = 0;
  const pull = {
    start(e) {
      if (e.target.closest("button, .hold")) return false;
      const box = node.getBoundingClientRect();
      from = (e.clientX - box.left) / box.width;
      return (held = true);
    },
    end(by, { moved, speed }) {
      held = false;
      if (moved && by.y > 90) onclose();
      else if (moved && Math.abs(by.x) > 70) person(by.x < 0 ? 1 : -1);
      else if (!moved && speed < 300) go(from < 0.32 ? -1 : 1);
    },
  };
  function key(e) {
    if (!awake(node) || sheet) return;
    if (e.key === "ArrowRight") go(1);
    else if (e.key === "ArrowLeft") go(-1);
    else if (e.key === "Escape") {
      e.stopPropagation();
      onclose();
    }
  }
  async function drop() {
    const id = uid;
    if (!(await dropStory(id, story))) return;
    list = stories.of[id];
    if (!list.length) return onclose();
    at = Math.min(at, list.length - 1);
  }
  const shut = (run) => () => {
    sheet = null;
    run();
  };
</script>

<svelte:window onkeydowncapture={key} />
<div class="show" bind:this={node} use:darkens={"feed"} use:drag={pull} transition:pop={{}}>
  {#if story}{#key story.id}<Card {story} onready={() => (seen_ = true)} />{/key}{/if}
  <i class="top"></i><i class="low"></i>
  <div class="steps" aria-hidden="true">{#each list || [0] as one, i (one.id || i)}<i><b style:transform="{filled(i < at ? 1 : i > at || !story ? 0 : time / lasts(story, phone.cfg.stories.seconds))}"></b></i>{/each}</div>
  <header>
    <button class="who press" onclick={() => { onclose(); onwho(uid); }}>
      <Avatar name={who.name || ""} picture={who.picture || null} size={42} />
      <span><b class="cut">{mine ? t("story_own") : who.name || t("feed_nobody")}</b>{#if when}<small>{t(...when)}{#if story.audience}<Icon name={audienceIcon(story.audience)} size={15} width={2.1} />{/if}</small>{/if}</span>
    </button>
    {#if story}<button class="rnd press" onclick={() => (sheet = "menu")} aria-label={t("feed_more")}><Icon name="more" size={25} width={2.6} /></button>{/if}
    <button class="rnd press" onclick={onclose} aria-label={t("back")}><Icon name="x" size={25} width={2.1} /></button>
  </header>
  {#if story}
    <footer>
      {#if mine && can("storySeen")}<button class="gd seen press" onclick={() => (sheet = "seen")}><Icon name="eye" size={21} />{t("story_seen", story.count)}{#if story.hearts > 0 && can("storyHearts")}<Icon name="heart" size={18} solid />{story.hearts}{/if}</button>
      {:else if !mine && can("storyHearts")}<button class="rnd gd heart press" class:on={story.liked} onclick={() => heartStory(story)} aria-pressed={story.liked} aria-label={t(story.liked ? "story_unheart" : "story_heart")}>{#key story.liked}<i><Icon name="heart" size={29} solid={story.liked} /></i>{/key}</button>{/if}
    </footer>
  {/if}
  {#if sheet === "menu"}
    <div class="hold"><Sheet onclose={() => (sheet = null)}>
      <div class="group">
        {#if !mine}
          <Row icon="hidden" label={t("feed_hide", who.name || t("feed_nobody"))} text={t("feed_hide_text")} onclick={shut(async () => { const id = uid; if (await hideAuthor(id, true)) { stories.bar = stories.bar?.filter((one) => one.uid !== id); onclose(); } })} />
          {#if can("feedReport")}<Row icon="flag" label={t("feed_report")} text={t("story_report_text")} onclick={shut(() => reportStory(story))} />{/if}
        {/if}
        {#if mine || feed.staff}<Row icon="trash" bad label={t("story_delete")} onclick={() => (sheet = "drop")} />{/if}
      </div>
    </Sheet></div>
  {:else if sheet === "drop"}<div class="hold"><Confirm text={t("story_delete_text")} yes={t("delete")} onyes={drop} onclose={() => (sheet = null)} /></div>
  {:else if sheet === "seen"}<div class="hold"><Seen id={story.id} count={story.count} onclose={() => (sheet = null)} onwho={(id) => { onclose(); onwho(id); }} /></div>{/if}
</div>

<style>
  .show {
    position: absolute;
    inset: 0;
    z-index: 9;
    overflow: hidden;
    color: #fff;
    background: #07080c;
    cursor: pointer;
    touch-action: none;
  }
  .hold {
    color: var(--tx);
    cursor: default;
  }
  .top,
  .low {
    position: absolute;
    left: 0;
    right: 0;
    top: 0;
    height: 190px;
    background: linear-gradient(rgba(4, 6, 10, 0.62), transparent);
    pointer-events: none;
  }
  .low {
    top: auto;
    bottom: 0;
    height: 170px;
    background: linear-gradient(transparent, rgba(4, 6, 10, 0.55));
  }
  .steps {
    position: absolute;
    left: 20px;
    right: 20px;
    top: 62px;
    display: flex;
    gap: 4px;
  }
  .steps i {
    flex: 1;
    height: 3.5px;
    border-radius: 2px;
    overflow: hidden;
    background: rgba(255, 255, 255, 0.32);
  }
  .steps b {
    display: block;
    height: 100%;
    border-radius: 2px;
    background: #fff;
  }
  header {
    position: absolute;
    left: 16px;
    right: 12px;
    top: 76px;
    display: flex;
    align-items: center;
  }
  header .rnd {
    width: 44px;
    height: 44px;
  }
  .who {
    display: flex;
    flex: 1;
    align-items: center;
    gap: 11px;
    min-width: 0;
    text-align: left;
  }
  .who span {
    min-width: 0;
  }
  .who b {
    display: block;
    font: 600 calc(16.5px * var(--t)) / 1.35 var(--head);
  }
  small {
    display: flex;
    align-items: center;
    gap: 7px;
    font-size: calc(13.5px * var(--t));
    line-height: 1.4;
    color: rgba(255, 255, 255, 0.8);
  }
  footer {
    position: absolute;
    left: 20px;
    right: 20px;
    bottom: 42px;
    display: flex;
    justify-content: flex-end;
  }
  .seen {
    display: flex;
    align-items: center;
    gap: 9px;
    height: 50px;
    margin-right: auto;
    padding: 0 20px 0 16px;
    border-radius: 25px;
    font-weight: 500;
    font-size: calc(15.5px * var(--t));
  }
  .heart {
    width: 60px;
    height: 60px;
  }
  .heart i {
    display: grid;
    animation: beat var(--dur) var(--ease);
  }
  .heart.on {
    color: #ff5a86;
  }
  @keyframes beat {
    from {
      transform: scale(0.6);
      opacity: 0.4;
    }
  }
</style>
