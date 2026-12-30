<script>
  import { untrack } from "svelte";
  import Adds from "../components/Adds.svelte";
  import Avatar from "../components/Avatar.svelte";
  import Bubble from "../components/Bubble.svelte";
  import Confirm from "../components/Confirm.svelte";
  import Icon from "../components/Icon.svelte";
  import Photo from "../components/Photo.svelte";
  import PickPicture from "../components/PickPicture.svelte";
  import Row from "../components/Row.svelte";
  import Sheet from "../components/Sheet.svelte";
  import Skeleton from "../components/Skeleton.svelte";
  import Writer from "../components/Writer.svelte";
  import { callBack, calls, reachable } from "../lib/calls.svelte.js";
  import { brief, dayName, placeName } from "../lib/chats.svelte.js";
  import { copyText } from "../lib/copy.js";
  import { callerFace, callerLetters, callerName, close, desk, giveBack, loadBefore, loadTalk, read, requestOf, seeingDesk, serviceName, showWay, stateText, take, write } from "../lib/desk.svelte.js";
  import { fade, fold, page, pop } from "../lib/motion.js";
  import { send } from "../lib/nui.js";
  import { can, complain, phone, say, t } from "../lib/phone.svelte.js";
  import { photos } from "../lib/photos.svelte.js";
  import { CLOSED, WAITING } from "../lib/request.js";
  import { EVENT, PICTURE, PLACE, TEXT, lines, readBody } from "../lib/talk.js";

  let { id: given, active, onback } = $props();
  const id = untrack(() => given);
  // Stays readable while the page slides away
  let last = null;
  let words = null;
  const r = $derived((last = requestOf(id) || last));
  const talk = $derived((words = desk.talks[id] || words));

  const all = $derived(talk ? lines([...talk.messages, ...talk.waiting]) : []);
  const over = $derived(r?.state === CLOSED);
  const mine = $derived(!!r?.holder && !over);
  const placed = $derived(r && r.x !== null);
  let area = $state("");
  $effect(() => {
    if (placed) placeName(r.x, r.y).then((name) => (area = name));
  });
  $effect(() => {
    if (active && r?.unread && talk?.ready && seeingDesk(id)) untrack(() => read(id));
  });

  let list = $state();
  let far = $state(false);
  let text = $state("");
  let box = $state();
  let sheet = $state(null);
  let photo = $state(null);
  let menu = $state(null);

  function scrolled() {
    far = list.scrollTop < -300;
    if (talk?.more && !talk.busy && list.scrollHeight + list.scrollTop - list.clientHeight < 400) loadBefore(id);
  }
  const down = () => list?.scrollTo({ top: 0, behavior: "smooth" });
  function post(kind, body) {
    if (list) list.scrollTop = 0;
    write(id, kind, body);
  }
  function submit() {
    const clean = text.trim();
    if (!clean) return;
    text = "";
    box?.grow();
    post(TEXT, clean);
  }
  async function place() {
    sheet = null;
    const at = await send("spot");
    if (at?.x !== undefined) post(PLACE, `${at.x} ${at.y}`);
  }
  function photoOf(chosen) {
    sheet = null;
    const p = photos.list?.find((v) => v.name === chosen);
    post(PICTURE, `${chosen} ${p?.width || 1} ${p?.height || 1} ${text.trim()}`);
    text = "";
    box?.grow();
  }
  const adds = $derived([
    phone.cfg.pictures.enable && { label: t("chat_picture"), icon: "photo", color: "#ffa76b,#e2604a", onclick: () => (sheet = "photo") },
    can("places") && { label: t("chat_place_mine"), icon: "pin", color: "#41d6a3,#0a8f78", onclick: place },
  ].filter(Boolean));

  function openIt(m, v) {
    if (m.kind === PICTURE) photo = v;
    else if (m.kind === PLACE && (mine || m.sender === phone.me.uid)) showWay(v);
    else if (m.kind === PLACE && !over) complain("desk_take_first");
  }
  const copies = (m) => [TEXT, PICTURE].includes(m.kind) && readBody(m.kind, m.body).text;
  async function end(how) {
    sheet = null;
    if (await close(id, how)) onback();
  }
</script>

