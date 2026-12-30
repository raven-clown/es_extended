<script>
  // The own picture, and how the list and the clicks are for this player
  import Emblem from "./Emblem.svelte";
  import Icon from "./Icon.svelte";
  import Seg from "./Seg.svelte";
  import { initial } from "./state.js";

  let { state: known, setup, busy, loading, onpicture, onlink, onmode, onclicks, onback } = $props();
  const texts = $derived(setup.texts);
  const features = $derived(setup.window.features);
  const given = $derived(Array.from({ length: setup.window.avatars }, (_, i) => i + 1));
  let link = $state("");

  export function fresh() {
    link = "";
  }

  async function save(event) {
    event.preventDefault();
    if (link.trim() && !busy && (await onlink(link))) link = "";
  }
</script>

<div class="form">
  {#if features.avatars}
    <h4>{texts.picture}</h4>
    <div class="given">
      <button type="button" class="pick" class:on={known.me.picture === 0} aria-label={texts.picture_none} disabled={busy} onclick={() => onpicture(0)}><b>{initial(known.me.name)}</b></button>
      {#each given as number (number)}
        <button type="button" class="pick" class:on={known.me.picture === number} aria-label={`${texts.picture} ${number}`} disabled={busy} onclick={() => onpicture(number)}><Emblem {number} /></button>
      {/each}
      {#if known.phone}
        <button type="button" class="pick" aria-label={texts.picture_from_phone} title={texts.picture_from_phone} disabled={busy} onclick={() => onpicture("phone")}><Icon name="phone" size={19} /></button>
      {/if}
    </div>
    {#if features.ownPicture}
      <h4>{loading ? texts.picture_loading : texts.picture_link}</h4>
      <form class="entry" onsubmit={save}>
        <Icon name="link" size={17} />
        <input type="text" bind:value={link} placeholder={texts.picture_link_hint} aria-label={texts.picture_link} maxlength="500" spellcheck="false" autocomplete="off" />
        <button class="r-knob" class:turning={loading} type="submit" disabled={busy || !link.trim()} aria-label={texts.save}><Icon name="check" size={15} /></button>
      </form>
    {/if}
  {/if}
  <div class="wish">
    <span>{texts.list}</span>
    <Seg label={texts.list} value={known.mode} onchange={onmode} items={["all", "talking", "hidden"].map((id) => ({ id, text: texts[`list_${id}`] }))} />
  </div>
  <button class="wish" type="button" role="switch" aria-checked={known.clicks} onclick={onclicks}>
    <span>{texts.clicks}</span>
    <span class="toggle" class:on={known.clicks}></span>
  </button>
  <div class="ends">
    <button class="r-pill back wide" type="button" onclick={onback}>{texts.back}</button>
  </div>
</div>
