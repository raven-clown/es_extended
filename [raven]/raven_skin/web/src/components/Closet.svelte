<script>
  import { flip } from "svelte/animate";
  import Choice from "./Choice.svelte";
  import Icon from "./Icon.svelte";
  import People from "./People.svelte";
  import Sheet from "./Sheet.svelte";
  import Sure from "./Sure.svelte";
  import { dissolve, fold, glideOut, reduced } from "../lib/motion.js";
  import { more } from "../lib/scroll.js";
  import { wears } from "../lib/rules.js";
  import { money, partName, preview, say, send, t, ui } from "../lib/ui.svelte.js";

  // A click puts an outfit on the character to look at, Wear keeps it on
  let { tell, live } = $props();

  let picked = $state(null);
  let name = $state("");
  let renaming = $state(null);
  let sending = $state(null);
  let people = $state(null);
  let line = $state({ text: "", ok: true });
  let timer;

  const list = $derived(ui.closet?.list ?? []);
  const slots = $derived(ui.closet?.slots ?? 0);
  const full = $derived(list.length >= slots);
  const kept = $derived(list.some((outfit) => outfit.sex === ui.skin.sex && wears(ui.skin, outfit.clothes)));
  const ways = $derived(["cash", "bank"].filter((way) => ui.pay[way]));
  const canBuy = $derived(ui.rules?.buy && slots < ui.rules.most && ways.length > 0);
  const short = $derived(Math.max(0, (ui.rules?.price ?? 0) - (ui.way === "bank" ? ui.bank : ui.cash)));

  $effect(() => {
    if (!live && picked !== null) picked = null;
  });
  $effect(() => () => clearTimeout(timer));

  function say_(text, ok) {
    clearTimeout(timer);
    line = { text, ok };
    timer = setTimeout(() => (line = { ...line, text: "" }), 4000);
  }

  async function ask(what, body, good) {
    const answer = await send(what, body);
    if (answer.busy) return false;
    if (!ui.visible) return tell(answer), false;
    if (!answer.ok) say_(answer.text ?? t("failed"), false);
    else if (good) say_(good, true);
    return answer.ok ? answer : false;
  }

  function choose(outfit) {
    renaming = null;
    if (picked === outfit.id) {
      picked = null;
      return preview(null);
    }
    picked = outfit.id;
    preview(outfit.sex === ui.skin.sex ? outfit.clothes : null);
  }

  async function wear(outfit) {
    if (await ask("wear", { id: outfit.id }, t("put_done"))) picked = null;
  }
  async function save(e) {
    e.preventDefault();
    if (await ask("save", { name }, t("saved"))) name = "";
  }
  async function rename(e, outfit) {
    e.preventDefault();
    if (renaming.trim() === outfit.name || (await ask("rename", { id: outfit.id, name: renaming }))) renaming = null;
  }
  async function drop(outfit) {
    if (!(await ask("delete", { id: outfit.id }))) return;
    picked = null;
    preview(null);
  }
  async function look() {
    const answer = await ask("near", {});
    people = answer ? (answer.value ?? []) : (people ?? []);
  }
  function offer(outfit) {
    sending = outfit;
    people = null;
    look();
  }
  async function give(one) {
    if (await ask("send", { id: sending.id, to: one.id }, t("sent"))) sending = null;
  }

  export function back() {
    if (sending) sending = null;
    else if (renaming !== null) renaming = null;
    else if (picked !== null) {
      picked = null;
      preview(null);
    } else return false;
    return true;
  }

  const slide = (node, from) => flip(node, from, { duration: reduced() ? 0 : 250, easing: glideOut });
</script>

