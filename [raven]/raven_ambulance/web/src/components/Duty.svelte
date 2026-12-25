<script>
  import SubtleNumber from "./SubtleNumber.svelte";
  import { card, far } from "../lib/desk.js";
  import { clock, fill, num, parts } from "../lib/format.js";
  import { dissolve, rise } from "../lib/motion.js";

  // The cards of a medic while the game goes on
  let { config, offer, job, queue, meters, shown } = $props();

  const L = $derived(config.locale);
  const setup = $derived(config.window);
  const which = $derived(card(offer, job, queue));
  const zone = (entry) => setup.zones?.[entry.zone - 1]?.label;

  let now = $state(performance.now());
  $effect(() => {
    if (!shown || !(offer || job)) return undefined;
    now = performance.now();
    const timer = setInterval(() => (now = performance.now()), 200);
    return () => clearInterval(timer);
  });
  const rest = (entry, seconds) => Math.max(0, Math.ceil(seconds - (now - entry.at) / 1000));
</script>

{#if which}
  <aside class:off={!shown} style="{setup.side}:calc(28 * var(--u));top:{setup.top}%">
    {#key which === "queue" ? which : `${which}${(offer ?? job).n}`}
      <div class="frame" class:small={which === "queue"} in:rise={{ delay: 60 }} out:dissolve={{ duration: 120 }}>
        <div class="card {which}">
          {#if which === "queue"}
            <span><small>{L.your_place}</small><b><SubtleNumber value={queue[0]} format={() => fill(L.place_of, { n: queue[0], all: queue[1] })} /></b></span>
            <span class="end"><small>{L.legend_waiting}</small><b><SubtleNumber value={queue[2]} format={() => parts(L.cases_n, num(queue[2])).join("")} /></b></span>
          {:else}
            {@const entry = offer ?? job}
            <div class="head"><b>{offer ? entry.name : fill(L.on_the_way, { name: entry.name })}</b>{#if entry.count > 1}<i class="chip">{fill(L.more_people, { n: entry.count - 1 })}</i>{/if}{#if entry.marked}<i class="chip warn">{L.marked}</i>{/if}</div>
            <p>{[entry.street, offer && zone(entry), far(meters ?? entry.meters, L)].filter(Boolean).join(", ")}</p>
            {#if entry.note}<p>{entry.note}</p>{/if}
            {#if offer}
              {#if entry.helper}<p>{L.helper}</p>{/if}
              <div class="keys"><span><kbd>{config.keys.take}</kbd>{L.do_take}</span><span><kbd>{config.keys.pass}</kbd>{L.do_pass}</span><em><SubtleNumber value={rest(entry, entry.seconds)} even /></em></div>
              <i class="line" style="animation-duration:{entry.seconds}s"></i>
            {:else}
              <div class="keys">
                {#if entry.left !== undefined}<span class="up">{L.up_in}<b><SubtleNumber value={rest(entry, entry.left)} format={clock} even /></b></span>{/if}
                {#if setup.dispatch.more && entry.want === entry.medics && entry.want < setup.most}<span><kbd>{config.keys.more}</kbd>{L.do_more}</span>{:else if entry.want > entry.medics}<span class="up">{L.more_coming}</span>{/if}
              </div>
            {/if}
          {/if}
        </div>
      </div>
    {/key}
  </aside>
{/if}

<style>
  aside {
    position: absolute;
    display: grid;
    transition: opacity 150ms var(--ease);
  }
  aside.off {
    opacity: 0;
  }
  .frame {
    grid-area: 1 / 1;
    align-self: start;
    width: calc(430 * var(--u));
    padding: calc(5 * var(--u));
    border-radius: calc(13 * var(--u));
    background: var(--frame);
    box-shadow: inset 0 0 0 1px var(--frame-ring), 0 calc(18 * var(--u)) calc(44 * var(--u)) calc(-18 * var(--u)) rgba(0, 0, 0, 0.7);
  }
  .card {
    position: relative;
    overflow: hidden;
    padding: calc(16 * var(--u)) calc(18 * var(--u));
    border-radius: calc(8 * var(--u));
    background: rgba(10, 12, 18, 0.8);
  }
  .card.queue {
    display: flex;
    justify-content: space-between;
    padding: calc(12 * var(--u)) calc(18 * var(--u));
  }
  .frame.small {
    width: calc(300 * var(--u));
  }
  small {
    display: block;
    font-size: calc(13.5 * var(--u));
    line-height: 1.5;
    color: var(--text-2);
  }
  .queue b {
    font: 600 calc(23 * var(--u)) / 1.3 var(--font-head);
  }
  .end {
    text-align: right;
  }
  .head {
    display: flex;
    align-items: center;
    gap: calc(8 * var(--u));
  }
  .head b {
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font: 600 calc(20 * var(--u)) / 1.5 var(--font-head);
  }
  .chip {
    font-style: normal;
  }
  p {
    margin: 0;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font-size: calc(15 * var(--u));
    line-height: 1.6;
    color: var(--text-2);
  }
  .keys {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: calc(22 * var(--u));
    margin-top: calc(12 * var(--u));
    font-size: calc(15 * var(--u));
    white-space: nowrap;
  }
  .keys span {
    display: flex;
    align-items: center;
    gap: calc(9 * var(--u));
  }
  .keys em {
    margin-left: auto;
    font: 600 calc(20 * var(--u)) / 1.3 var(--font-head);
  }
  .up {
    color: var(--text-2);
  }
  .up b {
    font: 600 calc(17 * var(--u)) / 1.4 var(--font-head);
    color: var(--text);
  }
  .line {
    position: absolute;
    left: 0;
    right: 0;
    bottom: 0;
    height: calc(4 * var(--u));
    background: var(--accent);
    transform-origin: left;
    animation: drain linear both;
  }
  @keyframes drain {
    to {
      transform: scaleX(0);
    }
  }
</style>
