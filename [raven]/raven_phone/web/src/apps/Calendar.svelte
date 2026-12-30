<script>
  import { untrack } from "svelte";
  import Avatar from "../components/Avatar.svelte";
  import Confirm from "../components/Confirm.svelte";
  import Icon from "../components/Icon.svelte";
  import Leaf from "../components/Leaf.svelte";
  import Month from "../components/Month.svelte";
  import Page from "../components/Page.svelte";
  import Row from "../components/Row.svelte";
  import Sheet from "../components/Sheet.svelte";
  import Skeleton from "../components/Skeleton.svelte";
  import Wheel from "../components/Wheel.svelte";
  import { chats, loadChats, roomFace, roomName, rowOf } from "../lib/chats.svelte.js";
  import { fold } from "../lib/motion.js";
  import { ask } from "../lib/nui.js";
  import { complain, openApp, phone, t } from "../lib/phone.svelte.js";
  import { byDay, coming, dayKey, monthDays } from "../lib/plan.js";
  import { againText, dayOf, dropPlan, hourOf, loadPlans, mayChange, plans, remindText, savePlan } from "../lib/plans.svelte.js";
  import { DESK, SERVICE } from "../lib/talk.js";

  const OWN = "#2ba9ff";
  const SHARED = "#a184f5";
  let { active } = $props();
  let picked = $state(new Date(new Date().setHours(0, 0, 0, 0)));
  let view = $state({ y: picked.getFullYear(), m: picked.getMonth() });
  let month = $state();
  let open = $state(null);
  let form = $state(null);
  let part = $state(null);
  let sheet = $state(null);
  let notes = $state(null);
  let asking = $state(false);
  let saving = $state(false);

  $effect(() => {
    if (!active) return;
    untrack(() => {
      loadPlans();
      if (!chats.list && !chats.failed) loadChats();
    });
  });
  $effect(() => {
    if (phone.go?.id !== "calendar" || !plans.list) return;
    const { page, data } = $state.snapshot(phone.go);
    phone.go = null;
    untrack(() => {
      form = null;
      open = null;
      if (page === "new") return add(data?.chat || null);
      const plan = plans.list.find((p) => p.id === data?.id);
      if (!plan) return complain("plan_gone");
      show(new Date((data.at || plan.at) * 1000));
      open = { id: plan.id, at: data.at || plan.at };
    });
  });

  function show(d) {
    picked = new Date(d.getFullYear(), d.getMonth(), d.getDate());
    view = { y: d.getFullYear(), m: d.getMonth() };
  }
  const title = $derived(new Date(view.y, view.m, 1).toLocaleDateString(t("date_locale"), { month: "long" }));
  const days = $derived(monthDays(view.y, view.m));
  const map = $derived(byDay(plans.list || [], days[0].date.getTime() / 1000, days[days.length - 1].date.getTime() / 1000 + 90000));
  const list = $derived(map.get(dayKey(picked)) || []);
  const next = $derived(coming(plans.list || [], phone.now / 1000, 4).filter((v) => dayKey(new Date(v.at * 1000)) !== dayKey(picked)).slice(0, 3));
  const color = (plan) => (plan.chat ? SHARED : OWN);
  const marks = (key) => [...new Set((map.get(key) || []).map((v) => color(v.plan)))];
  const room = (plan) => (plan.chat ? rowOf(plan.chat) : null);
  const isToday = $derived(dayKey(picked) === dayKey(new Date(phone.now)));
  const heading = $derived(isToday ? t("today") : picked.toLocaleDateString(t("date_locale"), { weekday: "long", day: "numeric", month: "long" }));
  const plan = $derived(open && plans.list?.find((p) => p.id === open.id));
  const under = (p) => [room(p) && roomName(room(p)), p.again ? againText(p.again) : ""].filter(Boolean).join(", ");

  function add(chat = null) {
    const now = new Date();
    const at = new Date(picked);
    if (at < now) at.setTime(new Date(now).setHours(0, 0, 0, 0));
    at.setHours(dayKey(at) === dayKey(now) ? now.getHours() + 1 : 12);
    part = null;
    form = { id: null, chat, title: "", note: "", at: at.getTime() / 1000, remind: phone.cfg.plans.remind.includes(30) ? 30 : phone.cfg.plans.remind[0], again: 0 };
  }
  function edit() {
    part = null;
    form = { ...$state.snapshot(plan) };
  }
  const when = $derived(form ? new Date(form.at * 1000) : null);
  const setDay = (d) => (form.at = new Date(d.getFullYear(), d.getMonth(), d.getDate(), when.getHours(), when.getMinutes()).getTime() / 1000);
  const setTime = (h, m) => (form.at = new Date(when.getFullYear(), when.getMonth(), when.getDate(), h, m).getTime() / 1000);
  async function save() {
    if (saving) return;
    saving = true;
    const done = await savePlan({ ...form, title: form.title.trim() });
    saving = false;
    if (!done) return;
    form = null;
    show(new Date(done.at * 1000));
    open = { id: done.id, at: done.at };
  }
  async function drop() {
    const { id } = plan;
    if (await dropPlan(id)) open = null;
  }

  async function attach() {
    sheet = "note";
    const { value, why } = await ask("self", "notes");
    if (why) complain(why);
    notes = (Array.isArray(value) ? value : []).map(([id, name, body]) => ({ id, name, body }));
  }
  function take(n) {
    sheet = null;
    form.note = [form.note.trim(), n.name, n.body].filter(Boolean).join("\n").slice(0, phone.cfg.plans.note);
  }
  const rooms = $derived((chats.list || []).filter((r) => r.kind !== SERVICE && r.kind !== DESK));
  const focus = (node) => setTimeout(() => node.focus({ preventScroll: true }), 260);
