<script>
  import Avatar from "../components/Avatar.svelte";
  import Confirm from "../components/Confirm.svelte";
  import Empty from "../components/Empty.svelte";
  import Icon from "../components/Icon.svelte";
  import Page from "../components/Page.svelte";
  import Row from "../components/Row.svelte";
  import Segment from "../components/Segment.svelte";
  import Sheet from "../components/Sheet.svelte";
  import Skeleton from "../components/Skeleton.svelte";
  import { calls, dial, forgetCall, loadHistory } from "../lib/calls.svelte.js";
  import { hold } from "../lib/hold.js";
  import { faceOf, loadPeople, nameOf, people, personOf } from "../lib/people.svelte.js";
  import { number, openApp, phone, services, t } from "../lib/phone.svelte.js";
  import { clockText, digits, spanText } from "../lib/rules.js";
  import { timeOf } from "../lib/talk.js";

  let { active } = $props();
  let tab = $state("past");
  let typed = $state("");
  let menu = $state(null);
  let asking = $state(false);

  $effect(() => {
    if (active && phone.shown && !phone.locked && tab === "past" && (!calls.history || phone.badges.calls)) loadHistory();
  });
  $effect(() => {
    if (phone.go?.id !== "calls") return;
    tab = phone.go.page === "pad" ? "pad" : "past";
    typed = phone.go.data?.number || typed;
    phone.go = null;
  });
  $effect(() => {
    if (tab === "pad") loadPeople();
  });

  const service = (num) => phone.cfg.services.find((s) => s.number === num);
  const toService = (s) => openApp("messages", { page: "chat", data: { number: s.number } });
  // Only one way to reach it needs no question
  const reach = (s) => (!s.write ? dial(s.number) : !s.call ? toService(s) : (asked = s));
  let asked = $state(null);
  const named = (c) => (!c.number ? t("call_hidden") : service(c.number) ? t(`service_${service(c.number).name}`) : nameOf(c.number, c.name));
  // The same person several times in a row is one line
  const past = $derived.by(() => {
    const out = [];
    for (const c of calls.history || []) {
      const before = out[out.length - 1];
      const missed = c.state > 2;
      if (before && before.number === c.number && before.missed === missed && before.out === (c.state === 1)) before.ids.push(c.id);
      else out.push({ ...c, missed, out: c.state === 1, ids: [c.id] });
    }
    return out;
  });
  function when(id) {
    const d = new Date(timeOf(id));
    if (d.toDateString() === new Date(phone.now).toDateString()) return clockText(d.getHours() * 60 + d.getMinutes(), phone.settings?.hour24 !== false);
    return d.toLocaleDateString(t("date_locale"), { day: "numeric", month: "short" });
  }

  const hits = $derived(typed.length >= 2 ? (people.list || []).filter((c) => c.number.includes(typed)).slice(0, 2) : []);
  const press = (v) => typed.length < 15 && (typed += v);
  const key = (e) => {
    if (!active || tab !== "pad" || !phone.shown || phone.locked || calls.now.length || /INPUT|TEXTAREA/.test(document.activeElement?.tagName)) return;
    if (/^\d$/.test(e.key)) press(e.key);
    else if (e.key === "Backspace") typed = typed.slice(0, -1);
    else if (e.key === "Enter" && typed) go();
  };
  async function go() {
    if (!typed) {
      const last = calls.history?.find((c) => c.state === 1 && c.number);
      if (last) typed = last.number;
      return;
    }
    if (await dial(typed)) typed = "";
  }
  const tabs = $derived([{ value: "past", label: t("calls_past") }, { value: "pad", label: t("calls_pad") }, ...(services().length ? [{ value: "services", label: t("calls_services") }] : [])]);
</script>

<svelte:window onkeydown={key} onpaste={(e) => active && tab === "pad" && phone.shown && (typed = digits(e.clipboardData?.getData("text")).slice(0, 15))} />

