<script>
  import Icon from "./Icon.svelte";
  import SubtleNumber from "./SubtleNumber.svelte";
  import { bank, money, t } from "../lib/bank.svelte.js";
  import { copyText } from "../lib/copy.js";
  import { fill, rgb } from "../lib/format.js";
  import { reached } from "../lib/rules.js";

  let { account, edit = null, plain = false, folded = false, room = 0 } = $props();

  let copied = $state(false);

  const tone = $derived(rgb(bank.colors[(account?.color ?? 1) - 1]?.hex));
  const hidden = $derived(account?.balance == null);
  const frozen = $derived(account?.frozen != null);
  const goal = $derived(reached(account?.balance, account?.goal));
  const long = $derived(money(account?.balance ?? 0).length);

  $effect(() => {
    void account?.number;
    copied = false;
  });

  function copy() {
    copyText(account.text);
    copied = true;
  }
</script>

<div class="card" class:folded style="--tone:{tone};--room:{folded ? 0 : edit ? 28 : room}">
  <div class="top">
    <span class="name">{account?.name ?? ""}</span>
    <span class="short" class:hidden>{hidden ? t("hidden") : money(account.balance)}</span>
    {#if edit}<button type="button" class="tool" tabindex={folded ? -1 : 0} onclick={edit} aria-label={t("settings")}><Icon name="settings" size={15} /></button>{/if}
  </div>
  <div class="low">
    <span class="cap"><span class:frozen>{t(frozen ? "frozen" : "balance")}</span>{#if goal}<span class="aim">{#if goal.done}<Icon name="check" size={13} />{t("goal_done")}{:else}{fill(t("goal_of"), `${goal.percent}%`, money(account.goal))}{/if}</span>{/if}</span>
    <span class="sum" style="--fit:{long > 15 ? 21 : long > 11 ? 26 : 31}">{#if hidden}<i>{t("hidden")}</i>{:else}{#key account?.number}<SubtleNumber value={account.balance} format={money} />{/key}{/if}</span>
    {#if account?.goal !== undefined && !hidden}<span class="bar" class:off={!goal} role="progressbar" aria-label={t("goal")} aria-valuemin="0" aria-valuemax="100" aria-valuenow={goal?.percent ?? 0}><i style="transform:scaleX({goal?.part ?? 0})"></i></span>{/if}
    {#if account?.role && account.role !== "owner" && account.person && account.person !== account.name}<span class="whose">{account.person}</span>{/if}
    {#if plain}
      <span class="number">{account?.text ?? ""}</span>
    {:else}
      <button type="button" class="number" tabindex={folded ? -1 : 0} onclick={copy} aria-label={t("copy")}>{account?.text ?? ""}<Icon name={copied ? "check" : "copy"} size={13} /></button>
    {/if}
  </div>
</div>

<style>
  .card {
    position: relative;
    height: calc(168 * var(--u));
    display: flex;
    flex-direction: column;
    justify-content: space-between;
    padding: 0 calc(16 * var(--u)) calc(14 * var(--u));
    border-radius: calc(12 * var(--u));
    background:
      linear-gradient(180deg, rgba(255, 255, 255, 0.09), rgba(255, 255, 255, 0) 34%),
      repeating-radial-gradient(circle at 104% 118%, rgba(255, 255, 255, 0.055) 0 calc(1 * var(--u)), transparent calc(1.6 * var(--u)) calc(13 * var(--u))),
      radial-gradient(130% 150% at 100% 100%, rgba(var(--tone), 0.62) 0%, rgba(var(--tone), 0.26) 46%, rgba(var(--tone), 0.12) 100%),
      #141926;
    box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.14), inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.07);
    transition: background-color var(--dur) var(--ease);
  }
  .top {
    flex-shrink: 0;
    display: flex;
    align-items: center;
    gap: calc(10 * var(--u));
    height: calc(48 * var(--u));
    padding-right: calc(var(--room) * var(--u));
  }
  .name {
    flex: 1 1 0;
    min-width: 0;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font-family: var(--font-head);
    font-size: calc(14.5 * var(--u));
    font-weight: 600;
    line-height: 1.6;
  }
  .short {
    position: absolute;
    right: calc(16 * var(--u));
    font-family: var(--font-head);
    font-size: calc(14 * var(--u));
    font-weight: 600;
    opacity: 0;
    transition: opacity var(--dur) var(--ease);
  }
  .tool {
    position: absolute;
    right: calc(9 * var(--u));
    top: calc(9 * var(--u));
    width: calc(30 * var(--u));
    height: calc(30 * var(--u));
    display: grid;
    place-items: center;
    border: 0;
    border-radius: calc(8 * var(--u));
    background: rgba(5, 8, 14, 0.28);
    color: rgba(255, 255, 255, 0.82);
    cursor: pointer;
    transition:
      opacity var(--dur) var(--ease),
      background-color var(--dur-fast) var(--ease);
  }
  .tool:hover {
    background: rgba(5, 8, 14, 0.5);
  }
  .low {
    display: grid;
    justify-items: start;
    transition: opacity var(--dur) var(--ease);
  }
  .cap {
    width: 100%;
    display: flex;
    justify-content: space-between;
    gap: calc(10 * var(--u));
    white-space: nowrap;
    font-size: calc(12 * var(--u));
    line-height: 1.5;
    color: rgba(255, 255, 255, 0.66);
  }
  .sum {
    font-family: var(--font-head);
    font-size: calc(var(--fit) * var(--u));
    font-weight: 600;
    line-height: calc(40 * var(--u));
    letter-spacing: -0.015em;
    white-space: nowrap;
  }
  .sum i {
    font-style: normal;
    font-size: calc(20 * var(--u));
    letter-spacing: 0;
    color: rgba(255, 255, 255, 0.6);
  }
  .short.hidden {
    font-size: calc(12.5 * var(--u));
    font-weight: 500;
    color: rgba(255, 255, 255, 0.6);
  }
  .cap .frozen {
    color: #ff9c9c;
  }
  .aim {
    display: inline-flex;
    align-items: center;
    gap: calc(4 * var(--u));
    color: rgba(255, 255, 255, 0.82);
  }
  .bar {
    width: 100%;
    height: calc(5 * var(--u));
    margin: calc(6 * var(--u)) 0 calc(7 * var(--u));
    overflow: hidden;
    border-radius: calc(3 * var(--u));
    background: rgba(5, 8, 14, 0.42);
    transition: opacity var(--dur) var(--ease);
  }
  .bar.off {
    opacity: 0;
  }
  .bar i {
    display: block;
    height: 100%;
    border-radius: inherit;
    background: linear-gradient(90deg, rgba(255, 255, 255, 0.62), #fff);
    transform-origin: 0 50%;
    transition: transform var(--dur) var(--ease);
  }
  .whose {
    position: absolute;
    right: calc(16 * var(--u));
    bottom: calc(14 * var(--u));
    max-width: calc(110 * var(--u));
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font-size: calc(12.5 * var(--u));
    line-height: calc(24 * var(--u));
    color: rgba(255, 255, 255, 0.74);
  }
  .number {
    display: inline-flex;
    align-items: center;
    gap: calc(7 * var(--u));
    height: calc(24 * var(--u));
    padding: 0;
    border: 0;
    background: none;
    font-family: var(--font-head);
    font-size: calc(12.5 * var(--u));
    font-weight: 500;
    letter-spacing: 0.02em;
    color: rgba(255, 255, 255, 0.74);
  }
  button.number {
    cursor: pointer;
    transition: color var(--dur-fast) var(--ease);
  }
  button.number:hover {
    color: #fff;
  }
  .folded .short {
    position: static;
    opacity: 1;
  }
  .folded .low,
  .folded .tool {
    opacity: 0;
    pointer-events: none;
  }
  @media (prefers-reduced-motion: reduce) {
    .short,
    .low,
    .bar,
    .bar i,
    .tool {
      transition: none;
    }
  }
</style>
