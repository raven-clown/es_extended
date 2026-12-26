<script>
  import Arm from "../Arm.svelte";
  import Names from "./Names.svelte";
  import { app, here, shades } from "../../lib/store.svelte.js";
  import { dissolve } from "../../lib/motion.js";
  import { fill } from "../../lib/text.js";

  // Watching from outside: names over the heads, who the camera is behind, and the keys. The client reads the mouse, nothing here is pressed
  let { match, covered = false, L } = $props();

  const stands = $derived(here.stands);
  const tones = $derived(shades(match));
  const person = $derived(match.people[stands.follow]);
  const hand = $derived(stands.hands[stands.follow] ?? 0);
  const label = $derived(hand ? app.config.weapons[hand - 1]?.label : app.config.fists);
  const keys = $derived([[L.mouse_left, L.stands_next], [L.mouse_right, L.stands_last], [L.mouse_wheel, L.stands_near], ["H", L.watch_names], ["X", L.watch_leave]]);
</script>

<div class="stands" class:covered transition:dissolve={{ duration: 200 }}>
  <div class="over" class:away={here.table}><Names {match} {tones} names={stands.names} picked={stands.follow} onpick={() => {}} /></div>
  <div class="hint">
    {#key stands.follow}
      <div class="who" in:dissolve={{ duration: 200 }}>
        <b style="color:{person ? tones[person.side].high : 'inherit'}">{person?.name ?? L.stands_all}</b>
        {#if person}<span><Arm code={hand} width={40} height={24} />{label}</span>{/if}
      </div>
    {/key}
    <small>{fill(L.stands_late, stands.delay)}</small>
    <div class="keys">{#each keys as [name, what] (name)}<span><kbd>{name}</kbd>{what}</span>{/each}</div>
  </div>
</div>

<style>
  .stands {
    position: absolute;
    inset: 0;
    pointer-events: none;
    transition: opacity 250ms var(--ease), visibility 0s;
  }
  .stands :global(button) {
    pointer-events: none;
  }
  .over {
    transition: opacity 150ms var(--ease);
  }
  .away {
    opacity: 0;
  }
  .covered {
    opacity: 0;
    visibility: hidden;
    transition: opacity 150ms var(--ease), visibility 0s 150ms;
  }
  .hint {
    position: absolute;
    left: 0;
    right: 0;
    bottom: calc(36 * 1vh / 10.8);
    display: grid;
    justify-items: center;
    text-shadow: 0 1px 6px rgba(0, 0, 0, 0.9);
    white-space: nowrap;
  }
  .who {
    display: flex;
    align-items: center;
    gap: calc(16 * var(--u));
    height: calc(38 * var(--u));
  }
  .who b {
    max-width: calc(420 * var(--u));
    overflow: hidden;
    text-overflow: ellipsis;
    font: 600 calc(25 * var(--u)) / 1.5 var(--font-head);
  }
  .who span {
    display: flex;
    align-items: center;
    gap: calc(8 * var(--u));
    font: 400 calc(17 * var(--u)) / 1.5 var(--font-body);
  }
  small {
    font: 400 calc(16 * var(--u)) / 1.5 var(--font-body);
    color: #d5dbe6;
  }
  .keys {
    display: flex;
    gap: calc(22 * var(--u));
    margin-top: calc(14 * var(--u));
    font: 600 calc(15.5 * var(--u)) / 1.5 var(--font-head);
  }
  .keys span {
    display: flex;
    align-items: center;
    gap: calc(9 * var(--u));
  }
  kbd {
    min-width: calc(32 * var(--u));
    height: calc(32 * var(--u));
    padding: 0 calc(8 * var(--u));
    font-size: calc(15 * var(--u));
    text-shadow: none;
  }
</style>
