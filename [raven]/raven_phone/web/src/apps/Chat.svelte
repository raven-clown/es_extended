<script>
  import { onDestroy, tick, untrack } from "svelte";
  import Avatar from "../components/Avatar.svelte";
  import Bubble from "../components/Bubble.svelte";
  import Icon from "../components/Icon.svelte";
  import PickPeople from "../components/PickPeople.svelte";
  import PickPicture from "../components/PickPicture.svelte";
  import Reaction from "../components/Reaction.svelte";
  import Row from "../components/Row.svelte";
  import Sheet from "../components/Sheet.svelte";
  import Skeleton from "../components/Skeleton.svelte";
  import AskFor from "../components/bank/AskFor.svelte";
  import Bill from "../components/bank/Bill.svelte";
  import Pay from "../components/bank/Pay.svelte";
  import PickAccount from "../components/bank/PickAccount.svelte";
  import Asked from "../components/due/Asked.svelte";
  import PickDue from "../components/due/PickDue.svelte";
  import Make from "../components/envelope/Make.svelte";
  import Opened from "../components/envelope/Opened.svelte";
  import { account, bank, dateOf, loadBank } from "../lib/bank.svelte.js";
  import { bills, canMoney, canSend, payBill, readyBank, sendAccount, sendMoney } from "../lib/bills.svelte.js";
  import { dueCards } from "../lib/dues.svelte.js";
  import { canWrap, envelopes } from "../lib/envelopes.svelte.js";
  import RoomInfo from "./RoomInfo.svelte";
  import { dial } from "../lib/calls.svelte.js";
  import { block, brief, chats, hideMessage, loadOlder, loadRoom, markRead, others, pinMessage, react, roomFace, roomName, rowOf, seeing, sendTo, themeOf, unsend, whoIs } from "../lib/chats.svelte.js";
  import { copyText } from "../lib/copy.js";
  import { fade, fold, page, pop } from "../lib/motion.js";
  import { ask, send } from "../lib/nui.js";
  import { nameOf } from "../lib/people.svelte.js";
  import { can, complain, installedApps, number, openApp, phone, pictureUrl, say, t } from "../lib/phone.svelte.js";
  import { photos } from "../lib/photos.svelte.js";
  import { ACCOUNT, BILL, CARD, DATE, DUE, ENVELOPE, EVENT, GROUP, PAIR, PICTURE, PLACE, SERVICE, TEXT, lines, reached, readBody, timeOf } from "../lib/talk.js";

  // id is a room, fresh is somebody without one: { uid, number, name, picture }
  let { id = null, fresh = null, active, onback, onstart = null } = $props();
  let draft = $state({ kind: PAIR, number: fresh?.number, name: fresh?.name, picture: fresh?.picture, uid: fresh?.uid, members: [], people: {}, messages: [], waiting: [], refs: {}, reactions: {}, more: false, blocks: false });
  const room = $derived(id ? chats.rooms[id] : draft);
  const row = $derived(id ? rowOf(id) : null);
  const partner = $derived(room?.kind === PAIR ? (id ? others(room)[0] : fresh) : null);
  const name = $derived(partner?.nick ? partner.nick : partner ? nameOf(partner.number, partner.name) : room?.name || (row ? roomName(row) : ""));
  const face = $derived(partner ? roomFace({ kind: PAIR, number: partner.number, picture: partner.picture }) : room?.picture || (row ? roomFace(row) : null));

  const theme = $derived(themeOf(room));
  const dates = $derived(can("plans") && installedApps().some((app) => app.id === "calendar"));

  const moneys = $derived([
    canSend() && { what: "send", label: "chat_money", icon: "send", color: "#3fc6b4,#0b7f86" },
    canWrap() && { what: "wrap", label: "envelope", icon: "envelope", color: "#8f7cf0,#4b36ad" },
    canMoney() && can("bills") && { what: "ask", label: "chat_bill", icon: "bill", color: "#ffc45c,#d08412" },
    can("billing") && phone.dues?.[room?.kind === GROUP ? "group" : "pair"] && { what: "due", label: "dues", icon: "due", color: "#5878ad,#1c2d52" },
    canMoney() && can("shareAccount") && { what: "account", label: "chat_account", icon: "bank", color: "#7d90b0,#3b4a66" },
  ].filter(Boolean));

  const key = id || fresh.number;
  let text = $state(chats.drafts[key] || "");
  let ref = $state(null);
  let box = $state();
  let list = $state();
  let menu = $state(null);
  let sheet = $state(null);
  let pins = $state(false);
  let pinAt = $state(0);
  let info = $state(false);
  let photo = $state(null);
  let far = $state(false);
  onDestroy(() => (chats.drafts[key] = text));

  if (id) loadRoom(id);
  // What came in while the phone was away is read once it is on the screen
  $effect(() => {
    if (id && active && room && seeing(id) && (room.unread > 0 || row?.unread > 0)) markRead(id);
  });

  const all = $derived(room ? lines([...room.messages, ...room.waiting]) : []);
  const mine = $derived(room?.messages.findLast ? room.messages.findLast((m) => m.sender === phone.me.uid && m.kind !== EVENT && m.kind) : null);
  const reach = $derived.by(() => {
    if (!mine || room.kind === SERVICE || !id) return null;
    return t(["chat_sent", "chat_arrived", "chat_read"][Math.min(can("read") ? 2 : 1, reached(mine.id, others(room)))]);
  });
  const typing = $derived(id && chats.typing[id] ? whoIs(room || { members: [], people: {} }, chats.typing[id].uid) : null);
  const under = $derived.by(() => {
    if (!room) return "";
    if (typing) return room.kind === GROUP ? t("chat_types", typing.name) : t("chat_typing");
    if (room.kind === GROUP) return t("group_people", room.members.length);
    return room.kind === SERVICE ? "" : number(partner?.number);
  });

  function dayName(at) {
    const d = new Date(at);
    const gone = Math.round((new Date(phone.now).setHours(0, 0, 0, 0) - new Date(at).setHours(0, 0, 0, 0)) / 86400000);
    if (gone < 1) return t("today");
    if (gone === 1) return t("yesterday");
    return d.toLocaleDateString(t("date_locale"), { weekday: gone < 7 ? "long" : undefined, day: "numeric", month: "long" });
  }
  function happened(m) {
    const { what, name: about, extra } = readBody(EVENT, m.body);
    const by = whoIs(room, m.sender).name;
    if (what === "nick" && !extra) return t("event_nick_gone", by, about);
    if (what === "plan" || what === "unplan") return t(`event_${what}_by`, by, about);
    return what === "leave" ? t("event_leave", about) : t(`event_${what}_by`, by, about, extra);
  }

  function scrolled() {
    far = list.scrollTop < -300;
    if (id && room?.more && !room.busy && list.scrollHeight + list.scrollTop - list.clientHeight < 400) loadOlder(id);
  }
  const down = () => list?.scrollTo({ top: 0, behavior: "smooth" });

  async function jump(message) {
    for (let i = 0; i < 12 && !room.messages.some((m) => m.id === message); i++) if (!(await loadOlder(id))) return;
    await tick();
    const node = list.querySelector(`[data-id="${message}"]`);
    node?.scrollIntoView({ block: "center", behavior: "smooth" });
    node?.classList.add("found");
    setTimeout(() => node?.classList.remove("found"), 1400);
  }

  async function post(kind, body) {
    const to = ref?.id || null;
    ref = null;
    if (list) list.scrollTop = 0;
    const got = await sendTo(room, kind, body, to);
    if (got && !id) onstart(got);
  }
  let first = false;
  async function submit() {
    const clean = text.trim();
    if (!clean || first) return;
    text = "";
    grow();
    // The first message makes the room, a second one has to wait for it
    first = !id;
    await post(TEXT, clean);
    first = false;
  }
  async function retry(m) {
    const got = await sendTo(room, m.kind, m.body, m.ref, m);
    if (got && !id) onstart(got);
  }
  const LINE = 26;
  function grow() {
    if (!box) return;
    // Thai letters reach over their line, so the height goes by whole lines and one line stays as high as the buttons
    box.style.height = `${LINE}px`;
    requestAnimationFrame(() => box && (box.style.height = `${Math.min(5, Math.max(1, Math.floor(box.scrollHeight / LINE))) * LINE}px`));
  }
  let told = 0;
  function typed() {
    grow();
    if (!can("typing") || !id || !text.trim() || Date.now() - told < 3500 || room.kind === SERVICE) return;
    told = Date.now();
    ask("chat", "typing", id);
  }
  const keys = (e) => {
    if (e.key !== "Enter" || e.shiftKey || e.isComposing) return;
    e.preventDefault();
    submit();
  };

  async function place() {
    sheet = null;
    const { x, y } = await send("spot");
    if (Number.isFinite(x) && Number.isFinite(y)) post(PLACE, `${x.toFixed(1)} ${y.toFixed(1)}`);
  }
  function photoOf(chosen) {
    const p = photos.list?.find((v) => v.name === chosen);
    post(PICTURE, `${chosen} ${p?.width || 1} ${p?.height || 1} ${text.trim()}`);
    text = "";
    grow();
  }
  // Money in this chat: what is paid now, the bill on the screen, and the pages that ask for it
  let paying = $state(null);
  let billing = $state(null);
  let asking = $state(false);
  let wrapping = $state(false);
  let opened = $state(null);
  let dueing = $state(false);
  let ticket = $state(null);
  // The sign and the way a number is written are known to the bank
  const cards = $derived(phone.bank && ((active && phone.wraps === null) || room?.messages.some((m) => m.kind >= ACCOUNT)));
  $effect(() => {
    if (cards && !untrack(() => bank.accounts || bank.failed)) loadBank();
  });
  async function toAccount(m, v) {
    const who = whoIs(room, m.sender);
    if (who.me || !canMoney() || !can("transfer")) {
      copyText(account(v.number));
      say(t("copied"));
    } else if (await readyBank()) paying = { by: "account", value: v.number, name: who.name, picture: who.picture };
  }
  async function money(what) {
    sheet = null;
    if (what === "due") return (dueing = true);
    if (!(await readyBank())) return;
    if (what === "ask") asking = true;
    else if (what === "wrap" && bank.envelope) wrapping = true;
    else if (what === "wrap") complain("bank_envelope_season");
    else if (what === "send" && room.kind === PAIR) payTo(others(room)[0].uid);
    else if (what === "account" && bank.accounts.length === 1) sendAccount(room, bank.accounts[0].number);
    else sheet = what;
  }
  function payTo(uid) {
    const who = whoIs(room, uid);
    sheet = null;
    paying = { by: "phone", value: who.number, name: who.name, picture: who.picture, run: sendMoney(room, uid) };
  }
  async function toBill() {
    const bill = bills[billing];
    const who = whoIs(room, bill.owner);
    if (!(await readyBank())) return;
    paying = { by: "account", value: bill.account, name: who.name, picture: who.picture, amount: bill.amount, note: bill.note, fixed: true, run: payBill(billing) };
    billing = null;
  }
  function paid(value) {
    paying = null;
    if (value.repeats) return say(value.next ? t("repeat_set", dateOf(value.next)) : t("bank_sent"));
    say(t(value.waiting ? "bank_waiting" : "bank_sent"));
  }
  function openIt(m, v) {
    if (m.kind === PICTURE) photo = v;
    else if (m.kind === DATE) openApp("calendar", { page: "one", data: { id: v.id, at: v.at } });
    else if (m.kind === PLACE) {
      send("waypoint", v);
      say(t("chat_marked"));
    } else if (m.kind === ACCOUNT) toAccount(m, v);
    else if (m.kind === BILL) {
      if (bills[v.id]) billing = v.id;
      else if (bills[v.id] === false) say(t("bill_old"));
    } else if (m.kind === ENVELOPE) {
      if (envelopes[m.id]) opened = { message: m.id, from: whoIs(room, m.sender).name };
      else if (envelopes[m.id] === false) say(t("bank_envelope_gone"));
    } else if (m.kind === DUE) {
      if (dueCards[m.id]) ticket = { message: m.id, sender: m.sender };
      else if (dueCards[m.id] === false) say(t("due_bill_gone"));
    } else if (v.number !== phone.me.number) openApp("contacts", { page: "add", data: v });
  }

  const own = $derived(menu?.sender === phone.me.uid);
  const late = $derived(menu ? Date.now() - timeOf(menu.id) > phone.cfg.messages.unsend * 1000 : true);
  const shut = (run) => () => {
    const m = menu;
    menu = null;
    run(m);
  };
  const readers = $derived(menu && own && room.kind === GROUP ? others(room).filter((m) => m.read >= menu.id).length : 0);
  async function report(m) {
    const { why } = await ask("chat", "report", id, m.id);
    if (why) complain(why);
    else say(t("chat_reported"));
  }
  // The newest pin first, every click goes on to the one before
  const pinned = $derived((can("pins") && room?.pins) || []);
  const pin = $derived(pinned.length ? pinned[pinned.length - 1 - (pinAt % pinned.length)] : null);
  const isPinned = (m) => pinned.some((p) => p.id === m.id);
  function nextPin() {
    const { id: to } = pin;
    pinAt += 1;
    jump(to);
  }
  let passing = $state(null);
  async function pass(to) {
    const m = passing;
    passing = null;
    const target = to.id ? chats.rooms[to.id] || { ...to, members: [], messages: [], waiting: [], refs: {}, reactions: {}, people: {} } : { number: to.number, name: to.name, picture: to.picture, waiting: [], messages: [], members: [] };
    if (await sendTo(target, m.kind, m.body)) say(t("chat_passed"));
  }
