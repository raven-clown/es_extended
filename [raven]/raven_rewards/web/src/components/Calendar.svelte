<script>
  import Icon from "./Icon.svelte";
  import Thing from "./Thing.svelte";
  import { more } from "../lib/scroll.js";
  import { played, stateOf } from "../lib/rules.js";
  import { amountOf, isAsked, say, t, take, ui } from "../lib/ui.svelte.js";

  let { list, premium = false, hover, leave } = $props();

  const label = (entry) => (entry.hours ? say(entry.hours === 1 ? "cell_hour" : "cell_hours", entry.hours) : say("cell_day", entry.days));

  // Only hours go on by themselves, days are clear from the label
  const far = (entry, state) => (state === "open" && entry.hours ? played(ui.time.played) : "");
</script>

{#if list.length}
  <div class="grid fade" use:more>
    {#each list as entry (entry.slot)}
      {@const state = stateOf("calendar", entry, premium, ui.page, ui.time)}
      <button
        type="button"
        class="r-card {state}"
        class:on={state === "ready"}
        class:asked={isAsked("calendar", entry, premium)}
        aria-disabled={state !== "ready"}
        aria-label={label(entry)}
        onclick={() => state === "ready" && take("calendar", entry, premium)}
        onpointerenter={(e) => hover(e.currentTarget, "calendar", entry, premium)}
        onpointerleave={leave}
        onfocus={(e) => hover(e.currentTarget, "calendar", entry, premium)}
        onblur={leave}
      >
        <span class="line">
          <i class="dot"></i><b class="cut">{label(entry)}</b>
          <span class="mark">{#if state === "taken"}<Icon name="check" size={15} />{:else if state === "locked"}<Icon name="lock" size={13} />{:else if state === "waits"}<Icon name="clock" size={14} />{:else}{far(entry, state)}{/if}</span>
        </span>
        <span class="picture"><i class="r-floor"></i><Thing thing={entry.image ? { ...entry.things[0], image: entry.image } : entry.things[0]} /></span>
        <span class="amount cut">{amountOf(entry.things[0]) || entry.things[0].label}{#if entry.things.length > 1}<em>+{entry.things.length - 1}</em>{/if}</span>
      </button>
    {/each}
  </div>
{:else}
  <div class="none">
    <i class="r-disc off" style="--size:58"><Icon name="gift" size={28} /></i>
    <b>{t("empty")}</b>
    <p>{t("empty_hint")}</p>
  </div>
{/if}

<style>
  .grid {
    display: grid;
    grid-template-columns: repeat(6, minmax(0, 1fr));
    grid-auto-rows: calc(var(--row) * var(--u));
    align-content: start;
    gap: calc(9 * var(--u));
    height: 100%;
    padding: calc(13 * var(--u));
    overflow-y: auto;
  }
  button {
    display: grid;
    grid-template: calc(19 * var(--u)) minmax(0, 1fr) / minmax(0, 1fr);
    padding: calc(6 * var(--u)) calc(10 * var(--u)) calc(6 * var(--u));
    border: 0;
    color: var(--text-2);
    cursor: default;
    transition:
      transform var(--dur-fast) var(--ease),
      opacity var(--dur) var(--ease);
  }
  button:focus-visible {
    outline-offset: calc(-2 * var(--u));
  }
  .ready {
    color: #ffffff;
    cursor: pointer;
  }
  .ready:hover {
    transform: translateY(calc(-2 * var(--u)));
  }
  .ready:active,
  .asked {
    transform: scale(0.97);
  }
  .line {
    display: flex;
    align-items: center;
    gap: calc(6 * var(--u));
    min-width: 0;
    font-family: var(--font-head);
    font-size: calc(12.5 * var(--u));
    line-height: calc(19 * var(--u));
  }
  .line b {
    flex: 1;
    font-weight: 600;
    text-align: left;
  }
  .dot {
    flex: none;
    width: calc(6 * var(--u));
    height: calc(6 * var(--u));
    border-radius: 50%;
    background: var(--faint);
    transition: background-color var(--dur) var(--ease);
  }
  .ready .dot {
    background: #ffffff;
  }
  .taken .dot {
    background: var(--accent);
  }
  .mark {
    flex: none;
    color: var(--muted);
  }
  .taken .mark {
    color: var(--lit);
  }
  .waits .mark {
    color: var(--warn);
  }
  .picture {
    position: absolute;
    top: calc(23 * var(--u));
    left: 50%;
    width: calc(64 * var(--u));
    height: calc((var(--row) - 46) * var(--u));
    transform: translateX(-50%);
    transition: opacity var(--dur) var(--ease);
  }
  .r-floor {
    bottom: calc(-4 * var(--u));
    width: calc(72 * var(--u));
    height: calc(15 * var(--u));
    opacity: 0;
    transition: opacity var(--dur) var(--ease);
  }
  .ready .r-floor {
    opacity: 1;
  }
  .amount {
    align-self: end;
    font-family: var(--font-head);
    font-size: calc(12.5 * var(--u));
    font-weight: 600;
    line-height: calc(16 * var(--u));
    text-align: center;
    color: var(--text);
  }
  em {
    margin-left: calc(5 * var(--u));
    font-style: normal;
    color: var(--lit);
  }
  .taken .picture,
  .taken .amount {
    opacity: 0.38;
  }
  .locked .picture,
  .locked .amount {
    opacity: 0.6;
  }
  .none {
    display: grid;
    align-content: center;
    justify-items: center;
    gap: calc(4 * var(--u));
    height: 100%;
    color: var(--muted);
  }
  .none b {
    margin-top: calc(14 * var(--u));
    font-family: var(--font-head);
    font-size: calc(17 * var(--u));
    font-weight: 600;
    color: var(--text);
  }
  .none p {
    margin: 0;
    font-size: calc(14 * var(--u));
  }
</style>
