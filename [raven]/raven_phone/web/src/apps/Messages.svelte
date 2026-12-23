<script>
  import { onMount } from "svelte";
  import Avatar from "../components/Avatar.svelte";
  import Confirm from "../components/Confirm.svelte";
  import Empty from "../components/Empty.svelte";
  import Icon from "../components/Icon.svelte";
  import MuteSheet from "../components/MuteSheet.svelte";
  import Page from "../components/Page.svelte";
  import PickPeople from "../components/PickPeople.svelte";
  import Row from "../components/Row.svelte";
  import Search from "../components/Search.svelte";
  import Sheet from "../components/Sheet.svelte";
  import Skeleton from "../components/Skeleton.svelte";
  import Chat from "./Chat.svelte";
  import GroupForm from "./GroupForm.svelte";
  import { brief, chats, clearChat, isMuted, loadChats, roomFace, roomName, setFlags } from "../lib/chats.svelte.js";
  import { hold } from "../lib/hold.js";
  import { can, complain, phone, t } from "../lib/phone.svelte.js";
  import { ask } from "../lib/nui.js";
  import { clockText } from "../lib/rules.js";
  import { EVENT, GROUP, MUTED, PINNED, pinnedFirst, timeOf } from "../lib/talk.js";

  let { active } = $props();
  let find = $state("");
  let fresh = $state(null);
  let step = $state(null);
  let guests = $state([]);
  let menu = $state(null);
  let asking = $state(null);
  let muting = $state(null);
  onMount(loadChats);
  $effect(() => {
    if (active && !chats.list && !chats.failed) loadChats();
  });

  const list = $derived.by(() => {
    const text = find.trim().toLowerCase();
    return pinnedFirst(chats.list || []).filter((r) => !text || roomName(r).toLowerCase().includes(text) || r.number?.includes(text));
  });

  $effect(() => {
    if (phone.go?.id !== "messages") return;
    const { data } = $state.snapshot(phone.go);
    phone.go = null;
    step = null;
    if (data?.id) enter(data.id);
    else if (data?.number) meet(data);
  });

  function enter(id) {
    fresh = null;
    chats.open = id;
  }
  const leave = () => {
    chats.open = null;
    fresh = null;
  };
  // Somebody by their number: the room with them, or a new one that starts with the first message
  async function meet({ number }) {
    step = null;
    const known = chats.list?.find((r) => r.number === number);
    if (known) return enter(known.id);
    const { value, why } = await ask("chat", "find", number);
    if (why) return complain(why);
    const [id, uid, num, name, picture] = value;
    if (id) return enter(id);
    chats.open = null;
    fresh = { uid, number: num, name: name || null, picture: picture || null };
  }

  function when(at) {
    const d = new Date(at);
    const now = new Date(phone.now);
    if (d.toDateString() === now.toDateString()) return clockText(d.getHours() * 60 + d.getMinutes(), phone.settings?.hour24 !== false);
    return d.toLocaleDateString(t("date_locale"), now - d < 518400000 ? { weekday: "short" } : { day: "numeric", month: "short" });
  }
  const line = (r) => (r.what === null ? "" : `${r.sender === phone.me.uid && r.what !== EVENT ? `${t("me")}: ` : ""}${brief(r.what, r.body)}`);
</script>

