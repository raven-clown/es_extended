<script>
  import BuffRing from "./BuffRing.svelte";

  // One person: picture, health, armour and the first buff. small is only a bar standing up
  let { person, me = false, small = false, mirror = false, plain = false } = $props();

  const buff = $derived(Object.entries(person.buffs)[0]);
  const HAIR = [
    "M13 17c0-9 5-12 10-12s10 3 10 12c-1-4-4-6-10-6s-9 2-10 6z",
    "M12 20c-1-11 5-15 11-15s12 4 11 15c0 4 1 7 2 9h-4c1-9-1-15-9-15s-10 6-9 15h-4c1-2 2-5 2-9z",
    "M13 16c1-8 6-11 11-11 4 0 8 2 9 8-6 1-14 0-20 3z",
    "M14 13c2-5 5-7 9-7s7 2 9 7c-5-2-13-2-18 0z",
    "M12 15c0-3 1-4 3-5 1-4 4-5 8-5s7 1 8 5c2 1 3 2 3 5l-3 1c-4-3-12-3-16 0z",
  ];
  let broken = $state(null);
</script>

<span class="slot" class:me class:small class:mirror class:out={person.out}>
  {#if !small}
    <em>
      {#if person.face && person.face !== broken}
        <img src={person.face} alt="" onerror={() => (broken = person.face)} />
      {:else}
        <svg viewBox="0 0 46 46" aria-hidden="true">
          <path d="M4 46c1-10 7-13 14-14v-4h10v4c7 1 13 4 14 14z" fill="#46516a" /><path d="M18 30h10v5c-3 2-7 2-10 0z" fill="#5f6c86" />
          <path d="M14.500 17c0-6 3.500-9 8.500-9s8.500 3 8.500 9-3 13-8.500 13-8.500-7-8.500-13z" fill="#8c99b2" /><path d={HAIR[person.place % 5]} fill="#2c3548" />
        </svg>
      {/if}
    </em>
  {/if}
  <u class="health"><s style="--part:{person.out ? 0 : person.health / 100}"></s></u>
  <u class="armour" class:none={person.out || person.armour <= 0}><s style="--part:{person.armour / 100}"></s></u>
  {#if buff && !person.out && !small && !plain}{#key buff[0]}<span class="buffs"><BuffRing buff={Number(buff[0])} data={buff[1]} size={20} /></span>{/key}{/if}
  <svg class="cross" viewBox="0 0 14 14" aria-hidden="true"><path d="M2 2l10 10M12 2L2 12" /></svg>
  {#if person.out && !plain}<i></i>{/if}
</span>

<style>
  .slot {
    position: relative;
    display: block;
    flex: none;
    width: calc(var(--w, 50) * var(--u));
    height: calc(var(--h, 56) * var(--u));
    border-radius: calc(8 * var(--u));
    background: linear-gradient(180deg, rgba(255, 255, 255, 0.1), rgba(255, 255, 255, 0.035));
    box-shadow: inset 0 0 0 1px rgba(255, 255, 255, 0.07);
    overflow: hidden;
  }
  em {
    position: absolute;
    inset: calc(4 * var(--u)) 0 calc(12 * var(--u));
    transition: opacity 250ms var(--ease);
  }
  em svg,
  em img {
    display: block;
    width: 100%;
    height: 100%;
    object-fit: contain;
    object-position: 50% 100%;
  }
  .out em {
    opacity: 0.26;
    filter: grayscale(1);
  }
  u {
    position: absolute;
    left: calc(5 * var(--u));
    right: calc(5 * var(--u));
    bottom: calc(5 * var(--u));
    height: calc(4 * var(--u));
    border-radius: calc(2 * var(--u));
    background: rgba(255, 255, 255, 0.13);
    overflow: hidden;
  }
  s {
    position: absolute;
    inset: 0;
    border-radius: inherit;
    background: var(--tone);
    transform: scaleX(var(--part));
    transform-origin: 0 50%;
    transition: transform 250ms var(--ease);
  }
  .mirror s {
    transform-origin: 100% 50%;
  }
  .armour {
    bottom: calc(11 * var(--u));
    height: calc(3 * var(--u));
    transition: opacity 250ms var(--ease);
  }
  .armour s {
    background: #dfe7f4;
  }
  .none {
    opacity: 0;
  }
  .buffs {
    position: absolute;
    right: calc(2 * var(--u));
    top: calc(2 * var(--u));
  }
  .me {
    box-shadow: inset 0 0 0 calc(2 * var(--u)) #eceef3;
  }
  .cross {
    position: absolute;
    left: 50%;
    top: 44%;
    width: calc(18 * var(--u));
    height: calc(18 * var(--u));
    margin: calc(-9 * var(--u));
    fill: none;
    stroke: #ff5d5d;
    stroke-width: 2.2;
    stroke-linecap: round;
    opacity: 0;
    transition: opacity 250ms var(--ease);
  }
  .out .cross {
    opacity: 1;
  }
  i {
    position: absolute;
    inset: 0;
    background: #fff;
    opacity: 0;
    animation: flash 320ms ease-out both;
  }
  @keyframes flash {
    from {
      opacity: 0.9;
    }
    to {
      opacity: 0;
    }
  }
  .small {
    width: calc(var(--w, 14) * var(--u));
    height: calc(var(--h, 46) * var(--u));
    border-radius: calc(4 * var(--u));
  }
  .small u {
    left: calc(3 * var(--u));
    right: calc(3 * var(--u));
    top: calc(3 * var(--u));
    bottom: calc(3 * var(--u));
    height: auto;
    border-radius: calc(3 * var(--u));
    background: rgba(255, 255, 255, 0.1);
  }
  .small s {
    transform: scaleY(var(--part));
    transform-origin: 50% 100%;
  }
  .small .armour {
    left: auto;
    right: calc(2 * var(--u));
    width: calc(3 * var(--u));
    background: rgba(8, 12, 20, 0.6);
  }
  .small .cross {
    top: 50%;
    width: calc(9 * var(--u));
    height: calc(9 * var(--u));
    margin: calc(-4.5 * var(--u));
  }
</style>
