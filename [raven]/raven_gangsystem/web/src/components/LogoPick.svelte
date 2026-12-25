<script>
  import { onDestroy } from "svelte";
  import Badge from "./Badge.svelte";
  import Icon from "./Icon.svelte";
  import { app } from "../lib/store.svelte.js";
  import { fill } from "../lib/logic.js";
  import { readLogo } from "../lib/logo.js";

  // The logo a gang brings itself. look = { tag, color, shape, logo }, onpick gets the logo, and the picture that has to be sent first
  let { gang, look, office, still, onpick } = $props();

  // The sizes a badge has in the window and the banner, beside the large one on the left
  const SIZES = [72, 64, 46, 38];
  const t = $derived(app.t);
  const rules = $derived(app.config.logo);
  let input = $state(null);
  let picture = $state.raw(null);
  let reading = $state(false);

  const mine = $derived(picture && look.logo === picture.url ? picture : null);
  const about = $derived(reading ? t.logo_reading : mine ? fill(t.logo_good, { side: mine.side, size: mine.kb }) : !look.logo ? t.logo_none_yet : look.logo === gang.logo ? t.logo_now : t.logo_not_saved);

  const forget = () => picture && URL.revokeObjectURL(picture.url);
  onDestroy(forget);

  async function read(event) {
    const file = event.currentTarget.files[0];
    event.currentTarget.value = "";
    if (!file || reading) return;
    reading = true;
    const answer = await readLogo(file, rules);
    reading = false;
    if (answer.why) return app.fail(answer.why);
    forget();
    picture = answer;
    onpick(answer.url, answer);
  }

  function choose() {
    app.sound();
    input.click();
  }
</script>

<div class="own">
  <div class="file">
    <button type="button" class="tile" disabled={still} aria-label={t.logo_pick} onclick={choose}>
      {#if look.logo}<Badge gang={look} size={110} />{:else}<Icon name="plus" />{/if}
    </button>
    <div class="cut">
      <strong class="cut">{mine?.name || t.field_logo}</strong>
      <p class="muted">{about}</p>
      <div class="picks">
        <button type="button" class="btn slim" disabled={still || reading} onclick={choose}>{look.logo ? t.logo_pick_new : t.logo_pick}</button>
        {#if look.logo}<button type="button" class="btn slim" onclick={() => (app.sound(), onpick(""))}>{t.logo_off}</button>{/if}
      </div>
    </div>
    <input type="file" accept="image/png" hidden bind:this={input} onchange={read} />
  </div>
  <div class="needs">
    <div><span>{t.logo_need_file}</span><b>{t.logo_need_png}</b></div>
    <div><span>{t.logo_need_shape}</span><b>{t.logo_need_square}</b></div>
    <div><span>{t.logo_need_size}</span><b>{rules.side} x {rules.side}</b></div>
    <div><span>{t.logo_need_most}</span><b>{rules.size} KB</b></div>
  </div>
  <div class="sizes">
    {#if gang.asks?.logo && !office && !mine}
      <Badge gang={{ ...look, logo: gang.asks.logo.to }} size={64} />
      <span class="cut">{fill(t.ask_waits, { what: t.field_logo })}</span>
      <button type="button" class="btn slim back" disabled={app.busy} onclick={() => app.act("ask_back", gang.id, "logo")}>{t.ask_back}</button>
    {:else}
      <span class="muted">{t.logo_sizes}</span>
      {#each SIZES as size (size)}<Badge gang={look} {size} />{/each}
    {/if}
  </div>
</div>

<style>
  .own {
    display: grid;
    gap: 1.4rem;
    align-content: start;
  }

  .file {
    display: grid;
    grid-template-columns: auto minmax(0, 1fr);
    align-items: center;
    gap: 1.8rem;
  }

  .file strong {
    display: block;
    font: 600 1.7rem/1.4 var(--font-ui);
  }

  .file .picks {
    margin-top: 0.9rem;
  }

  .tile {
    display: grid;
    place-items: center;
    width: 13rem;
    height: 13rem;
    border-radius: 0.8rem;
    background: repeating-conic-gradient(rgba(255, 255, 255, 0.07) 0 25%, rgba(0, 0, 0, 0.16) 0 50%) 0 0 / 1.6rem 1.6rem;
    box-shadow: inset 0 0 0 1px var(--line);
    color: var(--muted);
    transition: box-shadow var(--fast) var(--ease);
  }

  .tile:hover:not(:disabled) {
    box-shadow: inset 0 0 0 1.5px var(--accent);
  }

  .needs {
    display: grid;
    grid-template-columns: repeat(4, auto);
    justify-content: space-between;
    gap: 1.2rem;
    padding: 1.1rem 0;
    border-top: 1px solid var(--line);
    border-bottom: 1px solid var(--line);
  }

  .needs span {
    display: block;
    color: var(--muted);
    font-size: 1.35rem;
  }

  .needs b {
    font: 600 1.5rem/1.4 var(--font-ui);
  }

  .sizes {
    display: flex;
    align-items: center;
    gap: 1.8rem;
    height: 7.4rem;
  }

  .sizes .muted {
    margin-right: auto;
  }

  .back {
    margin-left: auto;
  }
</style>
