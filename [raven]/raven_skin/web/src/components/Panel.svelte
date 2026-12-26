<script>
  import Browse from "./Browse.svelte";
  import Close from "./Close.svelte";
  import Closet from "./Closet.svelte";
  import Copy from "./Copy.svelte";
  import Foot from "./Foot.svelte";
  import Icon from "./Icon.svelte";
  import LockBar from "./LockBar.svelte";
  import LockList from "./LockList.svelte";
  import Pick from "./Pick.svelte";
  import Sheet from "./Sheet.svelte";
  import Tabs from "./Tabs.svelte";
  import { staffPages } from "../lib/rules.js";
  import { call, partName, send, setTab, t, ui } from "../lib/ui.svelte.js";

  let { close } = $props();

  const staff = $derived(ui.mode === "staff");
  const tabs = $derived(
    staff
      ? staffPages({ canLock: ui.canLock, copy: ui.staff.rights.copy }).pages.map((name) => ({ name, label: t(name === "try" && !ui.canLock ? "try_only" : name), icon: { try: "shirt", locks: "lock", copy: "copy" }[name] }))
      : ui.mode === "shop" && ui.closet
        ? [
            { name: "shop", label: t("shop"), icon: "shirt" },
            { name: "closet", label: t("wardrobe"), icon: "hanger" },
          ]
        : [],
  );

  let browse = $state();
  let closet = $state();
  let copy = $state();
  let edit = $state(null);
  let editing = $state(false);
  let note = $state({ text: "", ok: true });
  let timer;
  $effect(() => () => clearTimeout(timer));

  function say(text, ok) {
    clearTimeout(timer);
    note = { text, ok };
    timer = setTimeout(() => (note = { ...note, text: "" }), 4000);
  }

  // What comes back when the panel is closed already
  function tell(answer) {
    if (!answer.ok && answer.text) call("tell", { ok: false, text: answer.text });
  }
  async function ask(name, body, good) {
    const answer = await send(name, body);
    if (answer.busy) return false;
    if (!ui.visible) return tell(answer), false;
    say(answer.ok ? good : (answer.text ?? t("failed")), answer.ok);
    return answer.ok;
  }

  function openEdit(lock) {
    edit = { ...lock, who: lock.who.filter((row) => row[0] !== 5).map((row) => [...row]) };
    editing = true;
    note = { text: "", ok: true };
  }
  async function saveLock() {
    const who = edit.who.length ? $state.snapshot(edit.who) : [[5, "", 0]];
    if (await ask("lock", { sex: edit.sex, part: edit.part, piece: edit.piece, colour: edit.colour, who }, t("lock_done"))) editing = false;
  }
  const unlock = (lock) => ask("unlock", { id: lock.id }, t("unlocked"));

  export function back() {
    if (editing) return (editing = false), true;
    if (ui.tab === "closet") return closet?.back() ?? false;
    if (ui.tab === "copy") return copy?.back() ?? false;
    return false;
  }
  export function step(by) {
    if (!editing && (ui.tab === "shop" || ui.tab === "try")) browse?.step(by);
  }
</script>

<section class="glass">
  <header>
    <span class="chip"><Icon name={ui.icon} size={23} /></span>
    <h2 class="cut">{ui.title}</h2>
    {#if ui.mode !== "creation"}<Close {close} />{/if}
  </header>
  {#if tabs.length > 1}<Tabs items={tabs} value={ui.tab} onchange={setTab} label={ui.title} />{/if}

  <div class="pages">
    {#if ui.mode !== "closet"}
      {@const on = ui.tab === "shop" || ui.tab === "try"}
      <div class="page" class:on inert={!on}>
        <div class="buy">
          <Browse bind:this={browse} />
          {#if staff}<LockBar edit={openEdit} {unlock} {note} />{:else}<Foot {tell} />{/if}
        </div>
      </div>
    {/if}
    {#if ui.closet && !staff}
      <div class="page" class:on={ui.tab === "closet"} inert={ui.tab !== "closet"}><Closet {tell} live={ui.tab === "closet"} bind:this={closet} /></div>
    {/if}
    {#if staff}
      {#if ui.canLock}<div class="page" class:on={ui.tab === "locks"} inert={ui.tab !== "locks"}><LockList edit={openEdit} {unlock} {note} /></div>{/if}
      {#if ui.staff.rights.copy}<div class="page" class:on={ui.tab === "copy"} inert={ui.tab !== "copy"}><Copy {tell} live={ui.tab === "copy"} bind:this={copy} /></div>{/if}
      <div class="over" class:open={editing}>
        <Sheet open={editing} title={edit ? `${partName(edit.part)} ${edit.piece}, ${edit.colour === null ? t("lock_whole") : `${t("colour")} ${edit.colour}`}` : ""} back={() => (editing = false)}>
          {#if edit}
            <div class="edit">
              <Pick bind:who={edit.who} />
              <p class="cut" role="status">{note.ok ? "" : note.text}</p>
              <button type="button" class="act go" disabled={ui.busy !== ""} onclick={saveLock}><Icon name="lock" />{edit.id ? t("lock_save") : t("lock_do")}</button>
            </div>
          {/if}
        </Sheet>
      </div>
    {/if}
  </div>
</section>

<style>
  section {
    display: flex;
    flex-direction: column;
    gap: calc(14 * var(--u));
    width: calc(590 * var(--u));
    max-width: 48vw;
    height: 100%;
  }
  header {
    display: flex;
    align-items: center;
    gap: calc(12 * var(--u));
    height: calc(44 * var(--u));
  }
  .chip {
    display: grid;
    place-items: center;
    width: calc(44 * var(--u));
    height: calc(44 * var(--u));
    border-radius: calc(8 * var(--u));
    background: var(--accent-soft);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(var(--accent-rgb), 0.2);
    color: var(--accent);
  }
  h2 {
    flex: 1;
    margin: 0;
    font-family: var(--font-head);
    font-size: calc(21 * var(--u));
    font-weight: 600;
  }
  .pages {
    position: relative;
    flex: 1;
    min-height: 0;
  }
  .page {
    position: absolute;
    inset: 0;
    opacity: 0;
    visibility: hidden;
    transform: translateX(calc(8 * var(--u)));
    transition:
      opacity var(--dur-fast) var(--ease),
      transform var(--dur) var(--ease),
      visibility 0s var(--dur-fast);
  }
  .page.on {
    opacity: 1;
    visibility: visible;
    transform: none;
    transition:
      opacity var(--dur) var(--ease),
      transform var(--dur) var(--ease),
      visibility 0s;
  }
  .buy {
    display: grid;
    grid-template: minmax(0, 1fr) auto / minmax(0, 1fr);
    gap: calc(12 * var(--u));
    height: 100%;
  }
  .over {
    position: absolute;
    inset: 0;
    z-index: 3;
    border-radius: calc(12 * var(--u));
    pointer-events: none;
  }
  .over.open {
    pointer-events: auto;
  }
  .edit {
    display: grid;
    grid-template: minmax(0, 1fr) auto auto / minmax(0, 1fr);
    height: 100%;
  }
  .edit p {
    height: calc(28 * var(--u));
    margin: 0;
    font-size: calc(14 * var(--u));
    line-height: calc(28 * var(--u));
    color: #ff9c9c;
  }
</style>
