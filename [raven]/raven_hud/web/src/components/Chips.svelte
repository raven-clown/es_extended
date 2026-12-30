<script>
  import { dissolve } from "../lib/motion.js";
  import Icon from "./Icon.svelte";

  let { voice, duty, texts } = $props();

  const WAVES = [8, 12, 17];
  const there = (value) => typeof value === "number";
  const police = $derived(there(duty.police));
  const medics = $derived(there(duty.medics));
</script>

<div class="chips">
  {#if there(voice.range)}
    <div class="chip plate" transition:dissolve>
      <i class="r-disc calm"><Icon name="mic" size={13} /></i>
      {texts[`voice_${voice.range}`] || voice.name || ""}
      <span class="waves">
        {#each WAVES as height, i (height)}<i class:on={i < voice.range} style="height:calc({height} * var(--u))"></i>{/each}
      </span>
    </div>
  {/if}
  {#if police || medics}
    <div class="chip plate" transition:dissolve>
      {#if police}<i class="r-disc calm hole"><Icon name="shield" size={13} /></i>{duty.police}{/if}
      {#if police && medics}<em></em>{/if}
      {#if medics}<i class="r-disc calm hole"><Icon name="cross" size={13} /></i>{duty.medics}{/if}
    </div>
  {/if}
</div>

<style>
  .chips {
    --u: calc(var(--p) * var(--scale) * var(--chips-scale) * 0.76);
    position: absolute;
    right: calc(var(--chips-right) * var(--p));
    bottom: calc(var(--chips-bottom) * var(--p));
    display: flex;
    gap: calc(12 * var(--u));
  }
  .chip {
    display: flex;
    align-items: center;
    gap: calc(8 * var(--u));
    height: calc(36 * var(--u));
    padding: 0 calc(15 * var(--u)) 0 calc(5 * var(--u));
    border-radius: calc(18 * var(--u));
    font-size: calc(14 * var(--u));
    white-space: nowrap;
  }
  .r-disc {
    --size: 24;
    margin: 0 calc(5 * var(--u)) 0 calc(2 * var(--u));
  }
  .r-disc :global(svg) {
    stroke-width: 1.8;
  }
  em {
    width: calc(1 * var(--u));
    height: calc(14 * var(--u));
    margin: 0 calc(3 * var(--u));
    background: rgba(255, 255, 255, 0.16);
  }
  .waves {
    display: flex;
    align-items: center;
    gap: calc(2.5 * var(--u));
  }
  .waves i {
    width: calc(2.5 * var(--u));
    border-radius: calc(2 * var(--u));
    background: rgba(255, 255, 255, 0.22);
    transition: background-color var(--dur) var(--ease);
  }
  .waves .on {
    background: var(--accent);
  }
</style>
