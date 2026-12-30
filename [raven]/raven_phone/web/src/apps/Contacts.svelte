<script>
  import { onMount } from "svelte";
  import Avatar from "../components/Avatar.svelte";
  import Confirm from "../components/Confirm.svelte";
  import Empty from "../components/Empty.svelte";
  import Icon from "../components/Icon.svelte";
  import Page from "../components/Page.svelte";
  import PickPicture from "../components/PickPicture.svelte";
  import Row from "../components/Row.svelte";
  import Search from "../components/Search.svelte";
  import Skeleton from "../components/Skeleton.svelte";
  import Scan from "../components/share/Scan.svelte";
  import Share from "../components/share/Share.svelte";
  import Profile from "./Profile.svelte";
  import { dial } from "../lib/calls.svelte.js";
  import { block } from "../lib/chats.svelte.js";
  import { copyText } from "../lib/copy.js";
  import { loadPeople, people } from "../lib/people.svelte.js";
  import Services from "../components/Services.svelte";
  import { can, installedApps, number, openApp, phone, pictureUrl, request, say, services, t } from "../lib/phone.svelte.js";
  import { byLetter, digits } from "../lib/rules.js";
  import { find as found } from "../lib/services.svelte.js";

  let { active } = $props();
  let find = $state("");
  const helps = $derived(found(find));
  let open = $state(null);
  let form = $state(null);
  let mine = $state(false);
  let scanning = $state(false);
  let sharing = $state(null);
  const shares = can("near") || can("codes");
  let asking = $state(false);
  let picking = $state(false);
  let busy = $state(false);

  onMount(loadPeople);
  const list = $derived(people.list);

  const sorted = $derived([...(list || [])].sort((a, b) => a.name.localeCompare(b.name, t("date_locale"))));
  const shown = $derived.by(() => {
    const text = find.trim().toLowerCase();
    const num = digits(text);
    return text ? sorted.filter((c) => c.name.toLowerCase().includes(text) || (num && c.number.includes(num))) : sorted;
  });
  const groups = $derived(byLetter(shown, t("date_locale")));
  const stars = $derived(find ? [] : sorted.filter((c) => c.star));
  const one = $derived(open && list?.find((c) => c.number === open));
  const face = (c) => c.picture || c.face;

  const edit = (c) => (form = c ? { before: c.number, number: number(c.number), name: c.name, note: c.note, picture: c.picture, star: c.star } : { before: null, number: "", name: "", note: "", picture: null, star: false });

  async function save(value) {
    if (busy) return;
    busy = true;
    const num = digits(value.number);
    const card = await request("self", "contact", value.number, value.name, value.note, value.picture, value.star ? 1 : 0, value.before);
    busy = false;
    if (!card) return false;
    const row = { number: num, name: value.name.trim(), note: value.note.trim(), picture: value.picture, star: value.star, shown: card[0] || null, about: card[1] || null, face: card[2] || null };
    people.list = [...list.filter((c) => c.number !== num && c.number !== value.before), row];
    open = num;
    return true;
  }
  $effect(() => {
    if (phone.go?.id !== "contacts" || !list) return;
    const { page, data } = $state.snapshot(phone.go);
    phone.go = null;
    form = null;
    open = page === "one" && data?.number;
    if (page === "add") {
      if (list.some((c) => c.number === data.number)) open = data.number;
      else form = { before: null, number: number(data.number), name: data.name || "", note: "", picture: null, star: false };
    }
  });
  let blocking = $state(false);
  async function shut() {
    if (await block(null, open, true)) say(t("chat_blocked_now"));
  }
  async function submit() {
    if (await save(form)) form = null;
  }
  async function drop() {
    const num = open;
    if ((await request("self", "dropContact", num)) === null) return;
    open = null;
    form = null;
    people.list = list.filter((c) => c.number !== num);
  }
  function copy(value) {
    copyText(value);
    say(t("copied"));
  }
</script>