<Page title={t("app_messages")}>
  {#snippet right()}<button class="rnd bar press" style="width:46px;height:46px" onclick={() => (step = "new")} aria-label={t("chat_new")}><Icon name="edit" size={23} /></button>{/snippet}
  {#if chats.failed}
    <Empty icon="chat" title={t("failed")}><button class="btn main press" onclick={loadChats}>{t("try_again")}</button></Empty>
  {:else if !chats.list}<Skeleton rows={8} height={72} />
  {:else if !chats.list.length}
    <Empty icon="chat" title={t("chats_none")} text={t("chats_none_text")}><button class="btn main press" onclick={() => (step = "new")}>{t("chat_new")}</button></Empty>
  {:else}
    <Search bind:value={find} />
    <div class="rooms">
      {#each list as r (r.id)}
        <button class="room" class:new={r.unread > 0} onclick={() => enter(r.id)} use:hold={() => (menu = r)}>
          <Avatar name={roomName(r)} picture={roomFace(r)} size={56} />
          <span class="mid">
            <b><span class="cut">{roomName(r)}</span>{#if isMuted(r)}<Icon name="mute" size={15} width={2} />{/if}{#if r.flags & PINNED}<Icon name="pinned" size={14} width={2.2} />{/if}</b>
            <small>{chats.typing[r.id] ? t("chat_typing") : line(r)}</small>
          </span>
          <span class="end"><time>{r.last ? when(timeOf(r.last)) : ""}</time>{#if r.unread}<em class:quiet={isMuted(r)}>{r.unread > 99 ? "99+" : r.unread}</em>{/if}</span>
        </button>
      {:else}<p class="hint">{t("nothing_found")}</p>{/each}
    </div>
  {/if}
</Page>

{#if chats.open}{#key chats.open}<Chat id={chats.open} {active} onback={leave} />{/key}
{:else if fresh}{#key fresh.number}<Chat {fresh} {active} onback={leave} onstart={enter} />{/key}{/if}

{#if step === "new"}
  <PickPeople title={t("chat_new")} onclose={() => (step = null)} onpick={meet}>
    {#snippet top()}{#if can("groups")}<div class="group" style="margin-bottom:14px"><Row icon="people" label={t("group_new")} go onclick={() => (step = "people")} /></div>{/if}{/snippet}
  </PickPeople>
{:else if step === "people"}
  <PickPeople title={t("group_new")} many={phone.cfg.messages.people - 1} yes={t("next")} onclose={() => (step = "new")} onpick={(all) => { guests = all; step = "group"; }} />
{:else if step === "group"}
  <GroupForm {guests} onback={() => (step = "people")} ondone={(id) => { step = null; loadChats(); enter(id); }} />
{/if}

{#if menu}
  <Sheet title={roomName(menu)} onclose={() => (menu = null)}>
    <div class="group">
      <Row icon="pinned" label={t(menu.flags & PINNED ? "chat_unpin" : "chat_pin")} onclick={() => { setFlags(menu.id, menu.flags ^ PINNED); menu = null; }} />
      <Row icon={isMuted(menu) ? "bell" : "mute"} label={t(isMuted(menu) ? "chat_unmute" : "chat_mute")} onclick={() => { if (isMuted(menu)) setFlags(menu.id, menu.flags & ~MUTED); else muting = menu; menu = null; }} />
      <Row icon="trash" label={t("chat_clear")} bad onclick={() => { asking = menu; menu = null; }} />
    </div>
  </Sheet>
{/if}
{#if muting}<MuteSheet room={muting} onclose={() => (muting = null)} />{/if}
{#if asking}<Confirm text={t(asking.kind === GROUP ? "chat_clear_group" : "chat_clear_text")} yes={t("chat_clear")} onyes={() => clearChat(asking.id)} onclose={() => setTimeout(() => (asking = null))} />{/if}

<style>
  .rooms {
    margin: 0 -16px;
  }
  .room {
    display: flex;
    align-items: center;
    gap: 14px;
    width: 100%;
    padding: 10px 18px 10px 20px;
    transition: background-color var(--dur-fast) var(--ease);
  }
  .room:hover {
    background: var(--line);
  }
  .room:focus-visible {
    outline-offset: -3px;
  }
  .mid {
    flex: 1;
    min-width: 0;
  }
  .mid b {
    display: flex;
    align-items: center;
    gap: 6px;
    font: 600 calc(17px * var(--t)) / 1.4 var(--head);
  }
  .mid b :global(svg) {
    flex: none;
    color: var(--tx3);
  }
  .mid small {
    display: -webkit-box;
    -webkit-line-clamp: 1;
    -webkit-box-orient: vertical;
    overflow: hidden;
    min-height: 1.45em;
    font-size: calc(15px * var(--t));
    color: var(--tx2);
    overflow-wrap: anywhere;
  }
  .new .mid small {
    color: var(--tx);
    font-weight: 500;
  }
  .end {
    display: grid;
    justify-items: end;
    align-content: start;
    gap: 5px;
    min-height: 48px;
  }
  time {
    font-size: 13px;
    color: var(--tx2);
  }
  em {
    min-width: 23px;
    padding: 0 7px;
    border-radius: 12px;
    font: 600 13.5px/23px var(--head);
    text-align: center;
    color: #fff;
    background: linear-gradient(180deg, #2fb8ff, #0a90ec);
  }
  em.quiet {
    color: var(--tx2);
    background: var(--line);
  }
</style>
