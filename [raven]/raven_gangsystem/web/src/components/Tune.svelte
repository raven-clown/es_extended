<script>
  import { onDestroy } from "svelte";
  import Icon from "./Icon.svelte";
  import { app } from "../lib/store.svelte.js";
  import { fill } from "../lib/logic.js";

  // The radio channel of the gang, a click goes to it
  let { gang } = $props();

  const t = $derived(app.t);
  let there = $state(false);
  let timer = 0;

  async function join() {
    if (!(await app.act("radio", gang.id))) return;
    there = true;
    clearTimeout(timer);
    timer = setTimeout(() => (there = false), 2500);
  }

  onDestroy(() => clearTimeout(timer));
</script>

{#snippet words(name, text, on)}
  <span class="words" class:on aria-hidden={!on}><Icon {name} />{text}</span>
{/snippet}

{#if app.viewOnly}
  <div class="tune">{@render words("radio", fill(t.radio_channel, { channel: gang.radio }), true)}</div>
{:else}
  <button type="button" class="tune press" title={t.radio_join} disabled={app.busy} onclick={join}>
    {@render words("radio", fill(t.radio_channel, { channel: gang.radio }), !there)}
    {@render words("done", fill(t.radio_on, { channel: gang.radio }), there)}
  </button>
{/if}

<style>
  .tune {
    display: grid;
    flex: none;
    width: 100%;
    height: 4.4rem;
    margin-top: 1.6rem;
    border-radius: 999px;
    background: rgba(3, 5, 9, 0.44);
    font: 500 1.55rem var(--font-ui);
    box-shadow: var(--rim);
  }

  .press {
    transition: background-color var(--fast) var(--ease);
  }

  .press:hover {
    background-color: rgba(3, 5, 9, 0.62);
  }

  .words {
    display: flex;
    grid-area: 1 / 1;
    align-items: center;
    justify-content: center;
    gap: 0.8rem;
    opacity: 0;
    transition: opacity var(--slow) var(--ease);
  }

  .words.on {
    opacity: 1;
  }
</style>
