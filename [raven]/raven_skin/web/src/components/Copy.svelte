<script>
  import Find from "./Find.svelte";
  import Icon from "./Icon.svelte";
  import People from "./People.svelte";
  import Sheet from "./Sheet.svelte";
  import { more } from "../lib/scroll.js";
  import { luaText } from "../lib/rules.js";
  import { clip, partName, preview, say, send, call, t, ui } from "../lib/ui.svelte.js";

  // Look for a player, one click shows their outfit on your own character. From there it goes on, to others, into the wardrobe or a config
  let { tell, live } = $props();

  let text = $state("");
  let people = $state(null);
  let picked = $state(null);
  let giving = $state(false);
  let to = $state("");
  let takers = $state(null);
  let name = $state("");
  let back_ = $state(false);
  let note = $state({ text: "", ok: true });
  let timer;
  let asked = 0;

  const rights = $derived(ui.staff.rights);
  const rows = $derived(
    !picked
      ? []
      : ui.parts
          .filter((part) => part.group !== "body" && part.group !== "hair" && part.piece in picked.clothes)
          .map((part) => ({ name: part.name, piece: picked.clothes[part.piece], colour: picked.clothes[part.colour] ?? 0 }))
          .filter((row) => row.piece >= 0),
  );
  const other = $derived(picked !== null && picked.sex !== ui.skin.sex);

  // Typing asks the server when it stops for a moment, the list stays until the new one is there. A search leaves the buttons alone
  async function look(words, set) {
    asked += 1;
    const mine = asked;
    const answer = await call("players", { text: words });
    if (mine === asked) set(answer.ok ? (answer.value ?? []) : []);
  }
  $effect(() => {
    if (!live || giving) return;
    const words = text;
    const id = setTimeout(() => look(words, (list) => (people = list)), people === null ? 0 : 300);
    return () => clearTimeout(id);
  });
  $effect(() => {
    if (!giving) return;
    const words = to;
    const id = setTimeout(() => look(words, (list) => (takers = list)), takers === null ? 0 : 300);
    return () => clearTimeout(id);
  });
  $effect(() => () => clearTimeout(timer));

  let first = ui.staff.target;
  $effect(() => {
    if (first == null || !ui.visible) return;
    const id = first;
    first = null;
    open({ id });
  });

  function say_(words, ok) {
    clearTimeout(timer);
    note = { text: words, ok };
    timer = setTimeout(() => (note = { ...note, text: "" }), 4000);
  }
  async function ask(what, body, good) {
    const answer = await send(what, body);
    if (answer.busy) return false;
    if (!ui.visible) return tell(answer), false;
    if (!answer.ok) say_(answer.text ?? t("failed"), false);
    else if (good) say_(good, true);
    return answer.ok ? answer : false;
  }

  async function open(one) {
    const answer = await ask("copy", { id: one.id });
    if (!answer) return;
    picked = answer.value;
    name = "";
    show();
  }
  function show() {
    preview(picked.sex === ui.skin.sex ? picked.clothes : null);
  }
  async function put() {
    if (await ask("put", {}, t("put_done"))) back_ = true;
  }
  async function give(one) {
    if (!(await ask("give", { id: one.id }, t("gave")))) return;
    giving = false;
    back_ = true;
  }
  async function takeBack() {
    if (await ask("undo", {}, t("taken_back"))) back_ = false;
  }
  async function store(e) {
    e.preventDefault();
    if (await ask("store", { name }, t("saved"))) name = "";
  }
  async function asText() {
    if ((await ask("text", {})) !== false) say_(clip(luaText(ui.parts, picked.clothes)) ? t("text_done") : t("failed"), true);
  }

  export function back() {
    if (giving) giving = false;
    else if (picked) {
      picked = null;
      preview(null);
    } else return false;
    return true;
  }
</script>

