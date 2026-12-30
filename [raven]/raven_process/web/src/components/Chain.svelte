<script>
  import Card from "./Card.svelte";
  import Gauge from "./Gauge.svelte";
  import Icon from "./Icon.svelte";
  import Lane from "./Lane.svelte";
  import { promise } from "../lib/rules.js";

  let { work } = $props();

  const doneAt = (i) => work.stars[i] !== undefined;
  const nowAt = (i) => i === work.station - 1 && work.running;
  const gives = $derived(work.gives.slice(0, 3));
</script>

<div class="plate chain">
  {#each work.stations as station, i}
    {#if i > 0}<span class="lane"><Lane w={44} /></span>{/if}
    <div class="step" class:lit={doneAt(i) || nowAt(i)}>
      <Gauge r={50} from={doneAt(i) ? 1 : 0} to={doneAt(i) || nowAt(i) ? 1 : 0} ms={nowAt(i) ? work.duration : 0} color={doneAt(i) ? "var(--accent)" : "#fff"}>
        <i class="r-disc" class:off={!doneAt(i) && !nowAt(i)}><Icon name={station.icon} /></i>
      </Gauge>
      <span class="name">{station.label}</span>
      <span class="stars">
        {#each [0, 1, 2] as n}
          <svg viewBox="0 0 24 24" class:on={n < (work.stars[i] ?? 0)}>
            <path d="M12 2l3 6.500 7 .8-5.200 4.800 1.400 7L12 17.600 5.800 21.100l1.400-7L2 9.300l7-.8z" />
          </svg>
        {/each}
      </span>
    </div>
  {/each}
  <span class="lane last"><Lane w={72} /></span>
  {#each gives as give, i}
    <div class="gives">
      <Card thing={{ ...give, text: promise(work, i) }} size={gives.length > 1 ? 86 : 112} on={i === 0} />
      <span class="name">{give.label}</span>
    </div>
  {/each}
</div>

<style>
  .chain {
    display: flex;
    align-items: flex-start;
    height: calc(172 * var(--k));
    padding: calc(16 * var(--k)) calc(32 * var(--k)) 0 calc(16 * var(--k));
  }
  .step,
  .gives {
    display: flex;
    flex-direction: column;
    align-items: center;
    width: calc(120 * var(--k));
  }
  .step {
    margin-right: calc(-2 * var(--k));
  }
  .gives {
    width: calc(112 * var(--k));
    margin-top: calc(-2 * var(--k));
  }
  .gives + .gives {
    margin-left: calc(6 * var(--k));
  }
  .lane {
    display: flex;
    margin: calc(49 * var(--k)) calc(-1 * var(--k)) 0;
  }
  .last {
    margin-right: calc(28 * var(--k));
  }
  .r-disc {
    --size: 0;
    width: calc(66 * var(--k));
    height: calc(66 * var(--k));
    box-shadow:
      inset 0 1px 1px rgba(255, 255, 255, 0.5),
      0 0 0 calc(2 * var(--k)) #070910;
  }
  .r-disc.off {
    box-shadow:
      inset 0 1px 0 rgba(255, 255, 255, 0.16),
      0 0 0 calc(2 * var(--k)) #070910;
  }
  .name {
    overflow: hidden;
    max-width: 100%;
    margin-top: calc(6 * var(--k));
    font-weight: 600;
    font-size: calc(14 * var(--k));
    line-height: calc(20 * var(--k));
    text-overflow: ellipsis;
    white-space: nowrap;
    color: var(--muted);
    transition: color var(--in) var(--ease);
  }
  .lit .name,
  .gives .name {
    color: #ffffff;
  }
  .stars {
    display: flex;
    gap: calc(4 * var(--k));
    margin-top: calc(1 * var(--k));
  }
  .stars svg {
    width: calc(15 * var(--k));
    height: calc(15 * var(--k));
    fill: rgba(255, 255, 255, 0.16);
    transition: fill var(--in) var(--ease);
  }
  .stars .on {
    fill: var(--accent);
  }
</style>
