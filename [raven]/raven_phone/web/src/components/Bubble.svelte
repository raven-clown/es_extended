<script>
  import Avatar from "./Avatar.svelte";
  import Icon from "./Icon.svelte";
  import Leaf from "./Leaf.svelte";
  import Reaction from "./Reaction.svelte";
  import Money from "./bank/Money.svelte";
  import Ticket from "./due/Small.svelte";
  import Small from "./envelope/Small.svelte";
  import { brief, placeName, whoIs } from "../lib/chats.svelte.js";
  import { hold } from "../lib/hold.js";
  import { faceOf, nameOf } from "../lib/people.svelte.js";
  import { number, phone, pictureUrl, t } from "../lib/phone.svelte.js";
  import { dayOf, hourOf } from "../lib/plans.svelte.js";
  import { clockText } from "../lib/rules.js";
  import { ACCOUNT, BILL, CARD, DATE, DUE, ENVELOPE, GONE, GROUP, PAID, PICTURE, PLACE, TEXT, countReactions, frame, readBody } from "../lib/talk.js";

  let { room, m, first, last, note = null, onmenu = null, onopen, onjump = null, onretry } = $props();
  const mine = $derived(m.sender === phone.me.uid);
  const group = $derived(room.kind === GROUP && !mine);
  const who = $derived(group ? whoIs(room, m.sender) : null);
  const v = $derived(readBody(m.kind, m.body));
  const at = $derived(new Date(m.at));
  const time = $derived(clockText(at.getHours() * 60 + at.getMinutes(), phone.settings?.hour24 !== false));
  const marks = $derived(m.id ? countReactions(room.reactions[m.id], phone.me.uid) : []);
  const to = $derived(m.ref ? room.messages.find((o) => o.id === m.ref) || room.refs[m.ref] || { sender: 0, kind: GONE, body: "" } : null);
  const size = $derived(m.kind === PICTURE ? frame(v.width, v.height) : null);
  let broken = $state(false);
  const menu = () => onmenu && m.kind !== GONE && !m.failed && m.id && onmenu(m);
  const press = () => {
    if (m.failed) onretry(m);
    else if ([PICTURE, PLACE, CARD, DATE, ACCOUNT, BILL, ENVELOPE, DUE].includes(m.kind)) onopen(m, v);
    else menu();
  };
</script>