</script>

{#snippet entry(p, at, far)}
  <button class="plan" class:past={at + 3600 < phone.now / 1000} onclick={() => (open = { id: p.id, at })}>
    <time class:far>{hourOf(at)}{#if far}<small>{dayOf(at, false)}</small>{/if}</time>
    <i style:background={color(p)}></i>
    <span><b class="cut">{p.title}</b><small class="cut">{under(p) || p.note.split("\n")[0]}</small></span>
    {#if p.note}<Icon name="note" size={18} />{/if}
    {#if p.remind >= 0}<Icon name="bell" size={18} />{/if}
  </button>
{/snippet}

<Page {title}>
  {#snippet right()}
    <button class="rnd bar press" style="width:46px;height:46px" onclick={() => month.turn(-1)} aria-label={t("month_before")}><Icon name="back" size={23} width={2} /></button>
    <button class="rnd bar press" style="width:46px;height:46px" onclick={() => month.turn(1)} aria-label={t("month_after")}><Icon name="next1" size={23} width={2} /></button>
    <button class="rnd blue press" style="width:46px;height:46px" onclick={() => add()} disabled={!plans.list} aria-label={t("plan_new")}><Icon name="plus" size={24} width={2.2} /></button>
  {/snippet}
  <Month bind:this={month} bind:view {picked} {marks} head={false} onpick={(d) => (picked = d)} />
  <div class="head"><h3>{heading}</h3>{#if !isToday}<button class="press" onclick={() => show(new Date())}>{t("today")}</button>{/if}</div>
  {#if !plans.list}<Skeleton rows={2} height={64} />
  {:else}
    {#if list.length}<div class="group">{#each list as { plan: p, at } (`${p.id} ${at}`)}{@render entry(p, at, false)}{/each}</div>
    {:else}<button class="free press" onclick={() => add()}>{t("plans_none")}<b>{t("plan_new")}</b></button>{/if}
    {#if next.length}
      <div class="head"><h3>{t("plans_next")}</h3></div>
      <div class="group">{#each next as { plan: p, at } (p.id)}{@render entry(p, at, true)}{/each}</div>
    {/if}
  {/if}
</Page>

{#if plan}
  <Page onback={() => (open = null)}>
    {#snippet right()}
      {#if mayChange(plan)}
        <button class="rnd bar press" style="width:46px;height:46px" onclick={edit} aria-label={t("plan_edit")}><Icon name="edit" size={23} /></button>
        <button class="rnd bar press" style="width:46px;height:46px" onclick={() => (asking = true)} aria-label={t("delete")}><Icon name="trash" size={22} /></button>
      {/if}
    {/snippet}
    <div class="big"><Leaf at={open.at} size={86} /><div><h2>{plan.title}</h2><p>{dayOf(open.at)}</p><strong>{hourOf(open.at)}</strong></div></div>
    <div class="group">
      <Row icon="bell" label={remindText(plan.remind)} />
      {#if plan.again}<Row icon="again" label={againText(plan.again)} />{/if}
      {#if room(plan)}<Row label={roomName(room(plan))} text={t("plan_shared")} go onclick={() => openApp("messages", { page: "chat", data: { id: plan.chat } })}>{#snippet lead()}<Avatar name={roomName(room(plan))} picture={roomFace(room(plan))} size={38} />{/snippet}</Row>{/if}
    </div>
    {#if plan.note}<div class="paper">{plan.note}</div>{/if}
  </Page>
{/if}

{#if form}
  <Page title={t(form.id ? "plan_edit" : "plan_new")} onback={() => (form = null)}>
    {#snippet foot()}<button class="btn main press" style="width:100%" onclick={save} disabled={!form.title.trim() || saving}>{t("save")}</button>{/snippet}
    <div class="group"><label class="field"><span>{t("plan_title_field")}</span><input bind:value={form.title} maxlength={phone.cfg.plans.title} placeholder={t("plan_title_hint")} use:focus /></label></div>
    <div class="group gap">
      <Row icon="date" label={t("plan_day")} value={dayOf(form.at, false)} onclick={() => (part = part === "day" ? null : "day")} />
      {#if part === "day"}<div class="pick" transition:fold={{}}><Month picked={when} onpick={setDay} /></div>{/if}
      <Row icon="clock" label={t("plan_hour")} value={hourOf(form.at)} onclick={() => (part = part === "hour" ? null : "hour")} />
      {#if part === "hour"}<div class="wheels" transition:fold={{}}><Wheel value={when.getHours()} count={24} onchange={(h) => setTime(h, when.getMinutes())} /><b>:</b><Wheel value={when.getMinutes()} count={60} onchange={(m) => setTime(when.getHours(), m)} /></div>{/if}
      <Row icon="bell" label={t("plan_remind")} value={remindText(form.remind)} onclick={() => (sheet = "remind")} />
      <Row icon="again" label={t("plan_again")} value={againText(form.again)} onclick={() => (sheet = "again")} />
    </div>
    <div class="group gap">
      <Row icon="people" label={t("plan_for")} value={form.chat ? (rowOf(form.chat) ? roomName(rowOf(form.chat)) : "") : t("plan_me")} onclick={form.id ? null : () => (sheet = "who")} />
    </div>
    {#if form.chat && !form.id}<p class="hint">{t("plan_chat_text")}</p>{/if}
    <div class="group gap">
      <label class="field"><span>{t("field_note")}</span><textarea rows="4" bind:value={form.note} maxlength={phone.cfg.plans.note}></textarea></label>
      <Row icon="note" label={t("plan_attach")} onclick={attach} />
    </div>
  </Page>
{/if}

{#if sheet === "remind"}
  <Sheet title={t("plan_remind")} onclose={() => (sheet = null)}><div class="group">{#each phone.cfg.plans.remind as m (m)}<Row label={remindText(m)} check={form.remind === m} onclick={() => { form.remind = m; sheet = null; }} />{/each}</div></Sheet>
{:else if sheet === "again"}
  <Sheet title={t("plan_again")} onclose={() => (sheet = null)}><div class="group">{#each [0, 1, 2, 3, 4] as v (v)}<Row label={againText(v)} check={form.again === v} onclick={() => { form.again = v; sheet = null; }} />{/each}</div></Sheet>
{:else if sheet === "who"}
  <Sheet title={t("plan_for")} onclose={() => (sheet = null)}>
    <div class="group tall">
      <Row icon="user" label={t("plan_me")} check={!form.chat} onclick={() => { form.chat = null; sheet = null; }} />
      {#each rooms as r (r.id)}<Row label={roomName(r)} check={form.chat === r.id} onclick={() => { form.chat = r.id; sheet = null; }}>{#snippet lead()}<Avatar name={roomName(r)} picture={roomFace(r)} size={38} />{/snippet}</Row>{/each}
    </div>
  </Sheet>
{:else if sheet === "note"}
  <Sheet title={t("plan_attach")} onclose={() => (sheet = null)}>
    {#if !notes}<Skeleton rows={3} height={60} />
    {:else if !notes.length}<p class="hint">{t("notes_none")}</p>
    {:else}<div class="group tall">{#each notes as n (n.id)}<Row icon="note" label={n.name || n.body.split("\n")[0].slice(0, 60) || t("note_empty")} text={n.name ? n.body.split("\n")[0].slice(0, 80) : ""} onclick={() => take(n)} />{/each}</div>{/if}
  </Sheet>
{/if}
{#if asking}<Confirm text={t(plan?.chat ? "plan_delete_chat" : "plan_delete")} yes={t("delete")} onyes={drop} onclose={() => (asking = false)} />{/if}

<style>
  .head {
    display: flex;
    align-items: center;
    justify-content: space-between;
    min-height: 36px;
    margin: 14px 6px 8px;
  }
  .head h3 {
    font: 600 calc(18px * var(--t)) / 1.4 var(--head);
  }
  .head button {
    padding: 5px 12px;
    font-weight: 500;
    font-size: 15px;
    color: var(--link);
  }
  .plan {
    position: relative;
    display: flex;
    align-items: center;
    gap: 13px;
    width: 100%;
    min-height: 66px;
    padding: 9px 16px;
    transition: background-color var(--dur-fast) var(--ease);
  }
  .plan:hover {
    background: var(--line);
  }
  .plan + .plan::before {
    content: "";
    position: absolute;
    left: 16px;
    right: 16px;
    top: 0;
    height: 1px;
    background: var(--line);
  }
  time {
    flex: none;
    min-width: 58px;
    font: 600 17px/1.35 var(--head);
  }
  .far {
    width: 84px;
  }
  time small,
  .plan span small {
    display: block;
    font: 400 calc(13.5px * var(--t)) / 1.45 var(--body);
    color: var(--tx2);
  }
  .plan i {
    flex: none;
    width: 4px;
    height: 38px;
    border-radius: 2px;
  }
  .plan span {
    flex: 1;
    min-width: 0;
  }
  .plan b {
    display: block;
    font-weight: 500;
    font-size: calc(16.5px * var(--t));
  }
  .plan > :global(svg) {
    flex: none;
    color: var(--tx3);
  }
  .plan > :global(svg + svg) {
    margin-left: -6px;
  }
  .past > * {
    opacity: 0.5;
  }
  .free {
    display: flex;
    align-items: center;
    justify-content: space-between;
    width: 100%;
    min-height: 60px;
    padding: 0 18px;
    border-radius: 20px;
    color: var(--tx2);
    background: var(--card);
    box-shadow: var(--card-hi);
  }
  .free b {
    font-weight: 500;
    color: var(--link);
  }
  .big {
    display: flex;
    gap: 20px;
    padding: 10px 6px 24px;
  }
  .big > div {
    flex: 1;
    min-width: 0;
  }
  .big h2 {
    font: 600 calc(24px * var(--t)) / 1.35 var(--head);
    overflow-wrap: anywhere;
  }
  .big p {
    color: var(--tx2);
  }
  .big strong {
    font: 600 30px/1.3 var(--head);
  }
  .paper {
    margin-top: 16px;
    padding: 17px 19px 22px;
    border-radius: 6px 20px 20px 20px;
    font-size: calc(16px * var(--t));
    line-height: 1.65;
    white-space: pre-line;
    overflow-wrap: anywhere;
    color: #2e2a20;
    background: linear-gradient(165deg, #fdf9ec, #f1e7cb);
    box-shadow: inset 0 1px 0 #fff, 0 12px 20px -14px rgba(0, 0, 0, 0.6);
  }
  :global(.dark) .paper {
    color: #f0e8d3;
    background: linear-gradient(165deg, #2f2b22, #232019);
    box-shadow: inset 0 1px 0 rgba(255, 240, 200, 0.13), 0 12px 20px -14px rgba(0, 0, 0, 0.9);
  }
  .gap {
    margin-top: 16px;
  }
  .pick {
    padding: 8px 10px 4px;
    border-top: 1px solid var(--line);
  }
  .wheels {
    display: flex;
    justify-content: center;
    align-items: center;
    gap: 14px;
    border-top: 1px solid var(--line);
    background: linear-gradient(var(--card2), var(--card2)) center / calc(100% - 32px) 50px no-repeat;
  }
  .wheels b {
    font: 600 30px var(--head);
  }
  .tall {
    max-height: 520px;
    overflow: hidden auto;
  }
</style>
