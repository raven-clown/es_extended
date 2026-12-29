<script>
  import Avatar from "../components/Avatar.svelte";
  import Confirm from "../components/Confirm.svelte";
  import Icon from "../components/Icon.svelte";
  import Leaf from "../components/Leaf.svelte";
  import MuteSheet from "../components/MuteSheet.svelte";
  import Page from "../components/Page.svelte";
  import PickPeople from "../components/PickPeople.svelte";
  import Row from "../components/Row.svelte";
  import Search from "../components/Search.svelte";
  import Sheet from "../components/Sheet.svelte";
  import GroupForm from "./GroupForm.svelte";
  import { block, clearChat, isMuted, leaveChat, setFlags, setNick, setTheme, themeOf, whoIs } from "../lib/chats.svelte.js";
  import { ask } from "../lib/nui.js";
  import { nameOf, personOf } from "../lib/people.svelte.js";
  import { can, installedApps, number, openApp, phone, request, t } from "../lib/phone.svelte.js";
  import { coming } from "../lib/plan.js";
  import { dayOf, hourOf, loadPlans, plans, untilText } from "../lib/plans.svelte.js";
  import { DESK, GROUP, MUTED, PINNED, SERVICE, timeOf } from "../lib/talk.js";

  let { room, name, face, partner, onback, ongone, onjump } = $props();
  let open = $state(null);
  let asking = $state(null);
  let one = $state(null);
  let find = $state("");
  let found = $state(null);
  const boss = $derived(room.members.find((m) => m.uid === phone.me.uid)?.admin);
  // Two people decide together, in a group the admins do
  const shapes = $derived(room.id && !room.blocks && (partner || boss));
  const theme = $derived(themeOf(room));
  const calm = $derived(isMuted(room));
  loadPlans();
  const next = $derived(room.id ? coming((plans.list || []).filter((p) => p.chat === room.id), Date.now() / 1000 - 3600, 3) : []);
  const real = (m) => (m.uid === phone.me.uid ? phone.me.name : nameOf(m.number, m.name));
  let naming = $state(null);
  let nick = $state("");
  const name2 = (m) => {
    one = null;
    nick = m.nick || "";
    naming = m;
  };
  async function rename(value) {
    const { uid } = naming;
    naming = null;
    await setNick(room.id, uid, value.trim());
  }
  const members = $derived([...room.members].sort((a, b) => Number(b.admin) - Number(a.admin) || whoIs(room, a.uid).name.localeCompare(whoIs(room, b.uid).name, t("date_locale"))));

  let timer;
  $effect(() => {
    const text = find.trim();
    clearTimeout(timer);
    if (text.length < 2) return void (found = null);
    timer = setTimeout(async () => {
      const { value } = await ask("chat", "search", room.id, text);
      if (find.trim() === text) found = (Array.isArray(value) ? value : []).map(([id, sender, , body]) => ({ id, sender, body }));
    }, 300);
  });

  const focus = (node) => node.focus({ preventScroll: true });
  const flag = (bit) => setFlags(room.id, room.flags ^ bit);
  async function add(list) {
    if (await request("chat", "add", room.id, list.map((c) => c.number))) open = null;
  }
  const sure = (text, yes, run) => (asking = { text, yes, run });
</script>