<div class="copy well">
  <Find bind:value={text} label={t("search_players")} onenter={() => people?.length === 1 && open(people[0])} />
  <p class="line cut" class:bad={!note.ok}>{note.text || t("copy_hint")}</p>
  <div class="list"><People list={people} empty={t("no_players")} icon="copy" busy={ui.busy !== "" || !rights.copy} onpick={open} /></div>

  <Sheet open={picked !== null} title={picked ? say("copied_from", picked.name || say("player", picked.id)) : ""} {back}>
    {#if picked}
      <div class="outfit">
        <div class="rows fade" use:more>
          {#each rows as row (row.name)}
            <div><Icon name={row.name} size={20} /><span class="cut">{partName(row.name)}</span><b>{row.piece}</b><small>{t("colour")} {row.colour}</small></div>
          {/each}
        </div>
        <p class="line cut" class:bad={note.text && !note.ok} role="status" class:good={note.text && note.ok}>{note.text || (other ? t("other_body") : "")}</p>
        <div class="acts">
          <button type="button" class="act go" disabled={!rights.put || other || ui.busy !== ""} onclick={put}><Icon name="shirt" />{t("put_on")}</button>
          <button type="button" class="act" disabled={!rights.give || ui.busy !== ""} onclick={() => ((takers = null), (giving = true))}><Icon name="people" />{t("give_to")}</button>
          <button type="button" class="act" disabled={!rights.text || ui.busy !== ""} onclick={asText} title={t("text_hint")}><Icon name="text" />{t("as_text")}</button>
          <button type="button" class="act" disabled={!back_ || ui.busy !== ""} onclick={takeBack}><Icon name="undo" />{t("take_back")}</button>
        </div>
        {#if rights.store && ui.closet}
          <form onsubmit={store}>
            <input bind:value={name} maxlength="30" placeholder={t("name")} aria-label={t("name")} onkeydown={(e) => e.key.startsWith("Arrow") && e.stopPropagation()} />
            <button type="submit" class="act" disabled={!name.trim() || other || ui.busy !== ""}><Icon name="keep" />{t("store")}</button>
          </form>
        {/if}
      </div>
    {/if}
  </Sheet>

  <Sheet open={giving} title={t("give_to")} back={() => (giving = false)}>
    <div class="give">
      <Find bind:value={to} label={t("search_players")} />
      <p class="line cut bad">{note.ok ? "" : note.text}</p>
      <div class="list"><People list={takers} empty={t("no_players")} busy={ui.busy !== ""} onpick={give} /></div>
    </div>
  </Sheet>
</div>

<style>
  .copy {
    position: relative;
    display: grid;
    grid-template: auto auto minmax(0, 1fr) / minmax(0, 1fr);
    height: 100%;
    padding: calc(16 * var(--u));
    overflow: hidden;
  }
  .list {
    min-height: 0;
  }
  .line {
    height: calc(24 * var(--u));
    margin: calc(8 * var(--u)) calc(2 * var(--u));
    font-size: calc(14 * var(--u));
    line-height: calc(24 * var(--u));
    color: var(--muted);
  }
  .bad {
    color: #ff9c9c;
  }
  .good {
    color: var(--ok);
  }
  .outfit {
    display: grid;
    grid-template: minmax(0, 1fr) auto auto / minmax(0, 1fr);
    height: 100%;
  }
  .rows {
    display: grid;
    align-content: start;
    gap: calc(4 * var(--u));
    min-height: 0;
    overflow-y: auto;
  }
  .rows div {
    display: grid;
    grid-template-columns: auto minmax(0, 1fr) auto calc(80 * var(--u));
    align-items: center;
    gap: calc(12 * var(--u));
    height: calc(44 * var(--u));
    padding: 0 calc(14 * var(--u));
    border-radius: calc(7 * var(--u));
    background: rgba(255, 255, 255, 0.04);
    font-size: calc(15 * var(--u));
  }
  .rows :global(svg) {
    color: var(--muted);
  }
  .rows b {
    font-family: var(--font-head);
    font-size: calc(16 * var(--u));
  }
  .rows small {
    font-size: calc(14 * var(--u));
    text-align: right;
    color: var(--text-2);
  }
  .acts {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: calc(8 * var(--u));
  }
  form {
    display: grid;
    grid-template-columns: minmax(0, 1fr) auto;
    grid-row: 4;
    gap: calc(8 * var(--u));
    margin-top: calc(8 * var(--u));
  }
  input {
    min-width: 0;
    height: calc(44 * var(--u));
    padding: 0 calc(14 * var(--u));
    border: 0;
    border-radius: calc(8 * var(--u));
    background: var(--control);
    color: var(--text);
    font-family: var(--font-body);
    font-size: calc(15 * var(--u));
  }
  input::placeholder {
    color: var(--muted);
  }
  .give {
    display: grid;
    grid-template: auto auto minmax(0, 1fr) / minmax(0, 1fr);
    height: 100%;
  }
</style>
