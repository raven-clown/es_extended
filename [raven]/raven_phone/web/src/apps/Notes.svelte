<script>
  import { onMount, onDestroy } from "svelte";
  import Confirm from "../components/Confirm.svelte";
  import Empty from "../components/Empty.svelte";
  import Icon from "../components/Icon.svelte";
  import Page from "../components/Page.svelte";
  import Search from "../components/Search.svelte";
  import Skeleton from "../components/Skeleton.svelte";
  import { ask } from "../lib/nui.js";
  import { complain, phone, request, t } from "../lib/phone.svelte.js";

  let { active } = $props();
  let list = $state(null);
  let find = $state("");
  let open = $state(null);
  let state = $state("");
  let asking = $state(false);
  let timer = null;
  // Notes with words nobody saved yet. They go out one after the other, or an older text could arrive last
  const unsaved = new Set();
  const mine = phone.me.uid;
  let line = Promise.resolve();

  onMount(async () => {
    const { value, why } = await ask("self", "notes");
    if (why) return complain(why);
    list = Array.isArray(value) ? value.map(([id, title, body, flags, changed]) => ({ id, title, body, pin: flags === 1, changed, saved: true })) : [];
  });
  $effect(() => {
    if (phone.go?.id === "notes" && phone.go.page === "new" && list) {
      phone.go = null;
      add();
    }
  });
  $effect(() => {
    if (!active || !phone.shown) save();
  });

  const note = $derived(open && list?.find((n) => n.id === open));
  const shown = $derived.by(() => {
    const text = find.trim().toLowerCase();
    return [...(list || [])]
      .filter((n) => !text || `${n.title}\n${n.body}`.toLowerCase().includes(text))
      .sort((a, b) => b.pin - a.pin || b.changed - a.changed);
  });
  const columns = $derived([shown.filter((_, i) => i % 2 === 0), shown.filter((_, i) => i % 2 === 1)]);
  const day = (at) => new Date(at * 1000).toLocaleDateString(t("date_locale"), { day: "numeric", month: "short" });

  function add() {
    if (list.length >= phone.cfg.limits.notes) return complain("notes_full");
    const id = Date.now();
    list = [{ id, title: "", body: "", pin: false, changed: Math.floor(id / 1000), saved: false }, ...list];
    open = id;
  }
  function touch() {
    unsaved.add(note.id);
    state = "note_saving";
    clearTimeout(timer);
    timer = setTimeout(save, 1000);
  }
  function save() {
    clearTimeout(timer);
    if (unsaved.size) line = line.then(write);
  }
  async function write() {
    for (const id of [...unsaved]) {
      const n = list.find((v) => v.id === id);
      unsaved.delete(id);
      // Another character may be here by now
      if (!n || !phone.booted || phone.me.uid !== mine) continue;
      const { value, why } = await ask("self", "note", n.id, n.title, n.body, n.pin ? 1 : 0);
      if (why) {
        unsaved.add(id);
        if (open === id) state = "not_saved";
        complain(why);
        if (why === "note_long" || why === "notes_full") continue;
        clearTimeout(timer);
        timer = setTimeout(save, 4000);
        return;
      }
      n.saved = true;
      n.changed = value;
      if (open === id && !unsaved.has(id)) state = "note_saved";
    }
  }
  async function close() {
    const n = note;
    open = null;
    if (n && !n.saved && !n.title.trim() && !n.body.trim()) {
      unsaved.delete(n.id);
      await line;
      if (!n.saved) {
        list = list.filter((v) => v.id !== n.id);
        return;
      }
      unsaved.add(n.id);
    }
    save();
  }
  async function drop() {
    const n = note;
    const had = unsaved.delete(n.id);
    await line;
    if (n.saved && (await request("self", "dropNote", n.id)) === null) {
      if (had) unsaved.add(n.id);
      return save();
    }
    open = null;
    list = list.filter((v) => v.id !== n.id);
  }
  onDestroy(save);
</script>