<Page title={t("app_contacts")}>
  {#snippet right()}<span class="two">{#if can("codes")}<button class="rnd bar press" style="width:46px;height:46px" onclick={() => (scanning = true)} aria-label={t("scan")}><Icon name="scan" size={23} /></button>{/if}<button class="rnd bar press" style="width:46px;height:46px" onclick={() => edit(null)} aria-label={t("contact_new")} disabled={!list}><Icon name="plus" size={25} width={2} /></button></span>{/snippet}

  <div class="own">
  <button class="me press" onclick={() => (mine = true)}>
    {#if phone.me.picture}<img src={pictureUrl(phone.me.picture, true)} alt="" />{/if}
    <Avatar name={phone.me.name} picture={phone.me.picture} size={66} />
    <span><b class="cut">{phone.me.name}</b>{number(phone.me.number)}</span>
    {#if !shares}<em>{t("me")}</em>{/if}
  </button>
  {#if shares}<button class="rnd give press" onclick={() => (sharing = { number: phone.me.number, name: phone.me.name, picture: phone.me.picture })} aria-label={t("share")}><Icon name="share" size={23} /></button>{/if}
  </div>

  {#if !list || list.length || services().length}<Search bind:value={find} />{/if}
  {#if helps.length}<div class="helps"><Services list={helps} {active} /></div>{/if}
  {#if !list}
    <Skeleton rows={7} height={66} />
  {:else if !list.length && !find}
    <Empty icon="people" title={t("contacts_none")} text={t("contacts_none_text")}><button class="btn main press" onclick={() => edit(null)}>{t("contact_new")}</button></Empty>
  {:else}
    {#if stars.length}
      <div class="stars">
        {#each stars as c (c.number)}<button class="press" onclick={() => (open = c.number)}><Avatar name={c.name} picture={face(c)} size={70} /><span class="cut">{c.name}</span></button>{/each}
      </div>
    {/if}
    {#each groups as group (group.letter)}
      <h3>{group.letter}</h3>
      <div class="group">
        {#each group.people as c (c.number)}
          <Row label={c.name} text={number(c.number)} onclick={() => (open = c.number)}>{#snippet lead()}<Avatar name={c.name} picture={face(c)} size={44} />{/snippet}</Row>
        {/each}
      </div>
    {:else}{#if !helps.length}<p class="hint">{t("nothing_found")}</p>{/if}{/each}
  {/if}
</Page>

{#if one}
  <Page onback={() => (open = null)}>
    {#snippet right()}<button class="rnd bar press" style="width:46px;height:46px" onclick={() => edit(one)} aria-label={t("edit")}><Icon name="edit" size={23} /></button>{/snippet}
    <div class="who">
      <Avatar name={one.name} picture={face(one)} size={148} />
      <h2>{one.name}</h2>
      <p>{number(one.number)}</p>
      {#if one.shown && one.shown !== one.name}<small>{t("contact_shown", one.shown)}</small>{/if}
      {#if one.about}<blockquote>{one.about}</blockquote>{/if}
    </div>
    <div class="do">
      {#if phone.cfg.calls.enable}<button class="press" onclick={() => dial(one.number)}><i class="rnd blue"><Icon name="phone" size={25} solid /></i>{t("do_call")}</button>{/if}
      <button class="press" onclick={() => openApp("messages", { page: "chat", data: { number: one.number, name: one.shown, picture: one.face } })}><i class="rnd blue"><Icon name="chat" size={25} /></i>{t("do_write")}</button>
      {#if can("transfer") && can("phoneNumber") && installedApps().some((app) => app.id === "bank")}<button class="press" onclick={() => openApp("bank", { page: "pay", data: { number: one.number, name: one.name, picture: face(one) } })}><i class="rnd blue"><Icon name="send" size={25} /></i>{t("do_pay")}</button>{/if}
    </div>
    <div class="group">
      <Row icon="copy" label={t("contact_copy")} onclick={() => copy(number(one.number))} />
      {#if shares}<Row icon="share" label={t("share_contact")} onclick={() => (sharing = { number: one.number, name: one.name, picture: face(one) })} />{/if}
      <Row icon="star" label={t(one.star ? "contact_unstar" : "contact_star")} onclick={() => save({ ...one, before: one.number, star: !one.star })} />
      <Row icon="block" label={t("chat_block")} onclick={() => (blocking = true)} />
    </div>
    {#if one.note}<div class="group note"><small>{t("field_note")}</small>{one.note}</div>{/if}
  </Page>
{/if}

{#if form}
  <Page title={t(form.before ? "contact_edit" : "contact_new")} onback={() => (form = null)}>
    {#snippet foot()}<button class="btn main press wide" onclick={submit} disabled={busy || !form.name.trim() || digits(form.number).length < 3}>{t("save")}</button>{/snippet}
    <button class="face press" onclick={() => (picking = true)}><Avatar name={form.name} picture={form.picture} size={120} /><span>{t("contact_photo")}</span></button>
    <div class="group">
      <label class="field"><span>{t("field_name")}</span><input bind:value={form.name} maxlength={phone.cfg.limits.contactName} /></label>
      <label class="field"><span>{t("field_number")}</span><input bind:value={form.number} maxlength="20" inputmode="tel" /></label>
      <label class="field"><span>{t("field_note")}</span><textarea bind:value={form.note} rows="3" maxlength={phone.cfg.limits.contactNote}></textarea></label>
    </div>
    {#if form.before}<div class="group" style="margin-top:22px"><Row label={t("delete")} bad onclick={() => (asking = true)} /></div>{/if}
  </Page>
{/if}

{#if sharing}<Share what="contact" value={sharing.number} title={sharing.name} name={sharing.name} picture={sharing.picture} onclose={() => (sharing = null)} />{/if}
{#if scanning}<Scan onclose={() => (scanning = false)} />{/if}
{#if mine}<Profile onback={() => (mine = false)} />{/if}
{#if picking}<PickPicture fit="face" none={!!form.picture} onclose={() => (picking = false)} onpick={(name) => (form.picture = name)} />{/if}
{#if blocking}<Confirm text={t("chat_block_text", one?.name)} yes={t("chat_block")} onyes={shut} onclose={() => (blocking = false)} />{/if}
{#if asking}<Confirm text={t("contact_delete")} yes={t("delete")} onyes={drop} onclose={() => (asking = false)} />{/if}

<style>
  .two {
    display: flex;
    gap: 8px;
  }
  .own {
    position: relative;
  }
  .give {
    position: absolute;
    right: 18px;
    top: 27px;
    width: 48px;
    height: 48px;
    color: #fff;
    background: rgba(255, 255, 255, 0.2);
    box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.3);
  }
  .me {
    position: relative;
    display: flex;
    align-items: center;
    gap: 15px;
    width: 100%;
    padding: 18px;
    margin-bottom: 14px;
    border-radius: 24px;
    overflow: hidden;
    color: #fff;
    background: linear-gradient(120deg, #35404f, #1c222c);
    box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.2), 0 16px 26px -18px rgba(0, 0, 0, 0.7);
  }
  .me img {
    position: absolute;
    inset: -30px;
    width: calc(100% + 60px);
    height: calc(100% + 60px);
    object-fit: cover;
    filter: blur(22px) brightness(0.6) saturate(1.2);
  }
  .me > :global(.av) {
    position: relative;
  }
  .me span {
    position: relative;
    flex: 1;
    min-width: 0;
    opacity: 0.96;
  }
  .me b {
    display: block;
    font: 600 calc(21px * var(--t)) / 1.35 var(--head);
  }
  em {
    position: relative;
    font-style: normal;
    font-size: 13.5px;
    opacity: 0.8;
  }
  .helps {
    margin-bottom: 14px;
  }
  .stars {
    display: flex;
    gap: 4px;
    margin: 4px -16px 0;
    padding: 0 16px;
    overflow: auto hidden;
  }
  .stars button {
    display: grid;
    justify-items: center;
    gap: 6px;
    width: 86px;
    flex: none;
    font-size: 13.5px;
    font-weight: 500;
  }
  .stars span {
    max-width: 82px;
  }
  h3 {
    margin: 18px 10px 6px;
    font: 600 15px var(--head);
    color: var(--tx2);
  }
  .who,
  .face {
    display: grid;
    justify-items: center;
    padding: 8px 20px 24px;
    text-align: center;
  }
  .do {
    display: flex;
    justify-content: center;
    gap: 26px;
    margin-bottom: 22px;
  }
  .do button {
    display: grid;
    justify-items: center;
    gap: 7px;
    min-width: 72px;
    font-size: 14px;
    font-weight: 500;
  }
  .do i {
    width: 58px;
    height: 58px;
    box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.35), 0 12px 20px -12px rgba(10, 144, 236, 0.75);
  }
  .who h2 {
    margin-top: 16px;
    font: 600 calc(27px * var(--t)) / 1.3 var(--head);
    overflow-wrap: anywhere;
  }
  .who p {
    font: 500 calc(18px * var(--t)) / 1.5 var(--head);
    color: var(--tx2);
  }
  .who small {
    color: var(--tx2);
    font-size: 14px;
  }
  blockquote {
    margin: 14px 0 0;
    color: var(--tx);
    white-space: pre-line;
    overflow-wrap: anywhere;
  }
  .note {
    margin-top: 16px;
    padding: 13px 18px 15px;
    white-space: pre-line;
    overflow-wrap: anywhere;
  }
  .note small {
    display: block;
    font-size: 13px;
    color: var(--tx2);
  }
  .face {
    width: 100%;
    gap: 10px;
    color: var(--link);
    font-weight: 500;
  }
  .wide {
    width: 100%;
  }
</style>
