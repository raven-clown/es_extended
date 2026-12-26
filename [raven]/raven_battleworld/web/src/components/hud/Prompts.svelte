<script>
  import { here } from "../../lib/store.svelte.js";
  import { dissolve, rise } from "../../lib/motion.js";
  import { fill } from "../../lib/text.js";

  // Lockers of the base, and somebody who can be got up
  let { match, L } = $props();

  const ROUND = 2 * Math.PI * 19;
  const list = $derived(here.prompts.filter((prompt) => prompt.what !== "base"));
  const nameOf = (place) => match.people[place]?.name ?? "";
  const text = (prompt) => (prompt.what === "own" ? L.locker_own : `${L.locker_gang} ${prompt.name}`);
</script>

<div class="prompts">
  {#if here.saving}
    <div class="one" in:rise={{ far: 8 }} out:dissolve={{ duration: 120 }}>
      <svg viewBox="0 0 46 46" aria-hidden="true">
        <circle cx="23" cy="23" r="19" fill="rgba(13,16,24,.8)" stroke="rgba(255,255,255,.18)" stroke-width="4" />
        <circle class="run clock" cx="23" cy="23" r="19" fill="none" stroke="var(--ok)" stroke-width="4" stroke-linecap="round" stroke-dasharray={ROUND} transform="rotate(-90 23 23)" style="--round:{ROUND};animation-duration:{here.saving.seconds}s" />
        <path d="M20 14h6v6h6v6h-6v6h-6v-6h-6v-6h6z" fill="var(--ok)" />
      </svg>
      {fill(L.reviving, nameOf(here.saving.place))}
    </div>
  {:else if here.lying}
    <div class="one" in:rise={{ far: 8 }} out:dissolve={{ duration: 120 }}><kbd>{here.lying.key}</kbd>{fill(L.revive, nameOf(here.lying.place))}</div>
  {/if}
  {#each list as prompt (prompt.what)}
    <div class="one" in:rise={{ far: 8 }} out:dissolve={{ duration: 120 }}><kbd>{prompt.label}</kbd>{text(prompt)}</div>
  {/each}
</div>

<style>
  .prompts {
    position: absolute;
    left: calc(50% + 114 * var(--u));
    top: calc(600 * 1vh / 10.8);
    display: grid;
    gap: calc(12 * var(--u));
  }
  .one {
    display: flex;
    align-items: center;
    gap: calc(12 * var(--u));
    font: 600 calc(18 * var(--u)) / 1.5 var(--font-head);
    white-space: nowrap;
    text-shadow: 0 1px 6px #000;
  }
  kbd {
    min-width: calc(33 * var(--u));
    height: calc(33 * var(--u));
    font-size: calc(16 * var(--u));
    text-shadow: none;
  }
  svg {
    width: calc(46 * var(--u));
    height: calc(46 * var(--u));
  }
  .run {
    animation: fillup linear both;
  }
  @keyframes fillup {
    from {
      stroke-dashoffset: var(--round);
    }
    to {
      stroke-dashoffset: 0;
    }
  }
</style>