<Page title={t("app_notes")}>
  {#snippet right()}<button class="rnd bar press" style="width:46px;height:46px" onclick={add} disabled={!list} aria-label={t("note_new")}><Icon name="edit" size={23} /></button>{/snippet}
  {#if !list}
    <Skeleton rows={6} columns={2} height={170} />
  {:else if !list.length}
    <Empty icon="note" title={t("notes_none")} text={t("notes_none_text")}><button class="btn main press" onclick={add}>{t("note_new")}</button></Empty>
  {:else}
    <Search bind:value={find} />
    <div class="wall">
      {#each columns as column, c (c)}
        <div>
          {#each column as n (n.id)}
            <button class="paper press" onclick={() => { state = ""; open = n.id; }}>
              {#if n.pin}<i><Icon name="pinned" size={17} solid /></i>{/if}
              <b>{n.title || n.body.split("\n")[0].slice(0, 60) || t("note_empty")}</b>
              {#if n.title && n.body}<span>{n.body}</span>{/if}
              <small>{day(n.changed)}</small>
            </button>
          {/each}
        </div>
      {/each}
    </div>
    {#if !shown.length}<p class="hint">{t("nothing_found")}</p>{/if}
  {/if}
</Page>

{#if note}
  <Page tone="sheet-of-paper" title={state ? t(state) : ""} onback={close}>
    {#snippet right()}
      <button class="rnd bar press" style="width:46px;height:46px" onclick={() => { note.pin = !note.pin; touch(); }} aria-label={t(note.pin ? "note_unpin" : "note_pin")} aria-pressed={note.pin}><Icon name="pinned" size={22} solid={note.pin} /></button>
      <button class="rnd bar press" style="width:46px;height:46px" onclick={() => (asking = true)} aria-label={t("delete")}><Icon name="trash" size={22} /></button>
    {/snippet}
    <div class="write">
      <input bind:value={note.title} oninput={touch} maxlength={phone.cfg.limits.noteTitle} placeholder={t("note_title")} />
      <textarea bind:value={note.body} oninput={touch} maxlength={phone.cfg.limits.noteBody} placeholder={t("note_body")} spellcheck="false"></textarea>
    </div>
  </Page>
{/if}
{#if asking}<Confirm text={t("note_delete")} yes={t("delete")} onyes={drop} onclose={() => (asking = false)} />{/if}

<style>
  .wall {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 12px;
  }
  .wall > div {
    min-width: 0;
  }
  .paper {
    position: relative;
    display: block;
    width: 100%;
    min-height: 116px;
    margin-bottom: 12px;
    padding: 17px 17px 40px;
    border-radius: 6px 18px 18px 18px;
    color: #2e2a20;
    background: linear-gradient(165deg, #fdf9ec, #f1e7cb);
    box-shadow: inset 0 1px 0 #fff, 0 12px 20px -14px rgba(0, 0, 0, 0.6);
  }
  :global(.dark) .paper {
    color: #f0e8d3;
    background: linear-gradient(165deg, #2f2b22, #232019);
    box-shadow: inset 0 1px 0 rgba(255, 240, 200, 0.13), 0 12px 20px -14px rgba(0, 0, 0, 0.9);
  }
  .paper b {
    display: block;
    font: 600 calc(17px * var(--t)) / 1.4 var(--head);
    overflow-wrap: anywhere;
  }
  .paper span {
    display: -webkit-box;
    -webkit-line-clamp: 7;
    -webkit-box-orient: vertical;
    overflow: hidden;
    margin-top: 5px;
    font-size: calc(14.5px * var(--t));
    line-height: 1.55;
    white-space: pre-line;
    overflow-wrap: anywhere;
    opacity: 0.82;
  }
  .paper small {
    position: absolute;
    left: 17px;
    bottom: 12px;
    font-size: 12.5px;
    opacity: 0.62;
  }
  .paper i {
    position: absolute;
    right: 12px;
    bottom: 9px;
    color: #d18a12;
  }
  :global(.page.sheet-of-paper) {
    --bg: #f9f3e1;
    --tx: #2e2a20;
    --tx2: #7a6f55;
    --tx3: #a4987a;
    --bar: rgba(255, 253, 246, 0.85);
    color: var(--tx);
  }
  :global(.dark .page.sheet-of-paper) {
    --bg: #1d1a14;
    --tx: #f0e8d3;
    --tx2: #b0a486;
    --tx3: #7d7359;
    --bar: rgba(50, 45, 35, 0.85);
  }
  .write {
    display: flex;
    flex-direction: column;
    min-height: 100%;
    padding: 4px 8px 0;
  }
  .write input {
    font: 600 calc(26px * var(--t)) / 1.5 var(--head);
  }
  .write textarea {
    flex: 1;
    min-height: 700px;
    font-size: calc(17px * var(--t));
    line-height: 32px;
    background: repeating-linear-gradient(transparent 0 31px, rgba(150, 125, 70, 0.17) 31px 32px) local;
  }
</style>