</script>

<section class="chat" class:themed={theme} style:--own1={theme?.colors[0]} style:--own2={theme?.colors[1]} in:page={{}} out:page={{}}>
  <header>
    <button class="rnd bar press" onclick={onback} aria-label={t("back")}><Icon name="back" size={26} width={2} /></button>
    <button class="who press" onclick={() => (info = true)} disabled={!room}><Avatar {name} picture={face} size={42} /><span><b class="cut">{name}</b><small class="cut">{under}</small></span></button>
    {#if partner && phone.cfg.calls.enable}<button class="rnd bar press" onclick={() => dial(partner.number)} aria-label={t("do_call")}><Icon name="phone" size={23} /></button>{/if}
  </header>

  {#if pin}
    <div class="pins" transition:fold={{}}>
      <i class="rail">{#each pinned as p (p.id)}<em class:on={p.id === pin.id}></em>{/each}</i>
      <button class="to" onclick={nextPin}><b>{t("chat_pinned")}</b>{#key pin.id}<span class="cut" in:fade={{}}>{brief(pin.kind, pin.body)}</span>{/key}</button>
      <button class="rnd press" onclick={() => (pins = true)} aria-label={t("chat_pins")}><Icon name="pinned" size={20} /></button>
    </div>
  {/if}
  <div class="list" bind:this={list} onscroll={scrolled}>
    <div class="all">
      {#if !room}<div class="load"><Skeleton rows={6} height={56} /></div>
      {:else}
        {#if room.busy}<p class="mark">{t("chat_loading")}</p>{/if}
        {#if !all.length}<div class="none"><Avatar {name} picture={face} size={96} /><h3>{name}</h3><p>{t(room.kind === SERVICE ? "chat_service" : "chat_first")}</p></div>{/if}
        {#each all as one (one.key)}
          {#if one.day}<p class="mark day">{dayName(one.day)}</p>
          {:else if one.m.kind === EVENT}<p class="mark">{happened(one.m)}</p>
          {:else}<Bubble {room} m={one.m} first={one.first} last={one.last || one.m === mine} note={one.m === mine ? reach : null} onmenu={(m) => (menu = m)} onopen={openIt} onjump={jump} onretry={retry} />{/if}
        {/each}
        {#if typing}<div class="types" transition:fold={{}}><i></i><i></i><i></i></div>{/if}
      {/if}
    </div>
  </div>

  {#if far}<button class="rnd bar down press" onclick={down} aria-label={t("chat_down")} transition:pop={{}}><Icon name="next1" size={20} width={2.2} /></button>{/if}

  {#if room && room.kind !== SERVICE}
    <footer>
      {#if room.blocks}
        <button class="btn press wide" onclick={() => block(room, partner.number, false)}>{t("chat_blocks")}<b>{t("chat_unblock")}</b></button>
      {:else}
        {#if ref}<div class="answer" transition:fold={{}}><div><span><b class="cut">{whoIs(room, ref.sender).name}</b><span class="cut">{brief(ref.kind, ref.body)}</span></span><button onclick={() => (ref = null)} aria-label={t("cancel")}><Icon name="x" size={19} width={2.1} /></button></div></div>{/if}
        <div class="write">
          {#if phone.cfg.pictures.enable || can("places") || can("contacts") || (id && (dates || moneys.length))}<button class="rnd bar press" onclick={() => (sheet = "add")} aria-label={t("add")}><Icon name="plus" size={25} width={2} /></button>{/if}
          <label class="bar"><textarea rows="1" bind:this={box} bind:value={text} oninput={typed} onkeydown={keys} maxlength={phone.cfg.messages.length} placeholder={t("chat_write")}></textarea></label>
          <button class="rnd blue press" onclick={submit} disabled={!text.trim()} aria-label={t("chat_send")}><Icon name="up" size={24} width={2.4} /></button>
        </div>
      {/if}
    </footer>
  {/if}

  {#if info && room}<RoomInfo {room} {name} {face} {partner} onback={() => (info = false)} ongone={onback} onjump={(m) => { info = false; jump(m); }} />{/if}
</section>

{#if menu}
  <Sheet onclose={() => (menu = null)}>
    {#if can("reactions")}<div class="reacts">{#each [1, 2, 3, 4, 5, 6] as kind (kind)}<button class="press" class:on={room.reactions[menu.id]?.[phone.me.uid] === kind} onclick={shut((m) => react(id, m.id, kind))} aria-label={t(`react_${kind}`)}><Reaction {kind} size={36} /></button>{/each}</div>{/if}
    <div class="group">
      {#if room.kind !== SERVICE && !room.blocks}<Row icon="reply" label={t("chat_reply")} onclick={shut((m) => { ref = m; box?.focus(); })} />{/if}
      {#if [TEXT, PICTURE].includes(menu.kind) && readBody(menu.kind, menu.body).text}<Row icon="copy" label={t("chat_copy")} onclick={shut((m) => { copyText(readBody(m.kind, m.body).text); say(t("copied")); })} />{/if}
      {#if menu.kind === ACCOUNT}<Row icon="copy" label={t("share_copy")} onclick={shut((m) => { copyText(account(m.body)); say(t("copied")); })} />{/if}
      {#if can("pins") && room.kind !== SERVICE && !room.blocks}<Row icon="pinned" label={t(isPinned(menu) ? "note_unpin" : "chat_pin_message")} text={isPinned(menu) ? "" : t("chat_pin_text")} onclick={shut((m) => pinMessage(id, m.id, !isPinned(m)))} />{/if}
      {#if menu.kind < DATE && (menu.kind !== PICTURE || own)}<Row icon="forward" label={t("chat_pass")} onclick={shut((m) => (passing = m))} />{/if}
      <Row icon="trash" label={t("chat_hide")} onclick={shut((m) => hideMessage(id, m.id))} />
      {#if own && !late && menu.kind < DATE}<Row icon="back" label={t("chat_unsend")} text={t("chat_unsend_text")} onclick={shut((m) => unsend(id, m.id))} />{/if}
      {#if can("report") && !own && room.kind !== SERVICE}<Row icon="flag" label={t("chat_report")} text={t("chat_report_text")} onclick={shut(report)} />{/if}
    </div>
    {#if can("read") && own && room.kind === GROUP}<p class="hint">{t("chat_readers", readers, room.members.length - 1)}</p>{/if}
  </Sheet>
{/if}

{#if sheet === "add"}
  <Sheet onclose={() => (sheet = null)}>
    <div class="adds">
      {#if phone.cfg.pictures.enable}<button class="press" onclick={() => (sheet = "photo")}><i class="rnd" style="background:linear-gradient(#ffa76b,#e2604a)"><Icon name="photo" size={27} /></i>{t("chat_picture")}</button>{/if}
      {#if can("places")}<button class="press" onclick={place}><i class="rnd" style="background:linear-gradient(#41d6a3,#0a8f78)"><Icon name="pin" size={27} /></i>{t("chat_place_mine")}</button>{/if}
      {#if can("contacts")}<button class="press" onclick={() => (sheet = "card")}><i class="rnd" style="background:linear-gradient(#a58bff,#6240d6)"><Icon name="user" size={27} /></i>{t("chat_contact")}</button>{/if}
      {#if id && dates}<button class="press" onclick={() => { sheet = null; openApp("calendar", { page: "new", data: { chat: id } }); }}><i class="rnd" style="background:linear-gradient(#4cc3ff,#0a84e0)"><Icon name="date" size={27} /></i>{t("plan")}</button>{/if}
      {#if id}{#each moneys as one (one.what)}<button class="press" onclick={() => money(one.what)}><i class="rnd" style="background:linear-gradient({one.color})"><Icon name={one.icon} size={27} /></i>{t(one.label)}</button>{/each}{/if}
    </div>
  </Sheet>
{:else if sheet === "photo"}<PickPicture onclose={() => (sheet = null)} onpick={photoOf} />
{:else if sheet === "card"}
  <PickPeople title={t("chat_contact")} free={false} extra={[{ id: "me", name: phone.me.name, picture: phone.me.picture }]} extraTitle={t("me")} onclose={() => (sheet = null)} onpick={(c) => { sheet = null; post(CARD, c.id === "me" ? `${phone.me.number} ${phone.me.name}` : `${c.number} ${nameOf(c.number, c.name)}`); }} />
{/if}
{#if sheet === "account"}<PickAccount title={t("chat_account")} onpick={(v) => sendAccount(room, v)} onclose={() => (sheet = null)} />
{:else if sheet === "send"}
  <Sheet title={t("bill_who_gets")} onclose={() => (sheet = null)}>
    <div class="group">{#each others(room) as one (one.uid)}{@const who = whoIs(room, one.uid)}<Row label={who.name} text={number(who.number)} onclick={() => payTo(one.uid)}>{#snippet lead()}<Avatar name={who.name} picture={who.picture} size={42} />{/snippet}</Row>{/each}</div>
  </Sheet>
{/if}
{#if asking}<AskFor {room} onclose={() => (asking = false)} />{/if}
{#if wrapping}<Make {room} onclose={() => (wrapping = false)} />{/if}
{#if opened && envelopes[opened.message]}<Opened room={room.id} {...opened} onclose={() => (opened = null)} />{/if}
{#if dueing}<PickDue {room} onclose={() => (dueing = false)} />{/if}
{#if ticket && dueCards[ticket.message]}<Asked {room} {...ticket} onclose={() => (ticket = null)} />{/if}
{#if paying}<Pay to={paying} onclose={() => (paying = null)} ondone={paid} />{/if}
{#if billing && bills[billing]}<Bill id={billing} {room} onpay={toBill} onclose={() => (billing = null)} />{/if}
{#if pins && pinned.length}
  <Sheet title={t("chat_pins")} onclose={() => (pins = false)}>
    <div class="group kept">
      {#each [...pinned].reverse() as p (p.id)}
        <div class="one" out:fold={{}}><button onclick={() => { pins = false; jump(p.id); }}><b class="cut">{whoIs(room, p.sender).name}</b><span class="cut">{brief(p.kind, p.body)}</span></button>{#if !room.blocks}<button class="rnd press" onclick={() => pinMessage(id, p.id, false)} aria-label={t("note_unpin")}><Icon name="x" size={19} width={2.1} /></button>{/if}</div>
      {/each}
    </div>
  </Sheet>
{/if}
{#if passing}<PickPeople title={t("chat_pass")} extra={(chats.list || []).filter((r) => r.kind === GROUP).map((r) => ({ ...r, name: roomName(r), picture: roomFace(r) }))} extraTitle={t("groups")} onclose={() => (passing = null)} onpick={pass} />{/if}
{#if photo}<button class="full" onclick={() => (photo = null)} aria-label={t("back")} transition:pop={{}}><img src={pictureUrl(photo.name)} alt="" />{#if photo.text}<p>{photo.text}</p>{/if}</button>{/if}

<style>
  .chat {
    position: absolute;
    inset: 0;
    z-index: 2;
    isolation: isolate;
    display: flex;
    flex-direction: column;
    background: var(--bg);
  }
  .themed::before {
    content: "";
    position: absolute;
    inset: 0;
    z-index: -1;
    background: linear-gradient(190deg, var(--own1), var(--own2));
    opacity: 0.15;
  }
  .themed .write .blue {
    background: linear-gradient(180deg, var(--own1), var(--own2));
    box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.35);
  }
  header {
    flex: none;
    display: flex;
    align-items: center;
    gap: 10px;
    padding: 60px 16px 10px;
    border-bottom: 1px solid var(--line);
  }
  header > .rnd {
    width: 46px;
    height: 46px;
  }
  .who {
    flex: 1;
    min-width: 0;
    display: flex;
    align-items: center;
    gap: 11px;
  }
  .who:disabled {
    opacity: 1;
  }
  .who span {
    min-width: 0;
  }
  .who b {
    display: block;
    font: 600 calc(17px * var(--t)) / 1.35 var(--head);
  }
  .who small {
    display: block;
    min-height: 1.4em;
    font-size: 13px;
    color: var(--tx2);
  }
  .pins {
    flex: none;
    display: flex;
    align-items: center;
    gap: 11px;
    height: 58px;
    padding: 0 12px 0 18px;
    border-bottom: 1px solid var(--line);
    background: var(--card);
  }
  .rail {
    display: flex;
    flex-direction: column-reverse;
    gap: 2px;
    width: 3px;
    height: 36px;
  }
  .rail em {
    flex: 1;
    border-radius: 2px;
    background: var(--own1, var(--accent));
    opacity: 0.3;
    transition: opacity var(--dur) var(--ease);
  }
  .rail em.on {
    opacity: 1;
  }
  .to {
    flex: 1;
    min-width: 0;
  }
  .to b,
  .to span {
    display: block;
    line-height: 1.45;
  }
  .to b {
    font-size: 13px;
    font-weight: 600;
    color: var(--own1, var(--link));
  }
  .to span {
    font-size: calc(15px * var(--t));
  }
  .pins .rnd {
    width: 40px;
    height: 40px;
    color: var(--tx2);
  }
  .one {
    display: flex;
    align-items: center;
    gap: 8px;
    padding: 4px 8px 4px 16px;
  }
  .one + .one {
    border-top: 1px solid var(--line);
  }
  .one button:first-child {
    flex: 1;
    min-width: 0;
    padding: 6px 0;
    line-height: 1.45;
  }
  .one b,
  .one span {
    display: block;
  }
  .one b {
    font-weight: 600;
  }
  .one span,
  .one .rnd {
    color: var(--tx2);
  }
  .one .rnd {
    width: 40px;
    height: 40px;
  }
  .list {
    flex: 1;
    min-height: 0;
    display: flex;
    flex-direction: column-reverse;
    overflow: hidden auto;
  }
  .all {
    margin-bottom: auto;
    padding: 12px 0 10px;
    width: 100%;
  }
  .load {
    padding: 0 16px;
  }
  .mark {
    padding: 8px 40px;
    text-align: center;
    font-size: 13px;
    color: var(--tx2);
    overflow-wrap: anywhere;
  }
  .day {
    padding-top: 16px;
    font-weight: 500;
  }
  .none {
    display: grid;
    justify-items: center;
    padding: 130px 40px 0;
    text-align: center;
    color: var(--tx2);
  }
  .none h3 {
    margin: 14px 0 4px;
    font: 600 calc(21px * var(--t)) / 1.35 var(--head);
    color: var(--tx);
  }
  .types {
    display: flex;
    gap: 5px;
    padding: 6px 0 4px 26px;
  }
  .types i {
    width: 9px;
    height: 9px;
    border-radius: 50%;
    background: var(--tx3);
    animation: think 1200ms var(--ease) infinite alternate;
  }
  .types i:nth-child(2) {
    animation-delay: 200ms;
  }
  .types i:nth-child(3) {
    animation-delay: 400ms;
  }
  @keyframes think {
    from {
      opacity: 0.25;
    }
  }
  .down {
    position: absolute;
    right: 16px;
    bottom: 104px;
    z-index: 1;
    width: 42px;
    height: 42px;
  }
  .down :global(svg) {
    transform: rotate(90deg);
  }
  footer {
    flex: none;
    padding: 6px 12px 32px;
  }
  .wide {
    width: 100%;
    font-weight: 400;
    font-size: 14.5px;
  }
  .wide b {
    color: var(--link);
  }
  .write {
    display: flex;
    align-items: flex-end;
    gap: 8px;
  }
  .write .rnd {
    width: 46px;
    height: 46px;
  }
  .write label {
    flex: 1;
    min-width: 0;
    padding: 10px 17px;
    border-radius: 23px;
    cursor: text;
  }
  textarea {
    display: block;
    height: 26px;
    font-size: calc(16px * var(--t));
    line-height: 26px;
  }
  .answer > div {
    display: flex;
    align-items: center;
    gap: 10px;
    margin-bottom: 8px;
    padding: 9px 14px 10px 16px;
    border-radius: 18px;
    font-size: 14px;
    background: var(--card);
    box-shadow: var(--card-hi);
  }
  .answer > div > span {
    flex: 1;
    min-width: 0;
    color: var(--tx2);
  }
  .answer b,
  .answer span span {
    display: block;
  }
  .answer b {
    font-weight: 600;
    color: var(--link);
  }
  .answer button {
    display: grid;
    color: var(--tx2);
  }
  .reacts {
    display: flex;
    justify-content: space-between;
    padding: 6px 4px 16px;
  }
  .reacts button {
    display: grid;
    place-items: center;
    width: 56px;
    height: 56px;
    border-radius: 18px;
  }
  .reacts button:hover {
    background: var(--card);
  }
  .reacts .on {
    background: var(--card2);
    box-shadow: inset 0 0 0 2px var(--accent);
  }
  .adds {
    display: grid;
    grid-template-columns: repeat(4, 1fr);
    gap: 18px 0;
    padding: 12px 0 10px;
  }
  .adds button {
    display: grid;
    justify-items: center;
    align-content: start;
    gap: 9px;
    font-weight: 500;
    font-size: 14.5px;
    text-align: center;
  }
  .adds i {
    width: 66px;
    height: 66px;
    color: #fff;
    box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.35), 0 12px 20px -12px rgba(0, 0, 0, 0.7);
  }
  .full {
    position: absolute;
    inset: 0;
    z-index: 9;
    display: grid;
    align-content: center;
    background: #000;
    color: #fff;
  }
  .full img {
    width: 100%;
    max-height: 800px;
    object-fit: contain;
  }
  .full p {
    padding: 16px 24px;
    text-align: center;
    overflow-wrap: anywhere;
  }
</style>
