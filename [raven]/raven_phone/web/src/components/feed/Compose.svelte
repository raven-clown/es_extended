<script>
  import { onMount } from "svelte";
  import Avatar from "../Avatar.svelte";
  import Icon from "../Icon.svelte";
  import Page from "../Page.svelte";
  import PickPicture from "../PickPicture.svelte";
  import Shots from "./Shots.svelte";
  import Left from "./Left.svelte";
  import { feed, publish } from "../../lib/feed.svelte.js";
  import { photos } from "../../lib/photos.svelte.js";
  import { can, phone, say, t } from "../../lib/phone.svelte.js";

  let { onback, ondone } = $props();
  let picking = $state(false);
  let busy = $state(false);
  let box = $state();
  const { length, pictures: most } = phone.cfg.feed;
  const draft = feed.draft;
  const ready = $derived((draft.text.trim() || draft.pictures.length) && !busy);
  const grow = () => {
    box.style.height = "0px";
    box.style.height = `${box.scrollHeight}px`;
  };
  onMount(() => {
    box.focus();
    grow();
  });

  function add(name) {
    if (!name || draft.pictures.some((p) => p.name === name) || draft.pictures.length >= most) return;
    const { width, height } = photos.list?.find((p) => p.name === name) || { width: 1, height: 1 };
    draft.pictures.push({ name, width, height });
  }
  async function send() {
    if (!ready) return;
    busy = true;
    const id = await publish(draft.text, draft.pictures.map((p) => p.name));
    busy = false;
    if (!id) return;
    feed.draft = { text: "", pictures: [] };
    say(t("feed_posted"));
    ondone();
  }
</script>

<Page title={t("feed_new")} {onback}>
  {#snippet foot()}
    <div class="do">
      {#if can("feedPictures") && most > 0}<button class="rnd bar press" onclick={() => (picking = true)} disabled={draft.pictures.length >= most} aria-label={t("feed_picture_add")}><Icon name="photo" size={24} /></button>{/if}
      <Left {length} text={draft.text} />
      <button class="btn main press" onclick={send} disabled={!ready}>{t("feed_post")}</button>
    </div>
  {/snippet}
  <div class="who"><Avatar name={phone.me.name} picture={phone.me.picture} size={46} /><span><b class="cut">{phone.me.name}</b><small>{t("feed_seen")}</small></span></div>
  <textarea bind:this={box} bind:value={draft.text} oninput={grow} rows="4" maxlength={length} placeholder={t("feed_text")}></textarea>
  {#if draft.pictures.length}<Shots pictures={draft.pictures} ondrop={(i) => draft.pictures.splice(i, 1)} />{/if}
</Page>
{#if picking}<PickPicture onclose={() => (picking = false)} onpick={add} />{/if}

<style>
  .who {
    display: flex;
    align-items: center;
    gap: 12px;
    padding: 4px 4px 0;
  }
  .who span {
    min-width: 0;
  }
  b {
    display: block;
    font: 600 calc(16.5px * var(--t)) / 1.4 var(--head);
  }
  small {
    display: block;
    font-size: calc(13.5px * var(--t));
    color: var(--tx2);
  }
  textarea {
    display: block;
    min-height: 120px;
    padding: 18px 6px 14px;
    font: 500 calc(24px * var(--t)) / 1.42 var(--head);
  }
  .do {
    display: flex;
    align-items: center;
    gap: 12px;
  }
  .do .rnd {
    width: 52px;
    height: 52px;
  }
  .btn {
    margin-left: auto;
    min-width: 132px;
  }
</style>
