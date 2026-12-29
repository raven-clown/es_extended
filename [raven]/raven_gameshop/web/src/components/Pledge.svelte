<script>
  import Icon from "./Icon.svelte";
  import { pledge } from "../lib/game.svelte.js";

  const at = $derived(pledge());
</script>

{#if at}
  <div class="pledge" class:next={at.next}>
    <p><b>{at.text}</b><span>{at.of}</span></p>
    <span class="line r-bar"><i style="transform:translateX({((at.points + (at.next ? 1 : 0)) / at.after) * 100 - 100}%)"></i></span>
    {#if at.ask}<small><Icon name="lock" size={12} />{at.ask}</small>{/if}
  </div>
{/if}

<style>
  .pledge {
    min-width: calc(240 * var(--u));
    display: flex;
    flex-direction: column;
    gap: calc(7 * var(--u));
    font-size: calc(15 * var(--u));
  }
  p {
    display: flex;
    justify-content: space-between;
    gap: calc(16 * var(--u));
    margin: 0;
    white-space: nowrap;
  }
  b {
    font-weight: 500;
  }
  p span,
  small {
    color: var(--text-2);
  }
  .next b {
    color: var(--accent);
  }
  small {
    display: flex;
    align-items: center;
    gap: calc(6 * var(--u));
    font-size: calc(13.5 * var(--u));
  }
  .line {
    height: calc(8 * var(--u));
  }
</style>
