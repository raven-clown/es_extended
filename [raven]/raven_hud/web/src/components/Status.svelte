<script>
  import { RAVEN } from "../lib/icons.js";
  import Icon from "./Icon.svelte";
  import Medal from "./Medal.svelte";
  import Need from "./Need.svelte";
  import Sweep from "./Sweep.svelte";

  let { me, look, features } = $props();

  const NEEDS = ["food", "water", "air"];
  const plate = $derived(features.status);
  const bad = $derived(typeof me.hp === "number" && me.hp < look.limits.health);
  const facts = $derived(
    [
      ["person", me.id],
      ["day", me.date],
      ["clock", me.clock],
    ].filter(([, value]) => value !== undefined && value !== false),
  );
  const needs = $derived(NEEDS.filter((name) => typeof me[name] === "number"));
</script>

<div class="status">
  {#if plate}
    <div class="bars plate">
      <div class="alarm" class:on={bad}></div>
      <svg class="ghost" viewBox="0 0 256 256"><path d={RAVEN} fill-rule="evenodd" /></svg>
      {#if typeof me.hp === "number"}
        <span class="mark" class:bad style="top:calc(10 * var(--u))"><Icon name="heart" solid size={18} /></span>
        <div class="bar line" style="top:calc(12 * var(--u));height:calc(14 * var(--u))"><i class="hp" class:bad style="transform:translateX({me.hp - 100}%)"></i></div>
        <b class="value" class:bad>{me.hp}</b>
      {/if}
      {#if typeof me.armour === "number"}
        <span class="mark small" class:none={!me.armour}><Icon name="shield" solid size={15} /></span>
        <div class="bar line" style="top:calc(36 * var(--u));height:calc(6 * var(--u))"><i style="transform:translateX({me.armour - 100}%)"></i></div>
        <b class="value small">{me.armour}</b>
      {/if}
      <div class="facts">
        {#each facts as [sign, value] (sign)}
          <span><Icon name={sign} solid size={13} />{value}</span>
        {/each}
      </div>
    </div>
    <Medal x={41} y={41} r={41} red={bad}>
      {#snippet art()}
        {#if typeof me.run === "number"}
          <Sweep center={41} radius={34} from={90} sweep={360} share={me.run / 100} width={4.5} color="#fff" rest="rgba(255,255,255,.12)" calm />
        {/if}
      {/snippet}
      <i class="r-disc calm emblem" style={bad ? "--c:var(--red-rgb)" : ""}>
        {#if look.emblem}
          <img src={look.emblem} alt="" />
        {:else}
          <svg viewBox="0 0 256 256"><path d={RAVEN} fill="#fff" fill-rule="evenodd" /></svg>
        {/if}
      </i>
    </Medal>
  {/if}
  {#each needs as name, i (name)}
    <Need x={(plate ? 414 : 30) + i * 72} {name} value={me[name]} low={me[name] < look.limits.needs} />
  {/each}
</div>

<style>
  .status {
    --u: calc(var(--p) * var(--scale) * var(--status-scale) * 0.72);
    position: absolute;
    left: calc(var(--status-left) * var(--p));
    bottom: calc(var(--status-bottom) * var(--p));
    height: calc(82 * var(--u));
  }
  .bars {
    position: absolute;
    left: calc(34 * var(--u));
    top: calc(2 * var(--u));
    width: calc(341 * var(--u));
    height: calc(78 * var(--u));
    border-radius: calc(12 * var(--u));
  }
  .alarm {
    position: absolute;
    inset: 0;
    border-radius: inherit;
    background:
      radial-gradient(calc(230 * var(--u)) calc(110 * var(--u)) at 0 0, rgba(var(--red-rgb), 0.22), transparent 74%),
      linear-gradient(180deg, rgba(20, 15, 18, 0.9), rgba(9, 6, 8, 0.94));
    opacity: 0;
    transition: opacity var(--dur) var(--ease);
  }
  .alarm.on {
    opacity: 1;
  }
  .ghost {
    position: absolute;
    right: calc(5 * var(--u));
    top: calc(-6 * var(--u));
    width: calc(90 * var(--u));
    height: calc(90 * var(--u));
    clip-path: inset(calc(6 * var(--u)) 0);
    fill: #cfeaff;
    fill-opacity: 0.07;
  }
  .mark {
    position: absolute;
    left: calc(60 * var(--u));
    color: var(--accent);
    transition: color var(--dur) var(--ease);
  }
  .mark.small {
    left: calc(61 * var(--u));
    top: calc(32 * var(--u));
    color: #ffffff;
  }
  .mark.none {
    color: #5c6779;
  }
  .line {
    position: absolute;
    left: calc(84 * var(--u));
    width: calc(203 * var(--u));
  }
  .line .hp {
    background: var(--accent);
  }
  .line .hp.bad {
    background: rgb(var(--red-rgb));
  }
  .value {
    position: absolute;
    right: calc(14 * var(--u));
    top: calc(10 * var(--u));
    font-size: calc(19 * var(--u));
    font-weight: 600;
    line-height: calc(18 * var(--u));
    text-shadow: 0 0 calc(12 * var(--u)) rgba(255, 255, 255, 0.42);
    transition: color var(--dur) var(--ease);
  }
  .value.small {
    top: calc(31 * var(--u));
    font-size: calc(15 * var(--u));
    line-height: calc(16 * var(--u));
    color: #c9d2e2;
  }
  .bad {
    color: rgb(var(--red-rgb));
  }
  .facts {
    position: absolute;
    left: calc(60 * var(--u));
    right: calc(13 * var(--u));
    bottom: calc(7 * var(--u));
    display: flex;
    justify-content: space-between;
    font-size: calc(15.5 * var(--u));
    line-height: calc(18 * var(--u));
    white-space: nowrap;
    color: #dbe3ef;
  }
  .facts span {
    display: flex;
    align-items: center;
    gap: calc(4 * var(--u));
  }
  .facts :global(svg) {
    color: var(--accent);
  }
  .emblem {
    --size: 60;
    position: absolute;
    left: calc(11 * var(--u));
    top: calc(11 * var(--u));
    overflow: hidden;
  }
  .emblem svg {
    width: calc(42 * var(--u));
    height: calc(42 * var(--u));
  }
  .emblem img {
    width: 100%;
    height: 100%;
    object-fit: cover;
  }
</style>
