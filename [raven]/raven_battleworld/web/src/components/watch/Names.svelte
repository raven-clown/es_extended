<script>
  import BuffRing from "../hud/BuffRing.svelte";

  // Where a name is comes from the game about thirty times a second, only the place on the screen changes
  let { match, tones, names, picked, onpick } = $props();
</script>

<div class="names">
  {#each names as one (one.place)}
    {@const person = match.people[one.place]}
    {#if person}
      {@const buff = Object.entries(person.buffs)[0]}
      <button type="button" class:out={person.out} class:picked={picked === one.place} style="transform:translate({one.x}vw,{one.y}vh) translate(-50%,-100%) scale({one.size});--tone:{tones[person.side].main}" onclick={() => onpick(one.place)}>
        <b>{person.name}</b>
        {#if !person.out}
          <span>
            <u class="plate" class:hide={person.armour <= 0}><s style="--part:{person.armour / 100}"></s></u>
            <u><s style="--part:{person.health / 100}"></s></u>
            {#if buff}<i><BuffRing buff={Number(buff[0])} data={buff[1]} size={18} /></i>{/if}
          </span>
        {/if}
      </button>
    {/if}
  {/each}
</div>

<style>
  .names {
    position: absolute;
    inset: 0;
    overflow: hidden;
  }
  button {
    position: absolute;
    left: 0;
    top: 0;
    display: grid;
    justify-items: center;
    gap: calc(2 * var(--u));
    padding: calc(5 * var(--u)) calc(8 * var(--u));
    border: 0;
    background: none;
    color: var(--text);
    cursor: pointer;
    transform-origin: 50% 100%;
    will-change: transform;
  }
  b {
    max-width: calc(220 * var(--u));
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font: 600 calc(16 * var(--u)) / 1.4 var(--font-head);
    text-shadow: 0 0 calc(3 * var(--u)) #000, 0 1px 2px #000;
  }
  .out b {
    color: #a4abba;
  }
  .picked b {
    text-decoration: underline;
    text-decoration-color: var(--tone);
    text-decoration-thickness: calc(2 * var(--u));
    text-underline-offset: calc(4 * var(--u));
  }
  span {
    position: relative;
    display: grid;
    gap: calc(2 * var(--u));
    width: calc(84 * var(--u));
  }
  u {
    position: relative;
    height: calc(5 * var(--u));
    border-radius: 999px;
    background: rgba(6, 8, 14, 0.82);
    overflow: hidden;
  }
  .plate {
    height: calc(4 * var(--u));
  }
  .hide {
    opacity: 0;
  }
  s {
    position: absolute;
    inset: 0;
    background: var(--tone);
    border-radius: inherit;
    transform: translateX(calc((var(--part) - 1) * 100%));
    transition: transform 250ms var(--ease);
  }
  .plate s {
    background: #dfe7f4;
  }
  i {
    position: absolute;
    left: calc(100% + 6 * var(--u));
    top: 50%;
    transform: translateY(-50%);
  }
</style>