<div class="line" class:mine class:first class:last class:marked={marks.length}>
  {#if group}<span class="side">{#if last}<Avatar name={who.name} picture={who.picture} size={32} />{/if}</span>{/if}
  <div class="col">
    {#if first && (group || m.by) && !mine}<small class="name cut">{group ? who.name : m.by}</small>{/if}
    <div class="hug" data-id={m.id}>
      <button class="bub k{m.kind}" class:wait={!m.id && !m.failed} class:failed={m.failed} onclick={press} use:hold={menu}>
        {#if to}<span class="ref" role="link" tabindex="-1" onclick={(e) => { e.stopPropagation(); onjump(m.ref); }} onkeydown={null}><b class="cut">{to.sender ? whoIs(room, to.sender).name : ""}</b><span class="cut">{brief(to.kind, to.body)}</span></span>{/if}
        {#if m.kind === TEXT}<span class="tx">{v.text}</span>
        {:else if m.kind === GONE}<span class="tx gone">{t("chat_unsent")}</span>
        {:else if m.kind === PICTURE}
          <span class="pic" style:width="{size.width}px" style:height="{size.height}px">
            {#if broken}<Icon name="photo" size={30} />{:else}<img src={pictureUrl(v.name, true)} alt="" loading="lazy" onerror={() => (broken = true)} />{/if}
          </span>
          {#if v.text}<span class="tx cap" style:max-width="{size.width}px">{v.text}</span>{/if}
        {:else if m.kind === PLACE}
          <span class="map"><svg viewBox="0 0 230 104" preserveAspectRatio="xMidYMid slice"><rect width="230" height="104" fill="#243446" /><path d="M-10 86C40 70 60 96 120 78s90-6 130-24v60H-10z" fill="#1d5474" /><g fill="none" stroke="#405a74" stroke-width="7"><path d="M-5 34 235 20M52-5l18 80M150-5l10 72" /></g><g fill="none" stroke="#33485e" stroke-width="3"><path d="M100-5l12 80M-5 58l160-10M190-5l6 60" /></g></svg><i><Icon name="pin" size={27} width={2} /></i></span>
          <span class="tx cap"><b>{t("chat_place")}</b>{#await placeName(v.x, v.y) then name}{name}{/await}</span>
        {:else if m.kind === DATE}
          <span class="card"><Leaf at={v.at} size={50} /><span><b class="two">{v.title}</b>{dayOf(v.at, false)} {hourOf(v.at)}</span></span>
        {:else if m.kind === CARD}
          <span class="card"><Avatar name={nameOf(v.number, v.name)} picture={faceOf(v.number)} size={46} /><span><b class="cut">{v.name}</b>{number(v.number)}</span></span>
        {:else if m.kind === ENVELOPE}<Small room={room.id} message={m.id} />
        {:else if m.kind === DUE}<Ticket {room} message={m.id} {v} {mine} />
        {:else if m.kind >= ACCOUNT && m.kind <= PAID}<Money kind={m.kind} {v} {mine} who={whoIs(room, m.sender)} to={v.uid ? whoIs(room, v.uid).name : ""} />
        {/if}
      </button>
      {#if onmenu && m.id && m.kind !== GONE}<button class="dots" onclick={menu} aria-label={t("chat_more")} tabindex="-1"><Icon name="more" size={20} width={2.6} /></button>{/if}
      {#if marks.length}<button class="marks" onclick={menu}>{#each marks as one (one.kind)}<i class:own={one.mine}><Reaction kind={one.kind} size={17} />{#if one.count > 1}{one.count}{/if}</i>{/each}</button>{/if}
    </div>
    {#if m.failed}<small class="foot bad">{t("chat_failed")}</small>
    {:else if last}<small class="foot">{time}{#if note}<b>{note}</b>{/if}</small>{/if}
  </div>
</div>

<style>
  .line {
    display: flex;
    align-items: flex-end;
    gap: 8px;
    padding: 1.5px 14px;
  }
  .line.first {
    padding-top: 7px;
  }
  .side {
    width: 32px;
    flex: none;
    margin-bottom: 21px;
  }
  .col {
    display: grid;
    justify-items: start;
    max-width: 318px;
    min-width: 0;
  }
  .mine .col {
    justify-items: end;
    margin-left: auto;
  }
  .name {
    max-width: 260px;
    margin: 0 13px 3px;
    font-size: 13px;
    font-weight: 500;
    color: var(--tx2);
  }
  .hug {
    position: relative;
    display: flex;
    max-width: 100%;
    border-radius: 20px;
    transition: box-shadow var(--dur) var(--ease);
  }
  .hug:global(.found) {
    box-shadow: 0 0 0 3px rgba(10, 175, 251, 0.55);
  }
  .marked .hug {
    margin-bottom: 18px;
  }
  .bub {
    display: block;
    max-width: 100%;
    min-width: 0;
    overflow: hidden;
    border-radius: 20px;
    color: var(--tx);
    background: var(--card);
    box-shadow: var(--card-hi);
    font-size: calc(16px * var(--t));
    line-height: 1.45;
    transition: opacity var(--dur) var(--ease), filter var(--dur-fast) var(--ease);
  }
  .bub:hover {
    filter: brightness(1.06);
  }
  .line:not(.mine):not(.last) .bub {
    border-bottom-left-radius: 7px;
  }
  .line:not(.mine):not(.first) .bub {
    border-top-left-radius: 7px;
  }
  .mine:not(.last) .bub {
    border-bottom-right-radius: 7px;
  }
  .mine:not(.first) .bub {
    border-top-right-radius: 7px;
  }
  .mine .bub {
    color: #fff;
    background: linear-gradient(180deg, var(--own1, #1f9ff0), var(--own2, #0b7fdc));
    box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.24), 0 10px 18px -14px rgba(0, 0, 0, 0.7);
  }
  .bub.wait {
    opacity: 0.6;
  }
  .bub.failed {
    background: var(--card);
    color: var(--tx);
    box-shadow: inset 0 0 0 1.5px var(--red);
  }
  .bub.k10,
  .bub.k11,
  .mine .bub.k10,
  .mine .bub.k11 {
    background: none;
    box-shadow: none;
  }
  .bub.k11 {
    overflow: visible;
  }
  .bub.k0,
  .mine .bub.k0 {
    background: none;
    color: var(--tx2);
    box-shadow: inset 0 0 0 1px var(--line);
  }
  .tx {
    display: block;
    padding: 8px 14px 9px;
    white-space: pre-wrap;
    overflow-wrap: anywhere;
  }
  .tx.gone {
    font-size: calc(14.5px * var(--t));
  }
  .cap b {
    display: block;
    font-weight: 600;
  }
  .k3 .cap {
    width: 230px;
    font-size: calc(14.5px * var(--t));
  }
  .ref {
    display: block;
    margin: 6px 6px 0;
    padding: 6px 11px 7px;
    border-radius: 14px;
    font-size: calc(14px * var(--t));
    line-height: 1.4;
    background: var(--card2);
  }
  .mine .ref {
    background: rgba(255, 255, 255, 0.17);
  }
  .ref b,
  .ref span {
    display: block;
  }
  .ref b {
    font-weight: 600;
  }
  .pic {
    display: grid;
    place-items: center;
    color: var(--tx3);
    background: var(--card2);
  }
  .pic img {
    width: 100%;
    height: 100%;
    object-fit: cover;
  }
  .map {
    position: relative;
    display: block;
    width: 230px;
    height: 104px;
  }
  .map svg {
    display: block;
    width: 100%;
    height: 100%;
  }
  .map i {
    position: absolute;
    left: 50%;
    top: 50%;
    display: grid;
    place-items: center;
    width: 44px;
    height: 44px;
    margin: -22px;
    border-radius: 50%;
    color: #fff;
    background: linear-gradient(180deg, #36bcff, #0a94ee);
    box-shadow: 0 0 0 5px rgba(255, 255, 255, 0.9), 0 10px 18px rgba(0, 0, 0, 0.45);
  }
  .card {
    display: flex;
    align-items: center;
    gap: 12px;
    width: 246px;
    padding: 12px 14px;
    font-size: calc(14.5px * var(--t));
  }
  .card span {
    min-width: 0;
  }
  .card b:not(.two) {
    display: block;
  }
  .card b {
    font: 600 calc(16.5px * var(--t)) / 1.35 var(--head);
  }
  .two {
    display: -webkit-box;
    -webkit-line-clamp: 2;
    -webkit-box-orient: vertical;
    overflow: hidden;
    overflow-wrap: anywhere;
  }
  .dots {
    position: absolute;
    top: 50%;
    left: 100%;
    display: grid;
    place-items: center;
    width: 32px;
    height: 32px;
    margin: -16px 0 0 4px;
    border-radius: 50%;
    color: var(--tx2);
    opacity: 0;
    transition: opacity var(--dur-fast) var(--ease);
  }
  .mine .dots {
    left: auto;
    right: 100%;
    margin: -16px 4px 0 0;
  }
  .line:hover .dots {
    opacity: 1;
  }
  .marks {
    position: absolute;
    left: 10px;
    bottom: -18px;
    display: flex;
    gap: 3px;
    padding: 3px 5px;
    border-radius: 14px;
    background: var(--card2);
    box-shadow: 0 0 0 2px var(--bg);
  }
  .mine .marks {
    left: auto;
    right: 10px;
  }
  .marks i {
    display: flex;
    align-items: center;
    gap: 3px;
    padding: 0 3px;
    border-radius: 10px;
    font: 600 12.5px/19px var(--head);
    color: var(--tx2);
  }
  .marks .own {
    color: var(--link);
  }
  .foot {
    margin: 3px 8px 2px;
    font-size: 12.5px;
    color: var(--tx2);
  }
  .foot b {
    margin-left: 7px;
    font-weight: 500;
  }
  .foot.bad {
    color: var(--red);
  }
</style>
