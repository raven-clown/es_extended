<script>
  import { flip } from "svelte/animate";
  import BuffRing from "./BuffRing.svelte";
  import { app, time } from "../../lib/store.svelte.js";
  import { dissolve, glideOut, reduced, rise } from "../../lib/motion.js";

  let { person } = $props();

  const bar = $derived(app.config.buffBar);
  const list = $derived(Object.entries(person?.buffs ?? {}));
</script>

<div class="buffs" style="--bottom:{bar.bottom};--k:{bar.scale}">
  {#each list as [buff, data] (buff)}
    <div animate:flip={{ duration: reduced() ? 0 : 250, easing: glideOut }} in:rise={{ far: 8 }} out:dissolve={{ duration: 150 }}>
      <BuffRing buff={Number(buff)} {data} size={46} />
      <span>{app.config.buffs[buff - 1]?.name}<b>{Math.max(0, Math.ceil((data.till - time.now) / 1000))}</b></span>
    </div>
  {/each}
</div>

<style>
  .buffs {
    --u: calc(1vh / 10.8 * var(--ui-scale) * var(--k));
    position: absolute;
    left: 0;
    right: 0;
    bottom: calc(var(--bottom) * 1vh / 10.8);
    display: flex;
    justify-content: center;
    gap: calc(30 * var(--u));
    font: 400 calc(15 * var(--u)) / 1.35 var(--font-body);
    color: #e6eaf1;
    text-shadow: 0 1px 4px rgba(0, 0, 0, 0.9);
  }
  div > div {
    display: flex;
    align-items: center;
    gap: calc(11 * var(--u));
  }
  b {
    display: block;
    font: 600 calc(21 * var(--u)) / 1.1 var(--font-head);
    color: #fff;
  }
</style>