<Page title={t("app_calls")}>
  {#snippet right()}{#if tab === "past" && calls.history?.length}<button class="rnd bar press" style="width:46px;height:46px" onclick={() => (asking = true)} aria-label={t("calls_clear")}><Icon name="trash" size={22} /></button>{/if}{/snippet}
  <Segment options={tabs} value={tab} onchange={(v) => (tab = v)} />

  {#if tab === "past"}
    <div class="top">
      {#if !calls.history}<Skeleton rows={7} height={64} />
      {:else if !past.length}<Empty icon="phone" title={t("calls_none")} text={t("calls_none_text")} />
      {:else}
        <div class="rows">
          {#each past as c (c.id)}
            <div class="row" class:missed={c.missed} use:hold={() => (menu = c)}>
              <button class="main" onclick={() => (c.number ? dial(c.number) : (menu = c))}>
                <Avatar name={c.number ? named(c) : ""} picture={c.number ? faceOf(c.number, c.picture) : null} size={50} />
                <span class="mid"><b class="cut">{named(c)}{#if c.ids.length > 1}&nbsp;({c.ids.length}){/if}</b><small><Icon name={c.out ? "out" : "in"} size={15} width={2.4} />{c.missed ? t("call_missed") : c.seconds ? spanText(c.seconds * 1000) : t("call_unanswered")}</small></span>
                <time>{when(c.id)}</time>
              </button>
              <button class="more" onclick={() => (menu = c)} aria-label={t("chat_more")}><Icon name="more" size={21} width={2.6} /></button>
            </div>
          {/each}
        </div>
      {/if}
    </div>
  {:else if tab === "pad"}
    <div class="dial">
      <div class="shows">
        <strong class:long={typed.length > 11}>{number(typed)}</strong>
        <div class="hits">{#each hits as c (c.number)}<button class="press" onclick={() => (typed = c.number)}><Avatar name={c.name} picture={faceOf(c.number)} size={26} /><span class="cut">{c.name}</span></button>{/each}</div>
      </div>
      <div class="keys">
        {#each [1, 2, 3, 4, 5, 6, 7, 8, 9] as n (n)}<button class="press" onclick={() => press(String(n))}>{n}</button>{/each}
        <button class="press small" disabled={!typed || !!personOf(typed)} onclick={() => openApp("contacts", { page: "add", data: { number: typed } })} aria-label={t("contact_add")}><Icon name="user" size={27} /></button>
        <button class="press" onclick={() => press("0")}>0</button>
        <button class="press small" disabled={!typed} onclick={() => (typed = typed.slice(0, -1))} aria-label={t("delete")}><Icon name="erase" size={29} /></button>
      </div>
      <button class="rnd go press" onclick={go} disabled={!!calls.trying} aria-label={t("do_call")}><Icon name="phone" size={33} solid /></button>
      {#if phone.settings.hide}<p class="hint">{t("call_hides")}</p>{/if}
    </div>
  {:else}
    <p class="hint" style="margin:18px 8px 12px">{t(services().some((s) => s.write) ? "services_text" : "calls_services_text")}</p>
    <div class="group">{#each services() as s (s.number)}<Row icon={s.call ? "phone" : "chat"} label={t(`service_${s.name}`)} value={s.number} onclick={() => reach(s)} />{/each}</div>
  {/if}
</Page>

{#if menu}
  <Sheet title={named(menu)} onclose={() => (menu = null)}>
    {#if menu.number}<p class="num">{number(menu.number)}</p>{/if}
    <div class="group">
      {#if menu.number}
        <Row icon="phone" label={t("do_call")} onclick={() => { dial(menu.number); menu = null; }} />
        {#if service(menu.number)}
          {#if services().some((s) => s.write && s.number === menu.number)}<Row icon="chat" label={t("do_write")} onclick={() => { toService(menu); menu = null; }} />{/if}
        {:else}
          <Row icon="chat" label={t("do_write")} onclick={() => { openApp("messages", { page: "chat", data: { number: menu.number, name: menu.name, picture: menu.picture } }); menu = null; }} />
          <Row icon="user" label={t(personOf(menu.number) ? "contact_see" : "contact_add")} onclick={() => { openApp("contacts", { page: personOf(menu.number) ? "one" : "add", data: { number: menu.number, name: menu.name } }); menu = null; }} />
        {/if}
      {/if}
      <Row icon="trash" label={t("calls_drop")} bad onclick={async () => { const { ids } = menu; menu = null; for (const id of ids.slice(0, 8)) await forgetCall(id); }} />
    </div>
  </Sheet>
{/if}
{#if asked}
  <Sheet title={t(`service_${asked.name}`)} onclose={() => (asked = null)}>
    <div class="group">
      <Row icon="phone" label={t("do_call")} text={t("service_call_text")} onclick={() => { dial(asked.number); asked = null; }} />
      <Row icon="chat" label={t("do_write")} text={t("service_write_text")} onclick={() => { toService(asked); asked = null; }} />
    </div>
  </Sheet>
{/if}
{#if asking}<Confirm text={t("calls_clear_text")} yes={t("calls_clear")} onyes={() => forgetCall()} onclose={() => (asking = false)} />{/if}

<style>
  .top {
    margin-top: 14px;
  }
  .rows {
    margin: 0 -16px;
  }
  .row {
    display: flex;
    align-items: center;
    padding-right: 12px;
    transition: background-color var(--dur-fast) var(--ease);
  }
  .row:hover {
    background: var(--line);
  }
  .main {
    flex: 1;
    min-width: 0;
    display: flex;
    align-items: center;
    gap: 14px;
    padding: 9px 6px 9px 20px;
  }
  .main:focus-visible {
    outline-offset: -3px;
  }
  .mid {
    flex: 1;
    min-width: 0;
  }
  b {
    display: block;
    font: 600 calc(17px * var(--t)) / 1.4 var(--head);
  }
  small {
    display: flex;
    align-items: center;
    gap: 5px;
    font-size: calc(14px * var(--t));
    color: var(--tx2);
  }
  .missed b,
  .missed small {
    color: var(--red);
  }
  time {
    font-size: 13.5px;
    color: var(--tx2);
  }
  .more {
    display: grid;
    place-items: center;
    width: 38px;
    height: 46px;
    color: var(--tx2);
  }
  .num {
    margin: -10px 6px 14px;
    color: var(--tx2);
  }
  .dial {
    display: grid;
    justify-items: center;
    padding-top: 26px;
  }
  .shows {
    display: grid;
    justify-items: center;
    align-content: center;
    gap: 8px;
    height: 104px;
    width: 100%;
  }
  strong {
    min-height: 50px;
    font: 600 39px/50px var(--head);
    letter-spacing: -0.5px;
  }
  .long {
    font-size: 30px;
  }
  .hits {
    display: flex;
    gap: 8px;
    height: 36px;
    max-width: 100%;
  }
  .hits button {
    display: flex;
    align-items: center;
    gap: 7px;
    min-width: 0;
    padding: 0 13px 0 5px;
    border-radius: 18px;
    font-size: 14px;
    font-weight: 500;
    background: var(--card);
    box-shadow: var(--card-hi);
  }
  .keys {
    display: grid;
    grid-template-columns: repeat(3, 84px);
    gap: 13px 26px;
    margin: 12px 0 20px;
  }
  .keys button {
    height: 78px;
    border-radius: 28px;
    font: 500 34px var(--head);
    text-align: center;
    background: var(--card);
    box-shadow: var(--card-hi);
  }
  .keys .small {
    display: grid;
    place-items: center;
    color: var(--tx2);
    background: none;
    box-shadow: none;
  }
  .go {
    width: 80px;
    height: 80px;
    color: #fff;
    background: var(--call-yes);
  }
</style>