{#if r}
  <section class="chat" in:page|global={{}} out:page|global={{}}>
    <header>
      <button class="rnd bar press" onclick={onback} aria-label={t("back")}><Icon name="back" size={26} width={2} /></button>
      <div class="who"><Avatar name={callerLetters(r)} picture={callerFace(r)} size={42} /><span><b class="cut">{callerName(r)}</b><small class="cut">{serviceName(r.service)}</small></span></div>
      {#if reachable(r)}<button class="rnd bar press" disabled={!!calls.trying} onclick={() => callBack(id)} aria-label={t("desk_call")} title={t("desk_call")} transition:pop={{}}><Icon name="phone" size={23} /></button>{/if}
    </header>

    <div class="case">
      <div class="at">
        <i class="rnd"><Icon name="pin" size={21} /></i>
        <span><b class="cut">{placed ? area || " " : t("desk_no_place")}</b><small class="cut">{stateText(r)}</small></span>
        {#if mine && placed}<button class="way press" onclick={() => showWay(r)} transition:fade={{}}>{t("desk_way")}</button>{/if}
      </div>
      {#if mine}
        <div class="acts" transition:fold={{}}>
          <div>
            <button class="btn press" disabled={desk.trying} onclick={() => giveBack(id)}>{t("desk_give")}</button>
            {#if r.taker === phone.me.uid}<button class="btn press" disabled={desk.trying} onclick={() => (sheet = "close")}>{t("desk_close")}</button>{/if}
          </div>
        </div>
      {/if}
    </div>

    <div class="list" bind:this={list} onscroll={scrolled}>
      <div class="all">
        {#if !talk?.ready}<div class="load"><Skeleton rows={4} height={56} /></div>
        {:else}
          {#if talk.busy}<p class="mark">{t("chat_loading")}</p>{/if}
          {#each all as one (one.key)}
            {#if one.day}<p class="mark day">{dayName(one.day)}</p>
            {:else if one.m.kind === EVENT}<p class="mark">{brief(EVENT, one.m.body)}</p>
            {:else}<Bubble room={talk} m={one.m} first={one.first} last={one.last} onmenu={copies(one.m) ? (m) => (menu = m) : null} onopen={openIt} onretry={(m) => write(id, m.kind, m.body, m)} />{/if}
          {/each}
        {/if}
      </div>
    </div>

    {#if far}<button class="rnd bar down press" onclick={down} aria-label={t("chat_down")} transition:pop={{}}><Icon name="next1" size={20} width={2.2} /></button>{/if}

    <footer>
      {#if mine}<div in:fade={{}} out:fade={{}}><Writer bind:this={box} bind:value={text} onsend={submit} onadd={adds.length ? () => (sheet = "add") : null} /></div>
      {:else if !over && r.state === WAITING && !r.own}<div in:fade={{}} out:fade={{}}><button class="btn main press take" disabled={desk.trying} onclick={() => take(id)}>{t("desk_take")}</button></div>
      {:else}<p in:fade={{}} out:fade={{}}>{t(over ? "desk_over" : r.own ? "desk_own" : "desk_theirs")}</p>{/if}
    </footer>
  </section>
{:else}<section class="chat"></section>{/if}

{#if sheet === "add"}<Adds items={adds} onclose={() => (sheet = null)} />
{:else if sheet === "photo"}<PickPicture onclose={() => (sheet = null)} onpick={photoOf} />
{:else if sheet === "close" && r?.ends}
  <Sheet title={t("desk_how")} onclose={() => (sheet = null)}>
    <div class="group">{#each r.ends as name, i (name)}<Row label={t(`desk_end_${name}`)} onclick={() => end(i + 1)} />{/each}</div>
  </Sheet>
{:else if sheet === "close"}<Confirm text={t("desk_close_text")} yes={t("desk_close")} bad={false} onyes={() => end(null)} onclose={() => (sheet = null)} />{/if}
{#if menu}
  <Sheet onclose={() => (menu = null)}>
    <div class="group"><Row icon="copy" label={t("chat_copy")} onclick={() => { copyText(readBody(menu.kind, menu.body).text); menu = null; say(t("copied")); }} /></div>
  </Sheet>
{/if}
{#if photo}<Photo {photo} onclose={() => (photo = null)} />{/if}

<style>
  .chat {
    position: absolute;
    inset: 0;
    z-index: 3;
    isolation: isolate;
    display: flex;
    flex-direction: column;
    background: var(--bg);
  }
  header {
    flex: none;
    display: flex;
    align-items: center;
    gap: 10px;
    padding: 60px 16px 10px;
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
  .who span {
    min-width: 0;
  }
  .who b,
  .at b {
    display: block;
    font: 600 calc(17px * var(--t)) / 1.35 var(--head);
  }
  .who small {
    display: block;
    font-size: 13px;
    line-height: 1.4;
    color: var(--tx2);
  }
  .case {
    flex: none;
    margin: 2px 14px 0;
    padding: 0 12px;
    border-radius: 20px;
    background: var(--card);
    box-shadow: var(--card-hi);
    position: relative;
    z-index: 1;
  }
  .case::after {
    content: "";
    position: absolute;
    left: -14px;
    right: -14px;
    top: 100%;
    height: 18px;
    pointer-events: none;
    background: linear-gradient(var(--bg), transparent);
  }
  .at {
    display: flex;
    align-items: center;
    gap: 12px;
    min-height: 66px;
  }
  .at i {
    width: 42px;
    height: 42px;
    color: var(--link);
    background: var(--card2);
  }
  .at span {
    flex: 1;
    min-width: 0;
  }
  .at small {
    display: block;
    font-size: calc(14px * var(--t));
    line-height: 1.45;
    color: var(--tx2);
  }
  .way {
    padding: 10px 6px;
    font-weight: 600;
    color: var(--link);
  }
  .acts > div {
    display: flex;
    gap: 10px;
    padding-bottom: 12px;
  }
  .acts .btn {
    flex: 1;
    min-height: 44px;
    padding: 0 10px;
    border-radius: 14px;
    font-size: calc(15.5px * var(--t));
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
    display: grid;
    align-items: end;
    min-height: 88px;
    padding: 6px 12px 32px;
  }
  footer > * {
    grid-area: 1 / 1;
    min-width: 0;
  }
  footer p {
    align-self: center;
    text-align: center;
    font-size: calc(15px * var(--t));
    color: var(--tx2);
  }
  .take {
    width: 100%;
  }
</style>
