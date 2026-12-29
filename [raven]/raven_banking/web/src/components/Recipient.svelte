<script>
  import { untrack } from "svelte";
  import { flip } from "svelte/animate";
  import Face from "./Face.svelte";
  import Icon from "./Icon.svelte";
  import Segmented from "./Segmented.svelte";
  import { bank, call, pin, t } from "../lib/bank.svelte.js";
  import { digits, fill, shape } from "../lib/format.js";
  import { dissolve, glideTo } from "../lib/motion.js";
  import { called, listOf } from "../lib/recipients.js";
  import { more } from "../lib/scroll.js";

  let { to = $bindable(), account, onpick, own: mine = true, say = null } = $props();

  let typed = $state("");
  let looking = $state(false);
  let error = $state("");
  let near = $state([]);
  let recent = $state([]);
  let byId = $state(false);
  let naming = $state(null);
  let nick = $state("");
  let pinning = false;
  let turn = 0;

  const ways = $derived([bank.features.number !== false && { name: "number", label: t("by_number") }, bank.features.playerId && { name: "id", label: t("by_id") }].filter(Boolean));
  const ids = $derived(ways.length > 1 ? byId : ways[0]?.name === "id");

  const own = $derived((mine ? bank.accounts : []).filter((a) => a.number !== account?.number).map((a) => ({ number: a.number, text: a.text, name: a.name, color: bank.colors[a.color - 1]?.hex })));
  const pins = $derived(bank.features.favorites ? (bank.pins ?? []) : []);
  const list = $derived(listOf({ favorites: pins.filter((row) => row.number !== account?.number), nearby: near, own, recent: recent.filter((row) => row.number !== account?.number) }));
  const chosen = $derived(called(to, pins));
  const pinnable = $derived(mine && bank.features.favorites && to && !bank.accounts.some((a) => a.number === to.number));

  $effect(() => {
    if (to && to.number === account?.number) to = null;
  });

  $effect(() => {
    if (to && (untrack(() => bank.pins) || !bank.features.favorites)) return;
    if (!to) {
      typed = "";
      error = "";
      naming = null;
    }
    call("people").then((answer) => {
      if (!answer?.ok) return;
      near = Array.isArray(answer.nearby) ? answer.nearby : [];
      recent = Array.isArray(answer.recent) ? answer.recent : [];
      bank.pins = Array.isArray(answer.pinned) ? answer.pinned : [];
    });
  });

  function pick(row) {
    to = row;
    setTimeout(onpick, 0);
  }

  async function keep(row, name) {
    if (pinning) return;
    pinning = true;
    const answer = await pin(row, name);
    pinning = false;
    if (answer.ok) naming = null;
    if (to) {
      if (!answer.ok) say?.(answer);
    } else error = answer.ok ? "" : (answer.text ?? "");
  }

  function rename(row) {
    naming = row.number;
    nick = row.nick ?? "";
  }

  function onname(e, row) {
    if (e.key !== "Enter") return;
    e.preventDefault();
    keep(row, nick.trim());
  }

  const focus = (node) => node.focus();

  function change(name) {
    turn += 1;
    byId = name === "id";
    typed = "";
    error = "";
    looking = false;
  }

  async function find() {
    const id = Number(typed);
    if (!id || looking) return;
    const asked = ++turn;
    looking = true;
    error = "";
    const answer = await call("player", { id });
    if (asked !== turn) return;
    looking = false;
    if (answer?.ok) pick({ number: answer.number, text: answer.text, name: answer.name, id });
    else error = answer?.text ?? "";
  }

  async function type(e) {
    if (ids) {
      turn += 1;
      looking = false;
      error = "";
      typed = digits(e.currentTarget.value, 5);
      e.currentTarget.value = typed;
      return;
    }
    const asked = ++turn;
    typed = shape(e.currentTarget.value.replace(/\D/g, "").slice(0, 10), bank.format);
    e.currentTarget.value = typed;
    error = "";
    looking = false;
    const plain = typed.replace(/\D/g, "");
    if (plain.length !== 10) return;
    if (Number(plain) === account?.number) return void (error = t("same"));
    looking = true;
    const answer = await call("number", { number: plain });
    if (asked !== turn) return;
    looking = false;
    if (answer?.ok) pick({ number: answer.number, text: answer.text, name: answer.name });
    else error = answer?.text ?? "";
  }