<Page {onback}>
  {#snippet right()}{#if room.kind === GROUP && boss}<button class="rnd bar press" style="width:46px;height:46px" onclick={() => (open = "edit")} aria-label={t("group_edit")}><Icon name="edit" size={23} /></button>{/if}{/snippet}
  <div class="who">{#if room.kind === GROUP && boss}<button class="face press" onclick={() => (open = "edit")} aria-label={t("group_edit")}><Avatar {name} picture={face} size={132} /><i class="rnd"><Icon name="photo" size={20} /></i></button>{:else}<Avatar {name} picture={face} size={132} />{/if}<h2>{name}</h2>{#if partner}<p>{number(partner.number)}</p>{:else if room.kind === GROUP}<p>{t("group_people", room.members.length)}</p>{/if}</div>

  {#if room.id}
    <Search bind:value={find} />
    {#if found}
      <div class="group" style="margin-bottom:16px">
        {#each found as m (m.id)}<Row label={m.body} text="{whoIs(room, m.sender).name}, {new Date(timeOf(m.id)).toLocaleDateString(t('date_locale'), { day: 'numeric', month: 'short' })}" onclick={() => onjump(m.id)} />{:else}<Row label={t("nothing_found")} />{/each}
      </div>
    {/if}
    <div class="group">
      <Row icon="mute" label={t("chat_mute")} text={calm && room.quiet ? t("quiet_until", untilText(room.quiet * 1000)) : ""} on={calm} onclick={() => (calm ? setFlags(room.id, room.flags & ~MUTED) : (open = "mute"))} />
      <Row icon="pinned" label={t("chat_pin")} on={(room.flags & PINNED) > 0} onclick={() => flag(PINNED)} />
      {#if shapes && can("themes")}<button class="theme" onclick={() => (open = "theme")}><i class="mark"><Icon name="drop" size={21} /></i><b>{t("chat_theme")}</b><span>{t(theme ? `theme_${theme.name}` : "theme_sky")}</span><i class="dot" style:--a={theme?.colors[0]} style:--b={theme?.colors[1]}></i></button>{/if}
    </div>
  {/if}

  {#if room.id && (can("plans") || next.length) && installedApps().some((app) => app.id === "calendar")}
    <p class="lead">{t("plans")}</p>
    <div class="group">
      {#each next as { plan, at } (plan.id)}<Row label={plan.title} text="{dayOf(at)} {hourOf(at)}" go onclick={() => openApp("calendar", { page: "one", data: { id: plan.id, at } })}>{#snippet lead()}<Leaf {at} size={42} />{/snippet}</Row>{/each}
      {#if can("plans") && !room.blocks && room.kind !== SERVICE && room.kind !== DESK}<Row icon="plus" label={t("plan_new")} onclick={() => openApp("calendar", { page: "new", data: { chat: room.id } })} />{/if}
    </div>
  {/if}

  {#if partner && shapes && can("nicknames")}
    <p class="lead">{t("nicks")}</p>
    <div class="group">
      {#each [partner, ...room.members.filter((m) => m.uid === phone.me.uid)] as m (m.uid)}
        <Row label={m.nick || t("nick_none")} text={real(m)} go onclick={() => name2(m)}>{#snippet lead()}<Avatar name={real(m)} picture={whoIs(room, m.uid).picture} size={42} />{/snippet}</Row>
      {/each}
    </div>
  {/if}

  {#if room.kind === GROUP}
    <p class="lead">{t("group_members")}</p>
    <div class="group">
      {#if boss && can("groups")}<Row icon="plus" label={t("group_add")} onclick={() => (open = "add")} />{/if}
      {#each members as m (m.uid)}
        {@const who = whoIs(room, m.uid)}
        <Row label={who.name} text={who.me ? m.nick || "" : m.nick ? `${real(m)}, ${number(m.number)}` : number(m.number)} value={m.admin ? t("group_boss") : ""} onclick={() => (!who.me ? (one = m) : can("nicknames") && name2(m))}>{#snippet lead()}<Avatar name={who.me ? phone.me.name : who.name} picture={who.picture} size={42} />{/snippet}</Row>
      {/each}
    </div>
  {:else if partner}
    <div class="group" style="margin-top:16px"><Row icon="user" label={t(personOf(partner.number) ? "contact_see" : "contact_add")} go onclick={() => openApp("contacts", { page: personOf(partner.number) ? "one" : "add", data: { number: partner.number, name: partner.name } })} /></div>
  {/if}

  <div class="group" style="margin-top:16px">
    {#if partner}<Row icon="block" label={t(room.blocks ? "chat_unblock" : "chat_block")} onclick={() => (room.blocks ? block(room, partner.number, false) : sure(t("chat_block_text", name), t("chat_block"), () => block(room, partner.number, true)))} />{/if}
    {#if room.id}<Row icon="trash" label={t("chat_clear")} bad onclick={() => sure(t(room.kind === GROUP ? "chat_clear_group" : "chat_clear_text"), t("chat_clear"), async () => { await clearChat(room.id); if (room.kind !== GROUP) ongone(); })} />{/if}
    {#if room.kind === GROUP}<Row icon="door" label={t("group_leave")} bad onclick={() => sure(t("group_leave_text"), t("group_leave"), () => leaveChat(room.id))} />{/if}
  </div>
</Page>

{#if open === "mute"}<MuteSheet {room} onclose={() => (open = null)} />{/if}
{#if open === "edit"}<GroupForm {room} onback={() => (open = null)} ondone={() => (open = null)} />
{:else if open === "add"}<PickPeople title={t("group_add")} many={phone.cfg.messages.people - room.members.length} yes={t("add")} without={room.members.map((m) => m.number)} onclose={() => (open = null)} onpick={add} />{/if}

{#if one}
  {@const who = whoIs(room, one.uid)}
  <Sheet title={who.name} onclose={() => (one = null)}>
    <div class="group">
      <Row icon="chat" label={t("do_write")} onclick={() => { const { number, name, picture } = one; one = null; openApp("messages", { page: "chat", data: { number, name, picture } }); phone.go = { id: "messages", page: "chat", data: { number, name, picture } }; }} />
      <Row icon="user" label={t(personOf(one.number) ? "contact_see" : "contact_add")} onclick={() => { const m = one; one = null; openApp("contacts", { page: personOf(m.number) ? "one" : "add", data: { number: m.number, name: m.name } }); }} />
      {#if boss}
        {#if can("nicknames")}<Row icon="edit" label={t("nick_set")} onclick={() => name2(one)} />{/if}
        {#if can("groups")}<Row icon="star" label={t(one.admin ? "group_unboss" : "group_make_boss")} onclick={() => { const m = one; one = null; request("chat", "admin", room.id, m.uid, !m.admin); }} />{/if}
        <Row icon="door" label={t("group_kick")} bad onclick={() => { const m = one; one = null; sure(t("group_kick_text", who.name), t("group_kick"), () => request("chat", "kick", room.id, m.uid)); }} />
      {/if}
    </div>
  </Sheet>
{/if}
{#if open === "theme"}
  <Sheet title={t("chat_theme")} onclose={() => (open = null)}>
    <div class="themes">
      {#each [{ name: null, colors: [] }, ...phone.cfg.messages.themes] as v (v.name)}
        <button class="press" class:on={(theme?.name || null) === v.name} onclick={() => { setTheme(room, v.name); open = null; }}><i style:--a={v.colors[0]} style:--b={v.colors[1]}>{#if (theme?.name || null) === v.name}<Icon name="check" size={28} width={2.6} />{/if}</i>{t(`theme_${v.name || "sky"}`)}</button>
      {/each}
    </div>
    <p class="hint">{t("theme_text")}</p>
  </Sheet>
{/if}
{#if naming}
  <Sheet title={t("nick_of", real(naming))} onclose={() => (naming = null)}>
    <form onsubmit={(e) => { e.preventDefault(); rename(nick); }}>
      <div class="group"><label class="field"><span>{t("nick")}</span><input bind:value={nick} maxlength={phone.cfg.messages.nick} use:focus /></label></div>
      <p class="hint" style="margin-bottom:16px">{t("nick_text")}</p>
      <button class="btn main press" style="width:100%" disabled={nick.trim() === (naming.nick || "")}>{t("save")}</button>
      {#if naming.nick}<button type="button" class="btn press" style="width:100%;margin-top:10px" onclick={() => rename("")}>{t("nick_drop")}</button>{/if}
    </form>
  </Sheet>
{/if}
{#if asking}<Confirm text={asking.text} yes={asking.yes} onyes={() => asking.run()} onclose={() => (asking = null)} />{/if}

<style>
  .who {
    display: grid;
    justify-items: center;
    padding: 6px 20px 22px;
    text-align: center;
  }
  .face {
    position: relative;
  }
  .face i {
    position: absolute;
    right: 0;
    bottom: 2px;
    width: 40px;
    height: 40px;
    color: #fff;
    background: linear-gradient(180deg, #2fb8ff, #0a90ec);
    box-shadow: 0 0 0 4px var(--bg);
  }
  .theme {
    position: relative;
    display: flex;
    align-items: center;
    gap: 13px;
    width: 100%;
    min-height: 56px;
    padding: 9px 16px;
    border-top: 1px solid var(--line);
    transition: background-color var(--dur-fast) var(--ease);
  }
  .theme:hover {
    background: var(--line);
  }
  .theme b {
    flex: 1;
    font-weight: 500;
    font-size: calc(16px * var(--t));
  }
  .theme span {
    color: var(--tx2);
  }
  .mark {
    display: grid;
    place-items: center;
    width: 34px;
    height: 34px;
    border-radius: 10px;
    color: var(--tx2);
    background: var(--card2);
  }
  .dot,
  .themes i {
    display: grid;
    place-items: center;
    width: 28px;
    height: 28px;
    border-radius: 50%;
    color: #fff;
    background: linear-gradient(180deg, var(--a, #1f9ff0), var(--b, #0b7fdc));
    box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.35);
  }
  .themes {
    display: grid;
    grid-template-columns: repeat(4, 1fr);
    gap: 18px 6px;
    padding: 8px 0 14px;
  }
  .themes button {
    display: grid;
    justify-items: center;
    gap: 8px;
    font-size: 14px;
    font-weight: 500;
  }
  .themes i {
    width: 64px;
    height: 64px;
  }
  .themes .on i {
    box-shadow: 0 0 0 3px var(--bg), 0 0 0 5px var(--tx);
  }
  h2 {
    margin-top: 14px;
    font: 600 calc(25px * var(--t)) / 1.45 var(--head);
    overflow-wrap: anywhere;
  }
  .who p {
    color: var(--tx2);
  }
</style>