<div class="closet well">
  <div class="head">
    <span>{say("slots", list.length, slots)}</span>
    <div class="bar"><i style="transform:translateX({slots > 0 ? (Math.min(1, list.length / slots) - 1) * 100 : -100}%)"></i></div>
  </div>

  {#if ui.rules?.save}
    <form onsubmit={save}>
      <input bind:value={name} maxlength="30" placeholder={t("save_worn")} aria-label={t("name")} onkeydown={(e) => e.key.startsWith("Arrow") && e.stopPropagation()} />
      <button type="submit" class="act go" disabled={!name.trim() || full || ui.busy !== ""}><Icon name="keep" />{t("save")}</button>
    </form>
  {/if}
  <p class="line cut" class:bad={line.text && !line.ok} class:good={line.text && line.ok} role="status">{line.text || (full ? t("no_slot_left") : !kept && ui.rules?.save ? t("not_kept") : "")}</p>

  <div class="list fade" use:more>
    {#if list.length === 0}
      <div class="empty"><Icon name="hanger" size={54} /><b>{t("empty_closet")}</b><span>{t("empty_hint")}</span></div>
    {/if}
    {#each list as outfit (outfit.id)}
      {@const other = outfit.sex !== ui.skin.sex}
      {@const on = !other && wears(ui.skin, outfit.clothes)}
      <article class:picked={picked === outfit.id} animate:slide out:dissolve>
        {#if renaming !== null && picked === outfit.id}
          <form class="rename" onsubmit={(e) => rename(e, outfit)}>
            <!-- svelte-ignore a11y_autofocus -->
            <input bind:value={renaming} maxlength="30" aria-label={t("name")} autofocus onkeydown={(e) => e.key.startsWith("Arrow") && e.stopPropagation()} />
            <button type="submit" class="act" disabled={!renaming.trim() || ui.busy !== ""}>{t("save")}</button>
          </form>
        {:else}
          <button type="button" class="row" aria-expanded={picked === outfit.id} onclick={() => choose(outfit)}>
            <span class="icon"><Icon name={outfit.shut ? "lock" : "hanger"} size={21} /></span>
            <b class="cut">{outfit.name}</b>
            <small class="cut">{other ? t("other_body") : outfit.shut ? `${t("locked")}: ${partName(outfit.shut)}` : on ? t("worn") : ""}</small>
          </button>
        {/if}
        {#if picked === outfit.id}
          <div transition:fold>
            <div class="acts">
              <button type="button" class="act go" disabled={other || !!outfit.shut || on || ui.busy !== ""} onclick={() => wear(outfit)}>{t("wear")}</button>
              {#if ui.rules?.send}<button type="button" class="act" onclick={() => offer(outfit)}><Icon name="send" />{t("send")}</button>{/if}
              <button type="button" class="act small" onclick={() => (renaming = outfit.name)} aria-label={t("rename")} title={t("rename")}><Icon name="pen" /></button>
              <div class="del"><Sure wide label="" ask={t("delete")} icon="bin" disabled={ui.busy !== ""} onclick={() => drop(outfit)} /></div>
            </div>
          </div>
        {/if}
      </article>
    {/each}
  </div>

  {#if canBuy}
    <div class="slot">
      {#if ways.length > 1}<Choice items={ways.map((way) => ({ name: way, label: t(way), hint: money(ui[way]) }))} value={ui.way} onchange={(way) => (ui.way = way)} />{/if}
      <Sure icon="plus" label="{t('more_slots')} {money(ui.rules.price)}{short > 0 ? `, ${say('short', money(short))}` : ''}" ask={t("slot_sure")} disabled={short > 0 || ui.busy !== ""} onclick={() => ask("slot", { way: ui.way })} />
    </div>
  {/if}

  <Sheet open={sending !== null} title={t("send_to")} back={() => (sending = null)}>
    <div class="send">
      <People list={people} empty={t("nobody_near")} busy={ui.busy !== ""} onpick={give} />
      <p class="line cut bad" role="status">{line.ok ? "" : line.text}</p>
      <button type="button" class="act" disabled={ui.busy !== ""} onclick={look}>{t("look_again")}</button>
    </div>
  </Sheet>
</div>

<style>
  .closet {
    position: relative;
    display: flex;
    flex-direction: column;
    height: 100%;
    padding: calc(16 * var(--u));
    overflow: hidden;
  }
  .head {
    display: grid;
    gap: calc(8 * var(--u));
  }
  .head span {
    font-size: calc(15 * var(--u));
    font-weight: 500;
  }
  .bar {
    height: calc(6 * var(--u));
    border-radius: 99px;
    background: var(--control-on);
    overflow: hidden;
  }
  .bar i {
    display: block;
    height: 100%;
    border-radius: inherit;
    background: var(--accent);
    transition: transform var(--dur) var(--ease);
  }
  form {
    display: grid;
    grid-template-columns: minmax(0, 1fr) auto;
    gap: calc(8 * var(--u));
    margin-top: calc(16 * var(--u));
  }
  input {
    min-width: 0;
    height: calc(44 * var(--u));
    padding: 0 calc(17 * var(--u));
    border: 0;
    border-radius: 999px;
    background: rgba(3, 5, 9, 0.6);
    color: var(--text);
    font-family: var(--font-body);
    font-size: calc(15 * var(--u));
    transition: box-shadow var(--dur-fast) var(--ease);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--line-strong);
  }
  input:focus {
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--accent);
  }
  input::placeholder {
    color: var(--muted);
  }
  .line {
    height: calc(24 * var(--u));
    margin: calc(6 * var(--u)) calc(2 * var(--u));
    font-size: calc(14 * var(--u));
    line-height: calc(24 * var(--u));
    color: var(--text-2);
  }
  .bad {
    color: #ff9c9c;
  }
  .good {
    color: var(--ok);
  }
  .list {
    display: flex;
    flex: 1;
    flex-direction: column;
    gap: calc(8 * var(--u));
    min-height: 0;
    overflow-y: auto;
  }
  .empty {
    display: grid;
    justify-items: center;
    gap: calc(6 * var(--u));
    margin: auto;
    color: var(--muted);
    font-size: calc(14.5 * var(--u));
    text-align: center;
  }
  .empty :global(svg) {
    stroke-width: 1.2;
    margin-bottom: calc(8 * var(--u));
  }
  .empty b {
    font-size: calc(16 * var(--u));
    font-weight: 600;
    color: var(--text-2);
  }
  article {
    flex-shrink: 0;
    border-radius: calc(16 * var(--u));
    background: var(--glass-card);
    transition: box-shadow var(--dur) var(--ease);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.07), inset 0 calc(1 * var(--u)) 0 rgba(255, 255, 255, 0.1);
  }
  article.picked {
    background: rgba(var(--accent-rgb), 0.24);
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--accent);
  }
  .row {
    display: grid;
    grid-template-columns: calc(38 * var(--u)) minmax(0, 1fr) minmax(0, auto);
    align-items: center;
    gap: calc(12 * var(--u));
    width: 100%;
    height: calc(58 * var(--u));
    padding: 0 calc(16 * var(--u)) 0 calc(10 * var(--u));
    border: 0;
    background: none;
    color: var(--text);
    text-align: left;
    cursor: pointer;
  }
  article:not(.picked):hover {
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.26);
  }
  .icon {
    display: grid;
    place-items: center;
    height: calc(38 * var(--u));
    border-radius: 50%;
    background: radial-gradient(circle at 50% 0, #1b202c, #05070c 75%);
    color: var(--text-2);
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) rgba(255, 255, 255, 0.2);
    width: calc(38 * var(--u));
  }
  .picked .icon {
    color: var(--lit);
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--accent);
  }
  .row b {
    font-size: calc(16 * var(--u));
    font-weight: 500;
  }
  .row small {
    font-size: calc(14 * var(--u));
    color: var(--muted);
  }
  .rename {
    margin: 0;
    padding: calc(7 * var(--u)) calc(10 * var(--u));
  }
  .acts {
    display: grid;
    grid-template-columns: minmax(0, 1fr) minmax(0, 1fr) calc(46 * var(--u)) minmax(calc(46 * var(--u)), auto);
    gap: calc(8 * var(--u));
    padding: 0 calc(10 * var(--u)) calc(10 * var(--u));
  }
  .small {
    padding: 0;
  }
  .del :global(.act) {
    padding: 0 calc(12 * var(--u));
  }
  .slot {
    display: grid;
    gap: calc(8 * var(--u));
    margin-top: calc(12 * var(--u));
  }
  .send {
    display: grid;
    grid-template-rows: minmax(0, 1fr) auto auto;
    height: 100%;
  }
</style>
