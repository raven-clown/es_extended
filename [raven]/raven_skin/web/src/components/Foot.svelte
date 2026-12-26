<script>
  import Choice from "./Choice.svelte";
  import Icon from "./Icon.svelte";
  import SubtleNumber from "./SubtleNumber.svelte";
  import Sure from "./Sure.svelte";
  import { sideways } from "../lib/scroll.js";
  import { changed, changes, go, money, partName, say, send, shut, t, total, ui, undo, undoAll } from "../lib/ui.svelte.js";

  // What is tried on, what it costs, and buying it. Always in the same place and of the same size
  let { tell } = $props();

  let wrong = $state("");
  let done = $state(false);
  let timer;

  const making = $derived(ui.mode === "creation");
  const parts = $derived(changed());
  const sum = $derived(making ? 0 : total());
  const no = $derived(shut());
  const have = $derived(ui.way === "bank" ? ui.bank : ui.cash);
  const short = $derived(Math.max(0, sum - have));
  const ways = $derived(["cash", "bank"].filter((way) => ui.pay[way]).map((way) => ({ name: way, label: t(way), hint: money(ui[way]) })));
  const line = $derived(wrong || (no ? `${partName(no.part.name)}: ${say("locked_for", no.lock.why)}` : ""));

  $effect(() => {
    void parts.length;
    wrong = "";
  });
  $effect(() => () => clearTimeout(timer));

  async function buy() {
    const answer = await send("buy", { changes: { ...changes() }, way: ui.way });
    if (!ui.visible) return tell(answer);
    if (answer.busy) return;
    if (!answer.ok) return (wrong = answer.text ?? t("failed"));
    done = true;
    clearTimeout(timer);
    timer = setTimeout(() => (done = false), 1600);
  }
</script>

<footer class="well">
  <div class="top">
    <div class="chips" use:sideways>
      <span class="none" class:on={parts.length === 0}>{t("nothing_yet")}</span>
      {#each parts as part (part.name)}
        <span class="chip" class:bad={no?.part.name === part.name}>
          <button type="button" onclick={() => go(part.name)}>{partName(part.name)}</button>
          <button type="button" class="out" onclick={() => undo(part)} aria-label="{t('undo')} {partName(part.name)}"><Icon name="x" size={13} /></button>
        </span>
      {/each}
    </div>
    <button type="button" class="all" class:on={parts.length > 1} tabindex={parts.length > 1 ? 0 : -1} onclick={undoAll}>{t("undo_all")}</button>
  </div>
  {#if !making}
    <div class="pay">
      {#if ways.length > 1}<Choice items={ways} value={ui.way} onchange={(way) => (ui.way = way)} label={t("total")} />{:else}<p>{t(ui.way)} <b>{money(have)}</b></p>{/if}
      <div class="sum"><span>{t("total")}</span><strong class:free={sum === 0}><SubtleNumber value={sum} format={money} /></strong></div>
    </div>
  {/if}
  <p class="wrong cut" role="status" class:on={line} class:soft={!wrong}>{line}</p>
  {#if making}
    <Sure tone="go" label={t("finish")} ask={t("finish_sure")} disabled={ui.busy !== "" || no !== null} onclick={buy} />
  {:else}
    <button type="button" class="act go" class:done disabled={parts.length === 0 || no !== null || short > 0 || ui.busy !== ""} onclick={buy}>
      {#if done && parts.length === 0}<Icon name="check" />{t("bought")}{:else if short > 0}{say("short", money(short))}{:else if sum > 0}{t("buy")} {money(sum)}{:else}{t("wear")}{/if}
    </button>
  {/if}
</footer>

<style>
  footer {
    display: grid;
    grid-template-columns: minmax(0, 1fr);
    padding: calc(14 * var(--u)) calc(16 * var(--u)) calc(16 * var(--u));
  }
  .top {
    display: flex;
    align-items: center;
    height: calc(32 * var(--u));
  }
  .chips {
    position: relative;
    display: flex;
    flex: 1;
    align-items: center;
    gap: calc(6 * var(--u));
    min-width: 0;
    height: 100%;
    overflow-x: auto;
  }
  .none {
    position: absolute;
    font-size: calc(14 * var(--u));
    color: var(--muted);
    opacity: 0;
    transition: opacity var(--dur) var(--ease);
  }
  .none.on {
    opacity: 1;
  }
  .chip {
    display: flex;
    flex-shrink: 0;
    align-items: center;
    height: calc(30 * var(--u));
    border-radius: calc(6 * var(--u));
    background: var(--control);
    animation: come var(--dur) var(--ease);
  }
  .chip.bad {
    background: rgba(245, 181, 69, 0.16);
    color: #ffd694;
  }
  @keyframes come {
    from {
      opacity: 0;
      transform: translateY(calc(5 * var(--u)));
    }
  }
  .chip button,
  .all {
    height: 100%;
    padding: 0 calc(2 * var(--u)) 0 calc(10 * var(--u));
    border: 0;
    background: none;
    color: inherit;
    font-size: calc(14 * var(--u));
    white-space: nowrap;
    cursor: pointer;
  }
  .chip .out {
    display: grid;
    place-items: center;
    padding: 0 calc(8 * var(--u)) 0 calc(5 * var(--u));
    color: var(--muted);
    transition: color var(--dur-fast) var(--ease);
  }
  .chip .out:hover,
  .all:hover {
    color: var(--text);
  }
  .all {
    flex-shrink: 0;
    color: var(--text-2);
    opacity: 0;
    pointer-events: none;
    transition:
      opacity var(--dur-fast) var(--ease),
      color var(--dur-fast) var(--ease);
  }
  .all.on {
    opacity: 1;
    pointer-events: auto;
  }
  .pay {
    display: grid;
    grid-template-columns: minmax(0, 1.5fr) minmax(0, 1fr);
    align-items: center;
    gap: calc(16 * var(--u));
    height: calc(54 * var(--u));
    margin-top: calc(12 * var(--u));
  }
  .pay p {
    margin: 0;
    font-size: calc(14.5 * var(--u));
    color: var(--text-2);
  }
  .pay p b {
    font-family: var(--font-head);
    color: var(--text);
  }
  .sum {
    display: grid;
    justify-items: end;
    line-height: 1.3;
  }
  .sum span {
    font-size: calc(14 * var(--u));
    color: var(--text-2);
  }
  strong {
    font-family: var(--font-head);
    font-size: calc(25 * var(--u));
    font-weight: 700;
    color: var(--money);
    transition: color var(--dur) var(--ease);
  }
  .free {
    color: var(--text-2);
  }
  .wrong {
    height: calc(28 * var(--u));
    margin: 0;
    font-size: calc(14 * var(--u));
    line-height: calc(28 * var(--u));
    color: #ff9c9c;
    opacity: 0;
    transition: opacity var(--dur) var(--ease);
  }
  .wrong.soft {
    color: #ffd694;
  }
  .wrong.on {
    opacity: 1;
  }
</style>
