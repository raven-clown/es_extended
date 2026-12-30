<script>
  import Count from "./Count.svelte";
  import Icon from "./Icon.svelte";
  import Person from "./Person.svelte";
  import { comes, glide, goes } from "./motion.js";
  import { people, rows } from "./state.js";
  import { fill } from "../dom.js";

  let { room, title, fixed = false, own = false, state: known, setup, onfold, onjoin, onedit } = $props();

  const texts = $derived(setup.texts);
  const features = $derived(setup.window.features);
  const here = $derived(known.here.channel === room.channel);
  const folded = $derived(known.at !== room.channel);
  const shown = $derived(!folded && known.people ? people(known.people, known.me.id) : null);
  const places = $derived(folded ? 0 : rows(known, room.count));

  // What was in it stays while it folds, so nothing goes blank on the way
  let kept = $state([]);
  let drawn = $state(false);
  $effect(() => {
    if (!folded) {
      drawn = true;
      kept = shown ?? [];
    }
  });
  const list = $derived(folded ? kept : (shown ?? []));
</script>

<div class="room" class:open={!folded}>
  <div class="line r-card" class:on={here}>
    <button class="fold" type="button" disabled={!features.people} aria-expanded={!folded} aria-label={features.people ? `${title}, ${texts.fold}` : title} onclick={onfold}>
      <span class="mark"><Icon name={room.job ? "lock" : room.password ? "key" : fixed ? "radio" : "wave"} size={18} /></span>
      <span class="title">{title}</span>
      {#if room.label}<span class="note">{room.label}</span>{/if}
      <span class="folks"><Icon name="people" size={17} /><Count value={room.count} /></span>
    </button>
    {#if own}
      <button class="small" type="button" aria-label={texts.settings} onclick={onedit}><Icon name="gear" size={16} /></button>
    {/if}
    {#if !here}
      <button class="small go" type="button" aria-label={`${texts.enter} ${title}`} onclick={onjoin}><Icon name="enter" size={16} /></button>
    {/if}
    {#if features.people}
      <button class="small arrow" type="button" tabindex="-1" aria-hidden="true" onclick={onfold}><Icon name="down" size={16} /></button>
    {/if}
  </div>
  <div class="inside" style:--places={places} ontransitionend={(event) => event.target === event.currentTarget && folded && (drawn = false)}>
    {#if drawn}
      <div class="folk">
        {#if !folded && !known.people}
          {#each Array(places) as _, i (i)}<div class="soul ghost" out:goes><span class="face" style:--size={26}></span><span class="line-ghost" style:width="{44 + ((i * 17) % 30)}%"></span></div>{/each}
        {:else if list.length === 0}
          <p class="nobody" in:goes>{texts.folded_empty}</p>
        {:else}
          {#each list as person (person.id)}
            <div class="slot" animate:glide in:comes out:goes>
              <Person {person} {texts} own={person.id === known.me.id} talking={features.talking && known.talking.includes(person.id)} />
            </div>
          {/each}
        {/if}
      </div>
    {/if}
  </div>
</div>
