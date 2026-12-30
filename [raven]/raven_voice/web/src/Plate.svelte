<script>
  import { barsOf, partsOf, placeOf, wordOf, wordsOf } from "./lib/plate.js";
  import { rise } from "./lib/motion.js";

  let { plate, texts, now } = $props();

  const HEIGHTS = [8, 12, 17];
  const MIC = "M12 14.5a3 3 0 0 0 3-3v-4a3 3 0 0 0-6 0v4a3 3 0 0 0 3 3zM6 11.5a6 6 0 0 0 12 0M12 17.5v3";
  const SLASH = "M5 4.5l14 15";
  const WAVES = "M8.5 15.5a5 5 0 0 1 0-7M15.5 8.5a5 5 0 0 1 0 7M5.7 18.3a9 9 0 0 1 0-12.6M18.3 5.7a9 9 0 0 1 0 12.6M12 12h.01";
  const PHONE = "M6.6 4.5h2.6l1.4 3.6-1.8 1.3a11 11 0 0 0 5.8 5.8l1.3-1.8 3.6 1.4v2.6a2 2 0 0 1-2.2 2A15.3 15.3 0 0 1 4.6 6.7a2 2 0 0 1 2-2.2z";

  const parts = $derived(partsOf(plate, now));
  const word = $derived(wordOf(texts, now, plate.names));
  const words = $derived(wordsOf(texts, now, plate.names));
  const bars = $derived(barsOf(now));
  // The number stays while the part fades away
  let channel = $state("");
  $effect.pre(() => {
    if (parts.radio) channel = parts.radio;
  });
</script>

{#snippet disc(path, lit, off)}
  <span class="disc">
    <i class="r-disc off"></i>
    <i class="r-disc calm shine" class:on={lit && !off}></i>
    <i class="r-disc calm red shine" class:on={off}></i>
    <svg viewBox="0 0 24 24">
      <path d={path} />
      <path class="slash" class:on={off} d={SLASH} />
    </svg>
  </span>
{/snippet}

<div class="plates" class:left={plate.side === "left"} style={placeOf(plate, now)}>
  {#if parts.call}
    <div class="chip" in:rise out:rise={{ duration: 150 }}>
      {@render disc(PHONE, true, false)}
      {texts.call}
    </div>
  {/if}
  {#if parts.radio}
    <div class="chip" in:rise out:rise={{ duration: 150 }}>
      {@render disc(WAVES, now.sending, false)}
      {texts.radio}
      <b>{channel}</b>
    </div>
  {/if}
  {#if parts.range}
    <div class="chip" in:rise out:rise={{ duration: 150 }}>
      {@render disc(MIC, now.talking, now.muted)}
      <span class="words">
        {#each words as one (one)}<span class:on={one === word} aria-hidden={one !== word}>{one}</span>{/each}
      </span>
      <span class="bars">
        {#each HEIGHTS as height, i (height)}<i class:on={i < bars} style="height: calc({height} * var(--u))"></i>{/each}
      </span>
    </div>
  {/if}
</div>

<style>
  .plates {
    --u: calc(var(--p) * var(--plate-scale, 1) * 0.94);
    position: absolute;
    display: flex;
    gap: calc(12 * var(--u));
  }
  .left {
    flex-direction: row-reverse;
  }
  .chip {
    display: flex;
    align-items: center;
    gap: calc(8 * var(--u));
    height: calc(36 * var(--u));
    padding: 0 calc(15 * var(--u)) 0 calc(5 * var(--u));
    border-radius: calc(18 * var(--u));
    font: 500 calc(14 * var(--u)) / 1 var(--font-head);
    white-space: nowrap;
    background:
      radial-gradient(calc(190 * var(--u)) calc(90 * var(--u)) at 0 0, rgba(var(--accent-rgb), 0.13), transparent 74%),
      linear-gradient(180deg, rgba(15, 17, 22, 0.9), rgba(6, 7, 10, 0.94));
    box-shadow:
      inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.085),
      inset 0 calc(1 * var(--u)) 0 rgba(255, 255, 255, 0.1),
      0 0 0 calc(2.5 * var(--u)) rgba(5, 6, 9, 0.45),
      0 calc(10 * var(--u)) calc(22 * var(--u)) rgba(0, 0, 0, 0.42);
  }
  b {
    min-width: calc(17 * var(--u));
    font-weight: 600;
    color: #ffffff;
  }

  .disc {
    position: relative;
    flex: none;
    width: calc(24 * var(--u));
    height: calc(24 * var(--u));
    margin: 0 calc(5 * var(--u)) 0 calc(2 * var(--u));
  }
  .disc .r-disc,
  .disc svg {
    position: absolute;
    inset: 0;
  }
  .disc .r-disc {
    --size: 24;
  }
  .disc .off {
    box-shadow:
      inset 0 calc(1 * var(--u)) 0 rgba(255, 255, 255, 0.16),
      0 0 0 calc(2 * var(--u)) var(--deep);
  }
  .disc .calm {
    box-shadow:
      inset 0 calc(1 * var(--u)) calc(1 * var(--u)) rgba(255, 255, 255, 0.45),
      0 0 0 calc(2 * var(--u)) var(--deep);
  }
  .disc .red {
    --c: var(--red-rgb);
  }
  .shine {
    opacity: 0;
    transition: opacity var(--dur-fast) var(--ease);
  }
  .shine.on {
    opacity: 1;
  }
  svg {
    width: 100%;
    height: 100%;
    padding: calc(5.5 * var(--u));
    fill: none;
    stroke: #ffffff;
    stroke-width: 1.8;
    stroke-linecap: round;
    stroke-linejoin: round;
  }
  .slash {
    stroke-dasharray: 21;
    stroke-dashoffset: 21;
    opacity: 0;
    transition:
      stroke-dashoffset var(--dur) var(--ease),
      opacity var(--dur-fast) var(--ease);
  }
  .slash.on {
    stroke-dashoffset: 0;
    opacity: 1;
  }

  .words {
    display: grid;
    justify-items: center;
    line-height: 1.5;
  }
  .words span {
    grid-area: 1 / 1;
    opacity: 0;
    transform: translateY(calc(5 * var(--u)));
    transition:
      opacity var(--dur-fast) var(--ease),
      transform var(--dur) var(--ease);
  }
  .words .on {
    opacity: 1;
    transform: none;
  }

  .bars {
    display: flex;
    align-items: center;
    gap: calc(2.5 * var(--u));
  }
  .bars i {
    width: calc(2.5 * var(--u));
    border-radius: calc(2 * var(--u));
    background: rgba(255, 255, 255, 0.22);
    transition: background-color var(--dur) var(--ease);
  }
  .bars .on {
    background: var(--accent);
  }
</style>
