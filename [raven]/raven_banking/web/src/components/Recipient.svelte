<script>
  import Face from "./Face.svelte";
  import { bank, call, t } from "../lib/bank.svelte.js";
  import { shape } from "../lib/format.js";
  import { more } from "../lib/scroll.js";

  let { to = $bindable(), account, onpick } = $props();

  let typed = $state("");
  let looking = $state(false);
  let error = $state("");
  let near = $state([]);
  let recent = $state([]);
  let turn = 0;

  const own = $derived(bank.accounts.filter((a) => a.number !== account?.number).map((a) => ({ number: a.number, text: a.text, name: a.name, color: bank.colors[a.color - 1]?.hex })));
  const groups = $derived(
    [
      { key: "nearby", rows: near },
      { key: "own", rows: own },
      { key: "recent", rows: recent.filter((r) => !near.some((n) => n.number === r.number)) },
    ].filter((group) => group.rows.length),
  );

  $effect(() => {
    if (to && to.number === account?.number) to = null;
  });

  $effect(() => {
    if (to) return;
    typed = "";
    error = "";
    call("people").then((answer) => {
      if (!answer?.ok) return;
      near = Array.isArray(answer.nearby) ? answer.nearby : [];
      recent = Array.isArray(answer.recent) ? answer.recent : [];
    });
  });

  function pick(row) {
    to = row;
    setTimeout(onpick, 0);
  }

  async function type(e) {
    const mine = ++turn;
    typed = shape(e.currentTarget.value.replace(/\D/g, "").slice(0, 10), bank.format);
    e.currentTarget.value = typed;
    error = "";
    looking = false;
    const plain = typed.replace(/\D/g, "");
    if (plain.length !== 10) return;
    if (Number(plain) === account?.number) return void (error = t("same"));
    looking = true;
    const answer = await call("number", { number: plain });
    if (mine !== turn) return;
    looking = false;
    if (answer?.ok) pick({ number: answer.number, text: answer.text, name: answer.name });
    else error = answer?.text ?? "";
  }
</script>

{#if to}
  <button type="button" class="to" onclick={() => (to = null)}>
    <Face name={to.name} color={to.color} size={34} />
    <span class="both"><b>{to.name || to.text}</b>{#if to.name}<em>{to.text}</em>{/if}</span>
    <span class="swap">{t("change")}</span>
  </button>
{:else}
  <input class="field" inputmode="numeric" placeholder="{t('number_hint')} {bank.format.replaceAll('#', '0')}" aria-label={t("number_hint")} value={typed} oninput={type} onkeydown={(e) => e.key === "Enter" && e.preventDefault()} />
  {#if error || looking}<p class:bad={error}>{error || t("looking")}</p>{/if}
  <div class="people" use:more>
    {#each groups as group (group.key)}
      <h4>{t(group.key)}</h4>
      {#each group.rows as row (row.number)}
        <button type="button" onclick={() => pick(row)}><Face name={row.name} color={row.color} size={32} /><span class="both"><b>{row.name || row.text}</b>{#if row.name}<em>{row.text}</em>{/if}</span></button>
      {/each}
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
    margin: calc(6 * var(--u)) calc(8 * var(--u)) calc(2 * var(--u));
    font-family: var(--font-head);
    font-size: calc(12 * var(--u));
    font-weight: 600;
    line-height: 1.7;
    color: var(--muted);
  }
  button {
    width: 100%;
    display: flex;
    align-items: center;
    gap: calc(11 * var(--u));
    height: calc(48 * var(--u));
    padding: 0 calc(8 * var(--u));
    border: 0;
    border-radius: calc(10 * var(--u));
    background: transparent;
    color: var(--text);
    text-align: left;
    cursor: pointer;
    transition: background-color var(--dur-fast) var(--ease);
  }
  button:hover {
    background: rgba(255, 255, 255, 0.07);
  }
  .to {
    flex-shrink: 0;
    height: calc(52 * var(--u));
    padding: 0 calc(12 * var(--u)) 0 calc(9 * var(--u));
    background: var(--glass-card);
    box-shadow: var(--hi), 0 0 0 calc(1 * var(--u)) var(--line);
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
</style>
