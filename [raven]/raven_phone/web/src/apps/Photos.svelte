<script>
  import { onMount } from "svelte";
  import AddPicture from "../components/AddPicture.svelte";
  import Confirm from "../components/Confirm.svelte";
  import Empty from "../components/Empty.svelte";
  import Icon from "../components/Icon.svelte";
  import Page from "../components/Page.svelte";
  import Row from "../components/Row.svelte";
  import Sheet from "../components/Sheet.svelte";
  import Skeleton from "../components/Skeleton.svelte";
  import { drag } from "../lib/drag.js";
  import { pop } from "../lib/motion.js";
  import { ask } from "../lib/nui.js";
  import { sizeText } from "../lib/sizes.js";
  import { change, complain, phone, pictureUrl, say, t } from "../lib/phone.svelte.js";
  import { added, loadPhotos, photos, removePhoto } from "../lib/photos.svelte.js";

  let { active } = $props();
  let adding = $state(false);
  let at = $state(null);
  let using = $state(false);
  let asking = $state(false);
  let shift = $state(0);
  onMount(loadPhotos);
  $effect(() => {
    if (active && !photos.list) loadPhotos();
  });

  const P = phone.cfg.pictures;
  const one = $derived(at === null ? null : photos.list?.[at]);
  const when = $derived(one ? new Date(one.created * 1000).toLocaleString(t("date_locale"), { day: "numeric", month: "long", hour: "2-digit", minute: "2-digit" }) : "");
  const turn = (by) => (at = Math.min(photos.list.length - 1, Math.max(0, at + by)));
  const key = (e) => {
    if (!active || at === null || using) return;
    if (e.key === "ArrowLeft") turn(-1);
    if (e.key === "ArrowRight") turn(1);
  };

  function wall(values) {
    const name = `p:${one.name}`;
    change(Object.fromEntries(values.map((k) => [k, name])));
    using = false;
    say(t("photo_set"));
  }
  async function profile() {
    using = false;
    const { value, why } = await ask("self", "profile", phone.me.name, phone.me.about, one.name);
    if (why) return complain(why, "");
    Object.assign(phone.me, { picture: one.name, named: value || null });
    say(t("photo_set"));
  }
  async function drop() {
    if (!(await removePhoto(one.name))) return;
    if (!photos.list.length) at = null;
    else turn(0);
  }
</script>

<svelte:window onkeydown={key} />

<Page title={t("app_photos")}>
  {#snippet right()}
    {#if photos.list?.length}<small class="count">{t("photos_count", photos.list.length, P.most)}</small>{/if}
    {#if P.enable}<button class="rnd bar press" style="width:46px;height:46px" onclick={() => (adding = true)} aria-label={t("photo_add")}><Icon name="plus" size={25} width={2} /></button>{/if}
  {/snippet}
  {#if photos.failed}
    <Empty icon="photo" title={t("no_answer")}><button class="btn press" onclick={loadPhotos}>{t("try_again")}</button></Empty>
  {:else if !photos.list}
    <Skeleton rows={12} columns={3} height={144} />
  {:else if !photos.list.length}
    <Empty icon="photo" title={t("photos_none")} text={t("photos_none_text")}>{#if P.enable}<button class="btn main press" onclick={() => (adding = true)}>{t("photo_add")}</button>{/if}</Empty>
  {:else}
    <div class="grid">
      {#each photos.list as p, i (p.name)}<button onclick={() => (at = i)} class:tall={i % 7 === 0}><img src={pictureUrl(p.name, i % 7 !== 0)} alt="" loading="lazy" /></button>{/each}
    </div>
  {/if}
</Page>

{#if one}
  <div class="view" transition:pop={{}} use:drag={{ start: (e) => !e.target.closest("button"), move: (by) => (shift = by.x), end: (by) => { shift = 0; if (Math.abs(by.x) > 70) turn(by.x < 0 ? 1 : -1); else if (by.y > 120) at = null; } }}>
    <img class="full" src={pictureUrl(one.name)} alt="" style:transform="translateX({shift}px)" />
    <div class="top">
      <button class="rnd gd press" onclick={() => (at = null)} aria-label={t("back")}><Icon name="back" size={26} width={2} /></button>
      <span class="gd">{when}<small>{sizeText(one.width, one.height)}</small></span>
      <button class="rnd gd press" onclick={() => (asking = true)} aria-label={t("delete")}><Icon name="trash" size={23} /></button>
    </div>
    <button class="gd use press" onclick={() => (using = true)}>{t("photo_use")}</button>
  </div>
{/if}

{#if using}
  <Sheet title={t("photo_use")} onclose={() => (using = false)}>
    <div class="group">
      <Row icon="lock" label={t("photo_lock")} onclick={() => wall(["lock"])} />
      <Row icon="wall" label={t("photo_home")} onclick={() => wall(["home"])} />
      <Row icon="copy" label={t("photo_both")} onclick={() => wall(["lock", "home"])} />
      <Row icon="user" label={t("photo_profile")} onclick={profile} />
    </div>
  </Sheet>
{/if}
{#if asking}<Confirm text={t("photo_delete")} yes={t("delete")} onyes={drop} onclose={() => (asking = false)} />{/if}
{#if adding}<AddPicture onclose={() => (adding = false)} ondone={(row) => { added(row); adding = false; }} />{/if}

<style>
  .count {
    font-size: 14px;
    color: var(--tx2);
  }
  .grid {
    display: grid;
    grid-template-columns: repeat(3, 1fr);
    grid-auto-rows: 145px;
    grid-auto-flow: dense;
    gap: 3px;
    margin: 0 -16px;
  }
  .grid button {
    overflow: hidden;
    background: var(--card);
  }
  .grid .tall {
    grid-column: span 2;
    grid-row: span 2;
  }
  .grid img {
    width: 100%;
    height: 100%;
    object-fit: cover;
    transition: transform var(--dur) var(--ease);
  }
  .grid button:hover img {
    transform: scale(1.03);
  }
  .view {
    position: absolute;
    inset: 0;
    z-index: 6;
    background: #050609;
  }
  .full {
    position: absolute;
    inset: 0;
    width: 100%;
    height: 100%;
    object-fit: contain;
  }
  .top {
    position: absolute;
    left: 16px;
    right: 16px;
    top: 62px;
    display: flex;
    align-items: center;
    justify-content: space-between;
  }
  .top .rnd {
    width: 48px;
    height: 48px;
  }
  .top span {
    padding: 8px 17px;
    border-radius: 19px;
    font-size: 14.5px;
    font-weight: 500;
    line-height: 1.4;
    text-align: center;
  }
  .top small {
    display: block;
    font-size: 12.5px;
    font-weight: 400;
    opacity: 0.8;
  }
  .use {
    position: absolute;
    left: 50%;
    bottom: 44px;
    height: 50px;
    padding: 0 28px;
    border-radius: 25px;
    font: 600 16.5px var(--head);
    margin-left: -76px;
    min-width: 152px;
    text-align: center;
  }
</style>