</script>

{#if to}
  <div class="to">
    <button type="button" class="who" onclick={() => (to = null)}>
      <Face name={chosen.title} of={to.name || to.text} color={to.color} size={34} />
      <span class="both"><b>{chosen.title}</b>{#if chosen.under}<em>{to.id ? `ID ${to.id}, ` : ""}{chosen.under}</em>{/if}</span>
      <span class="swap">{t("change")}</span>
    </button>
    {#if pinnable}
      <button type="button" class="tool" class:on={chosen.pinned} aria-pressed={chosen.pinned} aria-label={chosen.pinned ? t("unpin") : fill(t("pin_person"), chosen.title)} onclick={() => keep(to, chosen.pinned ? false : "")}><Icon name={chosen.pinned ? "pinned" : "pin"} size={16} /></button>
    {/if}
  </div>
{:else}
  {#if ways.length > 1}<Segmented small items={ways} value={ids ? "id" : "number"} onchange={change} />{/if}
  {#if ids}
    <div class="find">
      <input class="field" inputmode="numeric" placeholder={t("id_hint")} aria-label={t("id_hint")} value={typed} oninput={type} onkeydown={(e) => e.key === "Enter" && (e.preventDefault(), find())} />
      <button type="button" class="act" disabled={!typed || looking} onclick={find}>{t("find")}</button>
    </div>
  {:else if ways.length}
    <input class="field" inputmode="numeric" placeholder="{t('number_hint')} {bank.format.replaceAll('#', '0')}" aria-label={t("number_hint")} value={typed} oninput={type} onkeydown={(e) => e.key === "Enter" && e.preventDefault()} />
  {/if}
  {#if error || looking}<p class:bad={error}>{error || t("looking")}</p>{/if}
  <div class="people" use:more>
    {#each list as { key, title, row, group } (key)}
      <div class="line" class:head={title} animate:flip={glideTo} in:dissolve out:dissolve>
        {#if title}
          <h4>{t(title)}</h4>
        {:else if naming === row.number}
          <div class="cell name" in:dissolve out:dissolve>
            <input class="field" maxlength={bank.nameMost} placeholder={t("nick")} aria-label={t("nick")} bind:value={nick} onkeydown={(e) => onname(e, row)} use:focus />
            <button type="button" class="tool on" aria-label={t("unpin")} onclick={() => keep(row, false)}><Icon name="pinned" size={16} /></button>
            <button type="button" class="tool" aria-label={t("save")} onclick={() => keep(row, nick.trim())}><Icon name="check" size={16} /></button>
          </div>
        {:else}
          {@const name = called(row, pins)}
          <div class="cell" in:dissolve out:dissolve>
            <button type="button" class="who" onclick={() => pick(row)}><Face name={name.title} of={row.name || row.text} color={row.color} size={32} /><span class="both"><b>{name.title}</b>{#if name.under}<em>{name.under}</em>{/if}</span></button>
            {#if group === "favorites"}
              <button type="button" class="tool" aria-label="{t('settings')}, {name.title}" onclick={() => rename(row)}><Icon name="settings" size={15} /></button>
            {:else if bank.features.favorites && group !== "own"}
              <button type="button" class="tool" aria-label={fill(t("pin_person"), name.title)} onclick={() => keep(row, "")}><Icon name="pin" size={16} /></button>
            {/if}
          </div>
        {/if}
      </div>
    {/each}
  </div>
{/if}

<style>
  p {
    margin: calc(-4 * var(--u)) calc(4 * var(--u)) 0;
    font-size: calc(12.5 * var(--u));
    line-height: 1.5;
    color: var(--muted);
  }
  p.bad {
    color: #ff9c9c;
  }
  .people {
    position: relative;
    flex: 1 1 0;
    min-height: 0;
    margin: 0 calc(-8 * var(--u));
    overflow-y: auto;
  }
  .people:global([data-more="true"]) {
    -webkit-mask-image: linear-gradient(#000 calc(100% - 40 * var(--u)), transparent);
    mask-image: linear-gradient(#000 calc(100% - 40 * var(--u)), transparent);
  }
  h4 {
    margin: 0 calc(8 * var(--u));
    padding: calc(6 * var(--u)) 0 calc(2 * var(--u));
    font-family: var(--font-head);
    font-size: calc(12 * var(--u));
    font-weight: 600;
    line-height: 1.7;
    color: var(--muted);
  }
  .find {
    flex-shrink: 0;
    display: grid;
    grid-template-columns: minmax(0, 1fr) auto;
    gap: calc(8 * var(--u));
  }
  .find .act {
    height: calc(42 * var(--u));
  }
  .line:not(.head),
  .to {
    width: 100%;
    display: flex;
    align-items: center;
    border-radius: calc(14 * var(--u));
    transition: background-color var(--dur-fast) var(--ease);
  }
  .line:not(.head) {
    position: relative;
    height: calc(48 * var(--u));
  }
  .cell {
    position: absolute;
    inset: 0;
    display: flex;
    align-items: center;
    padding-right: calc(8 * var(--u));
    border-radius: inherit;
  }
  .to {
    flex-shrink: 0;
    height: calc(52 * var(--u));
    padding-right: calc(8 * var(--u));
    background: var(--glass-card);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.07), inset 0 calc(1 * var(--u)) 0 rgba(255, 255, 255, 0.1);
  }
  .to:hover,
  .line:not(.head):hover {
    background: rgba(255, 255, 255, 0.07);
  }
  .who {
    flex: 1 1 0;
    min-width: 0;
    height: 100%;
    display: flex;
    align-items: center;
    gap: calc(11 * var(--u));
    padding: 0 calc(8 * var(--u));
    border: 0;
    border-radius: inherit;
    background: transparent;
    color: var(--text);
    text-align: left;
    cursor: pointer;
  }
  .to .who {
    padding: 0 calc(6 * var(--u)) 0 calc(9 * var(--u));
  }
  .tool {
    flex-shrink: 0;
    width: calc(32 * var(--u));
    height: calc(32 * var(--u));
    display: grid;
    place-items: center;
    border: 0;
    border-radius: 50%;
    background: transparent;
    color: var(--muted);
    cursor: pointer;
    transition:
      background-color var(--dur-fast) var(--ease),
      color var(--dur-fast) var(--ease);
  }
  .tool:hover {
    background: rgba(255, 255, 255, 0.1);
    color: var(--text);
  }
  .tool.on {
    color: var(--accent);
  }
  .name {
    gap: calc(4 * var(--u));
    padding-left: calc(6 * var(--u));
  }
  .name .field {
    flex: 1 1 0;
    min-width: 0;
    height: calc(38 * var(--u));
  }
  .both {
    flex: 1 1 0;
    min-width: 0;
  }
  b,
  em {
    display: block;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    line-height: 1.5;
  }
  b {
    font-size: calc(13.5 * var(--u));
    font-weight: 500;
  }
  em {
    font-style: normal;
    font-size: calc(12 * var(--u));
    color: var(--muted);
  }
  .swap {
    font-size: calc(13 * var(--u));
    color: var(--accent);
  }
  @media (prefers-reduced-motion: reduce) {
    .line,
    .to,
    .tool {
      transition: none !important;
    }
  }
</style>
