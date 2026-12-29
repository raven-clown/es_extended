<script>
  import Icon from "../Icon.svelte";
  import Said from "../Said.svelte";
  import { bank, send, t } from "../../lib/bank.svelte.js";
  import { dissolve } from "../../lib/motion.js";

  let { account } = $props();

  const most = $derived(bank.features.pin?.digits ?? 4);
  let code = $state("");
  let said = $state(null);

  const KEYS = ["1", "2", "3", "4", "5", "6", "7", "8", "9"];

  async function put(key) {
    if (bank.busy || code.length >= most) return;
    said = null;
    code += key;
    if (code.length < most) return;
    const answer = await send("unlock", { number: account.number, code });
    code = "";
    if (!answer.ok && answer.text) said = { text: answer.text, bad: true };
  }

  const back = () => {
    if (!bank.busy) code = code.slice(0, -1);
  };

  function onkey(e) {
    if (account.lock !== "ask" || e.ctrlKey || e.metaKey || e.altKey) return;
    if (/^\d$/.test(e.key)) put(e.key);
    else if (e.key === "Backspace") back();
  }
</script>

<svelte:window onkeydown={onkey} />

{#if account.lock === "none"}
  <div class="none" in:dissolve>
    <span><Icon name="close" size={26} /></span>
    <h2>{t("pin_none")}</h2>
    <p>{t("pin_none_text")}</p>
  </div>
{:else}
  <div class="ask" in:dissolve>
    <h2>{t("pin_type")}</h2>
    <div class="dots" role="status" aria-label="{code.length} / {most}">
      {#each { length: most } as _, i (i)}<i class:on={i < code.length}></i>{/each}
    </div>
    <Said line={said} />
    <div class="keys">
      {#each KEYS as key (key)}<button type="button" disabled={bank.busy} onclick={() => put(key)}>{key}</button>{/each}
      <button type="button" class="word" disabled={bank.busy || !code} onclick={() => (code = "")}>{t("pin_clear")}</button>
      <button type="button" disabled={bank.busy} onclick={() => put("0")}>0</button>
      <button type="button" disabled={bank.busy || !code} aria-label={t("pin_delete")} onclick={back}><Icon name="left" size={20} /></button>
    </div>
  </div>
{/if}

<style>
  .ask,
  .none {
    flex: 1 1 0;
    min-height: 0;
    display: flex;
    flex-direction: column;
    align-items: center;
    gap: calc(12 * var(--u));
  }
  .none {
    justify-content: center;
    text-align: center;
  }
  .none span {
    width: calc(56 * var(--u));
    height: calc(56 * var(--u));
    display: grid;
    place-items: center;
    border-radius: 50%;
    background: radial-gradient(circle at 50% 0, #1b202c, #05070c 75%);
    color: var(--lit);
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--accent), 0 0 calc(15 * var(--u)) rgba(var(--accent-rgb), 0.36);
  }
  .none p {
    margin: 0;
    max-width: calc(270 * var(--u));
    font-size: calc(13.5 * var(--u));
    line-height: 1.6;
    color: var(--muted);
  }
  .ask h2 {
    margin-top: calc(10 * var(--u));
  }
  .dots {
    display: flex;
    gap: calc(12 * var(--u));
    padding: calc(4 * var(--u)) 0;
  }
  .dots i {
    width: calc(14 * var(--u));
    height: calc(14 * var(--u));
    border-radius: 50%;
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--line-strong);
    background: rgba(255, 255, 255, 0.05);
    transition: background-color var(--dur-fast) var(--ease);
  }
  .dots i.on {
    background: var(--accent);
    box-shadow: none;
  }
  .ask :global(p) {
    min-height: calc(20 * var(--u));
  }
  .keys {
    width: 100%;
    margin-top: auto;
    display: grid;
    grid-template-columns: repeat(3, 1fr);
    gap: calc(8 * var(--u));
  }
  .keys button {
    height: calc(76 * var(--u));
    display: grid;
    place-items: center;
    border: 0;
    border-radius: calc(18 * var(--u));
    background: var(--glass-card);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.07), inset 0 calc(1 * var(--u)) 0 rgba(255, 255, 255, 0.1);
    font-family: var(--font-head);
    font-size: calc(24 * var(--u));
    font-weight: 600;
    color: var(--text);
    cursor: pointer;
    transition:
      background-color var(--dur-fast) var(--ease),
      opacity var(--dur-fast) var(--ease);
  }
  .keys .word {
    font-size: calc(14 * var(--u));
    color: var(--text-2);
  }
  .keys button:hover:not(:disabled) {
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(var(--accent-rgb), 0.55);
  }
  .keys button:active:not(:disabled) {
    background-color: rgba(var(--accent-rgb), 0.24);
  }
  .keys button:disabled {
    opacity: 0.45;
    cursor: default;
  }
  @media (prefers-reduced-motion: reduce) {
    .dots i,
    .keys button {
      transition: none;
    }
  }
</style>
