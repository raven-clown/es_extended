<script>
  import Icon from "./Icon.svelte";
  import Thing from "./Thing.svelte";
  import { sideways } from "../lib/scroll.js";
  import { hms, hours, stateOf } from "../lib/rules.js";
  import { isAsked, say, t, take, ui } from "../lib/ui.svelte.js";

  let { hover, leave } = $props();

  let row = $state();

  const list = $derived(ui.rewards.today);
  const label = (entry) => (entry.slot < 60 ? say("minute", entry.slot) : say("hour", hours(entry.slot)));

  // More of them than fit: the first one that is still open comes into view
  const first = $derived(list.findIndex((entry) => stateOf("today", entry, false, ui.page, ui.time) !== "taken"));
  $effect(() => {
    const node = row?.children[Math.max(0, first)];
    if (node && row.scrollWidth > row.clientWidth) row.scrollTo({ left: node.offsetLeft - row.offsetLeft - 8, behavior: "smooth" });
  });
</script>

<div class="capsule" class:alone={!list.length}>
  <div class="time">
    <span>{ui.page.still ? t("online_still") : t("online")}</span>
    <strong class="r-shine" class:still={ui.page.still}>{hms(ui.time.seconds)}</strong>
    <small>{say("resets", hms(ui.time.left))}</small>
  </div>
  {#if list.length}
    <div class="row" bind:this={row} use:sideways>
      {#each list as entry (entry.slot)}
        {@const state = stateOf("today", entry, false, ui.page, ui.time)}
        <button
          type="button"
          class={state}
          class:asked={isAsked("today", entry, false)}
          aria-disabled={state !== "ready"}
          aria-label={label(entry)}
          onclick={() => state === "ready" && take("today", entry)}
          onpointerenter={(e) => hover(e.currentTarget, "today", entry, false)}
          onpointerleave={leave}
          onfocus={(e) => hover(e.currentTarget, "today", entry, false)}
          onblur={leave}
        >
          <i class="disc"><Thing thing={entry.image ? { ...entry.things[0], image: entry.image } : entry.things[0]} /></i>
          {#if state === "taken" || state === "locked"}<i class="badge"><Icon name={state === "taken" ? "check" : "lock"} size={11} /></i>{/if}
          <span>{label(entry)}</span>
        </button>
      {/each}
    </div>
  {/if}
</div>

<style>
  .capsule {
    grid-area: 2 / 3;
    justify-self: end;
    display: flex;
    align-items: center;
    gap: calc(18 * var(--u));
    width: calc(516 * var(--u));
    height: calc(86 * var(--u));
    padding: 0 calc(16 * var(--u)) 0 calc(34 * var(--u));
    border-radius: calc(43 * var(--u)) 0 0 calc(43 * var(--u));
    background: linear-gradient(100deg, rgba(var(--accent-rgb), 0.1), rgba(var(--accent-rgb), 0.36)), #080b12;
    box-shadow:
      inset calc(1.5 * var(--u)) 0 0 var(--accent),
      inset 0 calc(1.5 * var(--u)) 0 var(--accent),
      inset 0 calc(-1.5 * var(--u)) 0 var(--accent),
      calc(-4 * var(--u)) 0 0 var(--frame-ring);
  }
  .alone {
    width: calc(230 * var(--u));
  }
  .time {
    display: grid;
    flex: none;
    width: calc(136 * var(--u));
    line-height: 1.3;
  }
  .time span,
  .time small {
    overflow: hidden;
    font-size: calc(12.5 * var(--u));
    text-overflow: ellipsis;
    white-space: nowrap;
    color: var(--text-2);
  }
  strong {
    font-family: var(--font-head);
    font-size: calc(27 * var(--u));
    font-weight: 600;
    line-height: 1.2;
    transition: opacity var(--dur) var(--ease);
  }
  .still {
    opacity: 0.55;
  }
  .row {
    display: flex;
    flex: 1;
    gap: calc(4 * var(--u));
    min-width: 0;
    margin: 0 calc(-4 * var(--u));
    padding: calc(6 * var(--u)) calc(4 * var(--u)) 0;
    overflow-x: auto;
  }
  button {
    position: relative;
    display: grid;
    flex: 1 0 calc(58 * var(--u));
    justify-items: center;
    gap: calc(6 * var(--u));
    padding: 0;
    border: 0;
    background: none;
    font-family: var(--font-head);
    font-size: calc(12.5 * var(--u));
    font-weight: 600;
    line-height: 1.3;
    color: var(--text-2);
    cursor: default;
  }
  button:focus-visible {
    outline-offset: calc(-1 * var(--u));
    border-radius: calc(10 * var(--u));
  }
  .disc {
    display: grid;
    width: calc(44 * var(--u));
    height: calc(44 * var(--u));
    padding: calc(9 * var(--u));
    border-radius: 50%;
    background: radial-gradient(circle at 50% 0, #1b202c, #05070c 75%);
    box-shadow:
      inset 0 0 0 calc(1.5 * var(--u)) rgba(255, 255, 255, 0.2),
      0 0 0 calc(3 * var(--u)) rgba(5, 7, 12, 0.7);
    transition: transform var(--dur-fast) var(--ease);
  }
  .ready {
    color: #ffffff;
    cursor: pointer;
  }
  .ready .disc {
    background: radial-gradient(circle at 50% 12%, var(--accent), rgba(var(--accent-rgb), 0.34) 95%) var(--deep);
    box-shadow:
      inset 0 0 0 calc(1.5 * var(--u)) var(--lit),
      0 0 0 calc(3 * var(--u)) rgba(5, 7, 12, 0.7),
      0 0 calc(17 * var(--u)) calc(2 * var(--u)) rgba(var(--accent-rgb), 0.6);
  }
  .ready:hover .disc {
    transform: translateY(calc(-2 * var(--u)));
  }
  .ready:active .disc,
  .asked .disc {
    transform: scale(0.94);
  }
  .taken .disc {
    box-shadow:
      inset 0 0 0 calc(1.5 * var(--u)) var(--accent),
      0 0 0 calc(3 * var(--u)) rgba(5, 7, 12, 0.7);
  }
  .taken .disc :global(.thing) {
    opacity: 0.4;
  }
  .badge {
    position: absolute;
    top: calc(30 * var(--u));
    left: 50%;
    display: grid;
    place-items: center;
    width: calc(18 * var(--u));
    height: calc(18 * var(--u));
    margin-left: calc(8 * var(--u));
    border-radius: 50%;
    background: #1f2636;
    box-shadow: 0 0 0 calc(2 * var(--u)) #080b12;
    color: var(--text-2);
  }
  .taken .badge {
    background: var(--accent);
    color: #ffffff;
  }
</style>
