<script>
  import Confirm from "../Confirm.svelte";
  import Icon from "../Icon.svelte";
  import Row from "../Row.svelte";
  import Sheet from "../Sheet.svelte";
  import Editor from "./Editor.svelte";
  import PickAlbum from "./PickAlbum.svelte";
  import SendTo from "./SendTo.svelte";
  import { awake } from "../../lib/awake.js";
  import { drag } from "../../lib/drag.js";
  import { pop } from "../../lib/motion.js";
  import { ask } from "../../lib/nui.js";
  import { sizeText } from "../../lib/sizes.js";
  import { appById, can, change, complain, darkens, phone, pictureUrl, say, t } from "../../lib/phone.svelte.js";
  import { photos, removePhotos, star, starred } from "../../lib/photos.svelte.js";

  // at is the id of the picture that is seen
  let { list, at = $bindable(), onclose, onnew } = $props();
  let layer = $state(null);
  let shift = $state(0);
  let pulling = $state(false);
  let node = $state();
  const index = $derived(list.findIndex((p) => p.id === at));
  // Leaving still shows the picture that was there
  let kept;
  const one = $derived((kept = list[index] || kept));
  const when = $derived(new Date(one.created * 1000).toLocaleString(t("date_locale"), { day: "numeric", month: "long", hour: "2-digit", minute: "2-digit" }));
  const near = $derived([-1, 0, 1].map((by) => ({ by, p: list[index + by] })).filter((n) => n.p));
  const turn = (by) => {
    const next = list[index + by];
    if (next) at = next.id;
  };
  const key = (e) => {
    if (!awake(node) || layer) return;
    if (e.key === "ArrowLeft") turn(-1);
    else if (e.key === "ArrowRight") turn(1);
    else if (e.key === "Escape") {
      e.stopPropagation();
      onclose();
    }
  };
  const pull = {
    start: (e) => !layer && !e.target.closest("button"),
    move: (by) => {
      pulling = true;
      shift = by.x;
    },
    end: (by) => {
      pulling = false;
      shift = 0;
      if (Math.abs(by.x) > 70) turn(by.x < 0 ? 1 : -1);
      else if (by.y > 120) onclose();
    },
  };
  const shut = () => (layer = null);

  function wall(values) {
    change(Object.fromEntries(values.map((k) => [k, `p:${one.name}`])));
    shut();
    say(t("photo_set"));
  }
  async function profile() {
    shut();
    const { name } = one;
    const { value, why } = await ask("self", "profile", phone.me.name, phone.me.about, name);
    if (why) return complain(why, "");
    Object.assign(phone.me, { picture: name, named: value || null });
    say(t("photo_set"));
  }
  async function drop() {
    const next = list[index + 1] || list[index - 1];
    if (!(await removePhotos([one.name]))) return;
    if (next) at = next.id;
    else onclose();
  }
</script>

<svelte:window onkeydowncapture={key} />

<div class="view" bind:this={node} use:darkens={"photos"} transition:pop={{}} use:drag={pull}>
  {#each near as { by, p } (p.id)}<img class:pulling src={pictureUrl(p.name)} alt="" style:transform="translateX({by * 470 + shift}px)" />{/each}
  <div class="top">
    <button class="rnd gd press" onclick={onclose} aria-label={t("back")}><Icon name="back" size={26} width={2} /></button>
    <span class="gd" class:behind={phone.toast}>{when}<small>{sizeText(one.width, one.height)}</small></span>
    <button class="rnd gd press" onclick={() => (layer = "drop")} aria-label={t("delete")}><Icon name="trash" size={23} /></button>
  </div>
  <div class="acts gd">
    {#if can("albums") && photos.shelf}<button class="press" class:on={starred(one.id)} onclick={() => star([one.id], !starred(one.id))} aria-pressed={starred(one.id)}><Icon name="heart" size={25} solid={starred(one.id)} />{t("photo_star")}</button>{/if}
    {#if appById("messages") || appById("feed")}<button class="press" onclick={() => (layer = "send")}><Icon name="send" size={24} />{t("photo_send")}</button>{/if}
    {#if can("edit")}<button class="press" onclick={() => (layer = "edit")}><Icon name="crop" size={24} />{t("photo_edit")}</button>{/if}
    {#if can("albums") && photos.shelf}<button class="press" onclick={() => (layer = "album")}><Icon name="album" size={24} />{t("photo_album")}</button>{/if}
    <button class="press" onclick={() => (layer = "use")}><Icon name="wall" size={24} />{t("photo_use")}</button>
  </div>

  <div class="above">
    {#if layer === "use"}
      <Sheet title={t("photo_use")} onclose={shut}>
        <div class="group">
          <Row icon="lock" label={t("photo_lock")} onclick={() => wall(["lock"])} />
          <Row icon="wall" label={t("photo_home")} onclick={() => wall(["home"])} />
          <Row icon="copy" label={t("photo_both")} onclick={() => wall(["lock", "home"])} />
          <Row icon="user" label={t("photo_profile")} onclick={profile} />
          <Row icon="people" label={t("photo_contact")} onclick={() => (layer = "contact")} />
        </div>
      </Sheet>
    {:else if layer === "drop"}<Confirm text={can("trash") ? t("photo_trash", phone.cfg.pictures.days) : t("photo_delete")} yes={t("delete")} onyes={drop} onclose={shut} />
    {:else if layer === "send"}<SendTo picture={one} onclose={shut} />
    {:else if layer === "contact"}<SendTo picture={one} what="contact" onclose={shut} />
    {:else if layer === "album"}<PickAlbum ids={[one.id]} onclose={shut} />
    {:else if layer === "edit"}<Editor picture={one} onclose={shut} ondone={(row) => { shut(); onnew(row); }} />{/if}
  </div>
</div>

<style>
  .view {
    position: absolute;
    inset: 0;
    z-index: 6;
    overflow: hidden;
    background: #050609;
  }
  .view > img {
    position: absolute;
    inset: 0;
    width: 100%;
    height: 100%;
    object-fit: contain;
    transition: transform var(--dur) var(--ease);
  }
  .view > .pulling {
    transition: none;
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
    transition: opacity var(--dur) var(--ease);
  }
  .top .behind {
    opacity: 0;
  }
  .top small {
    display: block;
    font-size: 12.5px;
    font-weight: 400;
    opacity: 0.8;
  }
  .acts {
    position: absolute;
    left: 14px;
    right: 14px;
    bottom: 36px;
    display: flex;
    padding: 7px;
    border-radius: 24px;
  }
  .acts button {
    flex: 1 1 0;
    min-width: 0;
    display: grid;
    justify-items: center;
    gap: 3px;
    padding: 8px 0 6px;
    font-size: 13px;
    font-weight: 500;
    white-space: nowrap;
  }
  .acts .on {
    color: #5ccbff;
  }
  .above {
    color: var(--tx);
  }
</style>
