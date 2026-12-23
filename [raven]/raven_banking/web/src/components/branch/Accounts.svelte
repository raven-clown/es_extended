<script>
  import Icon from "../Icon.svelte";
  import SubtleNumber from "../SubtleNumber.svelte";
  import { bank, money, t } from "../../lib/bank.svelte.js";
  import { fill, rgb } from "../../lib/format.js";
  import { counted } from "../../lib/rules.js";
  import { more } from "../../lib/scroll.js";

  let { choose, create, creating } = $props();

  const limited = $derived(bank.kinds.filter((kind) => kind.most > 0));
</script>

<aside>
  <h2>{t("accounts")}</h2>
  <div class="list" use:more>
    {#each bank.accounts as account (account.number)}
      <button
        type="button"
        class="card"
        class:on={account.number === bank.chosen && !creating}
        style="--mine:{rgb(bank.colors[account.color - 1]?.hex)}"
        aria-pressed={account.number === bank.chosen}
        onclick={() => choose(account.number)}
      >
        <span class="name">{account.name}</span>
        <span class="number">{account.text}</span>
        <span class="sum"><SubtleNumber value={account.balance} format={money} /></span>
      </button>
    {/each}
  </div>
  <footer>
    <div class="line"><span>{t("cash")}</span><b><SubtleNumber value={bank.cash} format={money} /></b></div>
    {#each limited as kind (kind.index)}
      <div class="line"><span>{kind.label}</span><b>{fill(t("new_count"), counted(bank.accounts, kind.index), kind.most)}</b></div>
    {/each}
    {#if bank.kinds.length}
      <button type="button" class="act" class:main={creating} onclick={create}><Icon name="plus" />{t("new")}</button>
    {/if}
  </footer>
</aside>

<style>
  aside {
    min-height: 0;
    display: flex;
    flex-direction: column;
    padding: calc(20 * var(--u)) calc(18 * var(--u));
    background: rgba(4, 6, 11, 0.42);
  }
  h2 {
    margin: 0 0 calc(12 * var(--u)) calc(4 * var(--u));
    font-family: var(--font-head);
    font-size: calc(20 * var(--u));
    font-weight: 600;
    line-height: 1.5;
  }
  .list {
    flex: 1 1 0;
    min-height: 0;
    display: flex;
    flex-direction: column;
    gap: calc(9 * var(--u));
    overflow-y: auto;
  }
  .list:global([data-more="true"]) {
    -webkit-mask-image: linear-gradient(#000 calc(100% - 40 * var(--u)), transparent);
    mask-image: linear-gradient(#000 calc(100% - 40 * var(--u)), transparent);
  }
  .card {
    position: relative;
    flex-shrink: 0;
    height: calc(106 * var(--u));
    display: flex;
    flex-direction: column;
    justify-content: center;
    padding: 0 calc(16 * var(--u)) 0 calc(28 * var(--u));
    border: 0;
    border-radius: calc(4 * var(--u));
    background: rgba(255, 255, 255, 0.045);
    color: var(--text);
    text-align: left;
    overflow: hidden;
    cursor: pointer;
    transition: background-color var(--dur-fast) var(--ease);
  }
  .card::before {
    content: "";
    position: absolute;
    inset: 0;
    background: linear-gradient(100deg, rgba(var(--mine), 0.42), rgba(var(--mine), 0.08));
    opacity: 0;
    transition: opacity var(--dur) var(--ease);
  }
  .card::after {
    content: "";
    position: absolute;
    left: 0;
    top: 0;
    bottom: 0;
    width: calc(9 * var(--u));
    background: rgb(var(--mine));
  }
  .card > span {
    position: relative;
  }
  .card:hover {
    background-color: rgba(255, 255, 255, 0.075);
  }
  .card.on::before {
    opacity: 1;
  }
  .name {
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font-size: calc(16 * var(--u));
    font-weight: 500;
    line-height: 1.55;
  }
  .number {
    font-size: calc(13 * var(--u));
    color: var(--text-2);
  }
  .sum {
    margin-top: calc(3 * var(--u));
    font-family: var(--font-head);
    font-size: calc(22 * var(--u));
    font-weight: 600;
    letter-spacing: -0.01em;
  }
  footer {
    flex-shrink: 0;
    padding-top: calc(14 * var(--u));
  }
  .line {
    display: flex;
    justify-content: space-between;
    gap: calc(12 * var(--u));
    padding: 0 calc(4 * var(--u));
    font-size: calc(13.5 * var(--u));
    line-height: 1.75;
    color: var(--muted);
  }
  .line b {
    font-weight: 500;
    color: var(--text);
  }
  .act {
    width: 100%;
    margin-top: calc(12 * var(--u));
  }
  @media (prefers-reduced-motion: reduce) {
    .card,
    .card::before {
      transition: none;
    }
  }
</style>
