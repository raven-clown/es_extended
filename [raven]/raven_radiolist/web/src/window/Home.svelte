<script>
  import Count from "./Count.svelte";
  import Icon from "./Icon.svelte";
  import Room from "./Room.svelte";
  import { comes, glide, goes } from "./motion.js";
  import { sorted } from "./state.js";
  import { fill } from "../dom.js";

  let { state: known, setup, onpage, onfold, onjoin, onedit } = $props();

  const texts = $derived(setup.texts);
  const features = $derived(setup.window.features);
  let search = $state("");
  let box = $state(null);
  let down = $state(false);
  const rooms = $derived(sorted(known.rooms, known.own, search));
  const fixed = $derived(sorted(known.fixed, [], search));
  const wanted = $derived(search.trim() !== "");

  // Only a wait that is long enough to see gets the grey rows
  let late = $state(false);
  $effect(() => {
    if (known.ready || !known.open) {
      late = false;
      return;
    }
    const timer = setTimeout(() => (late = true), 220);
    return () => clearTimeout(timer);
  });

  export function reset() {
    search = "";
    if (box) box.scrollTop = 0;
  }
</script>

<div class="doors">
  {#if features.create}
    <button class="door r-card" type="button" onclick={() => onpage("create")}>
      <span class="r-disc hole" style:--size={34}><Icon name="plus" size={18} /></span>
      <span class="both"><b>{texts.create}</b><i>{texts.create_about}</i></span>
    </button>
  {/if}
  <button class="door right r-card" type="button" onclick={() => onpage("join")}>
    <span class="both"><b>{texts.enter}</b><i>{texts.enter_about}</i></span>
    <span class="r-disc" style:--size={34}><Icon name="wave" size={18} /></span>
  </button>
</div>

{#if features.search}
  <label class="entry search">
    <Icon name="search" size={17} />
    <input type="text" bind:value={search} placeholder={texts.search} spellcheck="false" autocomplete="off" maxlength="40" />
    {#if wanted}
      <button class="small plain" type="button" aria-label={texts.back} in:goes out:goes onclick={() => (search = "")}><Icon name="x" size={15} /></button>
    {/if}
  </label>
{/if}

<div class="scroll" class:down bind:this={box} onscroll={() => (down = box.scrollTop > 4)}>
  {#if !known.ready}
    {#if late}
      <div class="waiting" in:goes>{#each Array(5) as _, i (i)}<span class="r-card"></span>{/each}</div>
    {/if}
  {:else}
    {#if fixed.length}
      <h3>{texts.fixed}</h3>
      {#each fixed as room (room.channel)}
        <div class="berth" animate:glide in:comes out:goes>
          <Room {room} fixed title={fill(texts.channel, room.text)} state={known} {setup} onfold={() => onfold(room)} onjoin={() => onjoin(room, true)} />
        </div>
      {/each}
    {/if}
    <h3>{texts.rooms}<span><Count value={wanted ? rooms.length : known.rooms.length} /></span></h3>
    {#each rooms as room (room.key)}
      <div class="berth" animate:glide in:comes out:goes>
        <Room {room} own={features.settings && known.own.includes(room.channel)} title={fill(texts.mhz, room.text)} state={known} {setup} onfold={() => onfold(room)} onjoin={() => onjoin(room)} onedit={() => onedit(room)} />
      </div>
    {/each}
    {#if !rooms.length}
      <div class="none" in:comes>
        <span class="r-disc hole" style:--size={46}><Icon name={wanted ? "search" : "wave"} size={22} /></span>
        <b>{wanted ? texts.rooms_nothing : texts.rooms_none}</b>
        {#if !wanted}<i>{texts.rooms_none_about}</i>{/if}
      </div>
    {/if}
  {/if}
</div>
