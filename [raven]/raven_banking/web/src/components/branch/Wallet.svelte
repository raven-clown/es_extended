<script>
  import Card from "../Card.svelte";
  import Asked from "./Asked.svelte";
  import Icon from "../Icon.svelte";
  import SubtleNumber from "../SubtleNumber.svelte";
  import { bank, t, tight } from "../../lib/bank.svelte.js";
  import { fill } from "../../lib/format.js";
  import { counted } from "../../lib/rules.js";
  import { more } from "../../lib/scroll.js";

  let { choose, create, edit, creating } = $props();
  let list = $state();

  const OPEN = 168;
  const FOLDED = 48;
  const GAP = 8;

  const mine = (account) => !account.role || account.role === "owner" || account.role === "partner";
  const chosen = $derived(Math.max(0, bank.accounts.findIndex((account) => account.number === bank.chosen)));
  const all = $derived(bank.accounts.reduce((sum, account) => sum + (mine(account) ? (account.balance ?? 0) : 0), 0));
  const kind = $derived(bank.kinds.length === 1 ? bank.kinds[0] : null);
  const brief = (n) => tight(n, 1e8);
  $effect(() => {
    const top = chosen * (FOLDED + GAP);
    const u = list.clientWidth / 274;
    const from = list.scrollTop / u;
    const room = list.clientHeight / u;
    if (top < from) list.scrollTo({ top: top * u, behavior: "smooth" });
    else if (top + OPEN > from + room) list.scrollTo({ top: (top + OPEN - room) * u, behavior: "smooth" });
  });

  const place = (i) => i * (FOLDED + GAP) + (i > chosen ? OPEN - FOLDED : 0);
</script>

<aside class="pane">
  <div class="head">
    <h2>{t("accounts")}</h2>
    {#if bank.accounts.filter(mine).length > 1}<span class="all">{t("all_accounts")} <b><SubtleNumber value={all} format={brief} /></b></span>{/if}
  </div>
  <Asked />
  <div class="list" use:more bind:this={list}>
    <div class="stack" style="height:calc({place(bank.accounts.length) - GAP} * var(--u))">
      {#each bank.accounts as account, i (account.number)}
        <div class="spot" class:folded={i !== chosen} style="transform:translateY(calc({place(i)} * var(--u)))">
          <Card {account} folded={i !== chosen} edit={bank.rules.settings || (bank.rules.members && account.many) ? edit : null} />
          {#if i !== chosen}<button type="button" class="pick" aria-label={account.name} onclick={() => choose(account.number)}></button>{/if}
        </div>
      {/each}
    </div>
  </div>
  {#if bank.kinds.length}
    <button type="button" class="act" class:on={creating} onclick={create}>
      <Icon name="plus" />{t("new")}
      {#if kind?.most > 0}<em>{fill(t("new_count"), counted(bank.accounts, kind.index), kind.most)}</em>{/if}
    </button>
  {/if}
</aside>

<style>
  .list {
    flex: 1 1 0;
    min-height: 0;
    overflow-y: auto;
    border-radius: calc(16 * var(--u));
  }
  .list:global([data-more="true"]) {
    -webkit-mask-image: linear-gradient(#000 calc(100% - 40 * var(--u)), transparent);
    mask-image: linear-gradient(#000 calc(100% - 40 * var(--u)), transparent);
  }
  .stack {
    position: relative;
  }
  .spot {
    position: absolute;
    left: 0;
    right: 0;
    top: 0;
    border-radius: calc(16 * var(--u));
    clip-path: inset(0 0 0 0 round calc(16 * var(--u)));
    transition:
      transform var(--dur) var(--ease),
      clip-path var(--dur) var(--ease);
  }
  .spot.folded {
    clip-path: inset(0 0 calc(120 * var(--u)) 0 round calc(16 * var(--u)));
  }
  .pick {
    position: absolute;
    inset: 0 0 auto;
    height: calc(48 * var(--u));
    border: 0;
    background: transparent;
    cursor: pointer;
    transition: background-color var(--dur-fast) var(--ease);
  }
  .pick:hover {
    background: rgba(255, 255, 255, 0.06);
  }
  .all {
    font-size: calc(12 * var(--u));
    color: var(--muted);
    white-space: nowrap;
  }
  .all b {
    font-family: var(--font-head);
    font-size: calc(13 * var(--u));
    font-weight: 600;
    color: var(--text);
  }
  .act {
    flex-shrink: 0;
  }
  .act em {
    font-style: normal;
    font-weight: 500;
    color: var(--muted);
  }
  .act.on {
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--accent);
    background: rgba(var(--accent-rgb), 0.24);
  }
  @media (prefers-reduced-motion: reduce) {
    .spot {
      transition: none;
    }
  }
</style>
