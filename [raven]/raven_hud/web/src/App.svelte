<script>
  import Chips from "./components/Chips.svelte";
  import Corner from "./components/Corner.svelte";
  import Middle from "./components/Middle.svelte";
  import Panel from "./components/Panel.svelte";
  import Status from "./components/Status.svelte";
  import { hud } from "./lib/hud.svelte.js";
  import { dissolve, rise } from "./lib/motion.js";

  const { view, me, voice, duty, car, panel } = hud;
  const setup = $derived(hud.setup);
  const dials = $derived(setup?.features.dials);
</script>

{#if setup}
  {@const { texts, look, units, features } = setup}
  <div class="hud" class:shown={view.shown}>
    {#if view.map}<div class="rim" transition:dissolve></div>{/if}
    <Status {me} {look} {features} />
    <Chips {voice} {duty} {texts} />
    {#if dials && view.car && car.kind}
      {#key `${view.mode} ${car.kind === "slow"}`}
        <div class="dials" in:rise out:dissolve={{ duration: 150 }}>
          {#if car.kind === "slow"}
            <div class="slow plate {view.mode}"><b>{car.speed ?? 0}</b>{texts[units]}</div>
          {:else if view.mode === "middle"}
            <Middle {car} {texts} features={dials} limits={look.limits} {units} />
          {:else}
            <Corner {car} {texts} features={dials} limits={look.limits} {units} />
          {/if}
        </div>
      {/key}
    {/if}
    {#if view.panel && features.panel}
      <Panel {panel} {car} {texts} {features} limits={look.limits} mode={view.mode} />
    {/if}
  </div>
{/if}

<style>
  .rim {
    --m: calc(var(--p) * var(--scale) * var(--status-scale));
    position: absolute;
    left: calc(var(--status-left) * var(--p));
    bottom: calc(var(--status-bottom) * var(--p) + 72 * var(--m));
    width: calc(270 * var(--m));
    height: calc(160 * var(--m));
    border-radius: calc(12 * var(--m));
    box-shadow:
      inset 0 0 0 calc(1 * var(--m)) rgba(255, 255, 255, 0.12),
      0 0 0 calc(2.5 * var(--m)) rgba(5, 6, 9, 0.45),
      0 calc(12 * var(--m)) calc(26 * var(--m)) rgba(0, 0, 0, 0.5);
  }
  .dials {
    position: absolute;
    inset: 0;
    pointer-events: none;
  }
  .slow {
    --u: calc(var(--p) * var(--scale) * 0.78);
    position: absolute;
    display: flex;
    align-items: baseline;
    justify-content: center;
    gap: calc(8 * var(--u));
    width: calc(132 * var(--u));
    height: calc(52 * var(--u));
    border-radius: calc(12 * var(--u));
    font-size: calc(14 * var(--u));
    line-height: calc(52 * var(--u));
    color: var(--quiet);
  }
  .slow.corner {
    right: calc(var(--corner-right) * var(--p));
    bottom: calc(var(--corner-bottom) * var(--p));
  }
  .slow.middle {
    left: 50%;
    bottom: calc(var(--middle-bottom) * var(--p));
    margin-left: calc(-66 * var(--u));
  }
  .slow b {
    font-size: calc(28 * var(--u));
    font-weight: 600;
    color: #ffffff;
  }
</style>
