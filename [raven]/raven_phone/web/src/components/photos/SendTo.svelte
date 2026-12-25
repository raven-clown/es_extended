<script>
  import PickPeople from "../PickPeople.svelte";
  import Row from "../Row.svelte";
  import Sheet from "../Sheet.svelte";
  import { chats, roomFace, roomName, sendTo } from "../../lib/chats.svelte.js";
  import { draftOf, feed } from "../../lib/feed.svelte.js";
  import { people } from "../../lib/people.svelte.js";
  import { appById, can, complain, openApp, phone, request, say, t } from "../../lib/phone.svelte.js";
  import { GROUP, PICTURE } from "../../lib/talk.js";

  // what: "send" leads somewhere else with the picture, "contact" makes it the picture of a contact
  let { picture, what = "send", onclose } = $props();
  let picking = $state(what === "contact" ? "contact" : null);
  const F = phone.cfg.feed;
  const groups = $derived((chats.list || []).filter((r) => r.kind === GROUP).map((r) => ({ ...r, name: roomName(r), picture: roomFace(r) })));

  async function chat(to) {
    onclose();
    const target = to.id ? chats.rooms[to.id] || { ...to, members: [], messages: [], waiting: [], refs: {}, reactions: {}, people: {} } : { number: to.number, name: to.name, picture: to.picture, waiting: [], messages: [], members: [] };
    if (await sendTo(target, PICTURE, `${picture.name} ${picture.width} ${picture.height} `)) say(t("photo_sent"));
  }
  function post() {
    const { name, width, height } = picture;
    feed.draft ||= draftOf();
    const { pictures } = feed.draft;
    if (!pictures.some((p) => p.name === name)) {
      if (pictures.length >= F.pictures) return complain("photo_post_full", F.pictures);
      pictures.push({ name, width, height });
    }
    onclose();
    openApp("feed", { page: "new" });
  }
  function story() {
    const { name, width, height } = picture;
    onclose();
    openApp("feed", { page: "story", data: { name, width, height } });
  }
  async function contact(to) {
    const c = people.list?.find((one) => one.number === to.number);
    onclose();
    if (!c || (await request("self", "contact", c.number, c.name, c.note, picture.name, c.star ? 1 : 0, c.number)) === null) return;
    c.picture = picture.name;
    say(t("photo_set"));
  }
</script>

{#if picking === "chat"}
  <PickPeople title={t("photo_to_chat")} extra={groups} extraTitle={t("groups")} onclose={() => (picking = null)} onpick={chat} />
{:else if picking === "contact"}
  <PickPeople title={t("photo_contact")} free={false} {onclose} onpick={contact} />
{:else}
  <Sheet title={t("photo_send")} {onclose}>
    <div class="group">
      {#if appById("messages")}<Row icon="chat" label={t("photo_to_chat")} onclick={() => (picking = "chat")} />{/if}
      {#if appById("feed") && can("feedPictures") && F.pictures > 0}<Row icon="edit" label={t("photo_to_post")} onclick={post} />{/if}
      {#if appById("feed") && can("stories")}<Row icon="play" label={t("photo_to_story")} onclick={story} />{/if}
    </div>
  </Sheet>
{/if}
