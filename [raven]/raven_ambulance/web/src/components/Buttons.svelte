<script>
  import SubtleNumber from "./SubtleNumber.svelte";
  import { clock, fill } from "../lib/format.js";
  import { dissolve, slide } from "../lib/motion.js";

  let { list, keys, hold } = $props();
</script>

<div class="keys">
  {#each list as button (button.key)}
    {@const held = hold.key === button.key && hold.ms > 0}
    <div class="key" class:main={button.main} class:off={button.wait > 0} class:last={button.danger} class:held animate:slide in:dissolve={{ delay: 90 }} out:dissolve={{ duration: 100 }}>
      <i class="fill" style:--hold="{held ? hold.ms : 150}ms"></i>
      <kbd>{keys[button.key]}</kbd>
      <span class="title">{button.title}</span>
      {#if button.wait > 0 && button.time}
        <em><SubtleNumber value={button.wait} format={(n) => fill(button.time, { time: clock(n) })} even /></em>
      {:else if button.wait <= 0 && button.note}
        <em in:dissolve>{button.note}</em>
      {/if}
    </div>
  {/each}
</div>

<style>
  .keys {
    display: flex;
    gap: calc(6 * var(--u));
    height: calc(60 * var(--u));
    padding: calc(9 * var(--u)) calc(14 * var(--u)) calc(10 * var(--u));
    border-top: 1px solid var(--line);
    background: rgba(3, 5, 9, 0.34);
  }

  .key {
    position: relative;
    display: flex;
    align-items: center;
    gap: calc(9 * var(--u));
    min-width: 0;
    height: calc(40 * var(--u));
    padding: 0 calc(14 * var(--u)) 0 calc(8 * var(--u));
    border-radius: 999px;
    overflow: hidden;
    font: 500 calc(15 * var(--u)) / 1.4 var(--font-head);
    white-space: nowrap;
    transition: color var(--dur) var(--ease);
  }

  .key > * {
    position: relative;
  }

  .key.last {
    margin-left: auto;
  }

  .key::before,
  .key::after {
    content: "";
    position: absolute;
    inset: 0;
    border-radius: inherit;
    opacity: 0;
    transition: opacity var(--dur) var(--ease);
  }

  .key::before {
    background: linear-gradient(180deg, rgba(var(--accent-rgb), 0.2), rgba(var(--accent-rgb), 0.42));
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--accent);
  }

  .key::after {
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--red-line);
  }

  .main::before,
  .held::after {
    opacity: 1;
  }

  .key .fill {
    position: absolute;
    inset: 0;
    background: var(--red-soft);
    transform: translateX(-100%);
    transition: transform var(--hold) linear;
    border-radius: inherit;
  }

  .held .fill {
    transform: none;
  }

  .title,
  em {
    overflow: hidden;
    text-overflow: ellipsis;
  }

  em {
    font-style: normal;
    color: var(--text-2);
    transition: color var(--dur) var(--ease);
  }

  .main em {
    color: var(--lit);
  }

  .off,
  .off em,
  .off kbd {
    color: var(--muted);
  }
</style>
