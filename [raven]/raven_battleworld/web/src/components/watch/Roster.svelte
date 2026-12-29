<script>
  import Arm from "../Arm.svelte";
  import BuffRing from "../hud/BuffRing.svelte";

  // One side at its edge of the screen. Big sides stand in two columns
  let { people, shade, hands, picked, follow, right = false, L, onpick } = $props();

  const many = $derived(people.length > 9);
  // The panel for corrections stands below it
  const tight = $derived(people.length > 22);
</script>

<div class="roster" class:right class:many class:tight style="--tone:{shade.main}">
  {#each people as person (person.place)}
    {@const buff = Object.entries(person.buffs)[0]}
    {@const off = person.out || person.gone}
    <button type="button" class:off class:picked={picked === person.place} class:follow={follow === person.place} onclick={() => onpick(person.place)}>
      <span class="who">
        <span class="name"><b>{person.name}</b>{#if person.gone}<small>{L.table_gone}</small>{:else if buff && !person.out}<BuffRing buff={Number(buff[0])} data={buff[1]} size={tight ? 13 : many ? 15 : 17} />{/if}</span>
        <u class="plate" class:hide={off || person.armour <= 0}><s style="--part:{person.armour / 100}"></s></u>
        <u><s style="--part:{off ? 0 : person.health / 100}"></s></u>
      </span>
      {#if !many}<Arm code={hands[person.place] ?? 0} width={52} height={24} />{/if}
    </button>
  {/each}
</div>

<style>
  .roster {
    position: absolute;
    left: calc(28 * 1vh / 10.8);
    top: calc(200 * 1vh / 10.8);
    display: grid;
    grid-auto-rows: calc(46 * var(--u));
    gap: calc(4 * var(--u));
    width: calc(270 * var(--u));
  }
  .right {
    left: auto;
    right: calc(28 * 1vh / 10.8);
  }
  .many {
    grid-template-columns: 1fr 1fr;
    grid-auto-rows: calc(38 * var(--u));
    width: calc(340 * var(--u));
  }
  .tight {
    grid-auto-rows: calc(28 * var(--u));
    gap: calc(3 * var(--u)) calc(4 * var(--u));
  }
  .right.many {
    direction: rtl;
  }
  button {
    display: flex;
    align-items: center;
    gap: calc(12 * var(--u));
    min-width: 0;
    padding: 0 calc(14 * var(--u));
    border: 0;
    border-radius: calc(14 * var(--u));
    background: rgba(8, 11, 18, 0.7);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.1);
    color: var(--text);
    text-align: left;
    cursor: pointer;
    transition: background-color var(--dur-fast) var(--ease), box-shadow var(--dur-fast) var(--ease), opacity 250ms var(--ease);
  }
  .many button {
    padding: 0 calc(10 * var(--u));
  }
  button:hover {
    background-color: rgba(28, 34, 50, 0.8);
  }
  .off {
    opacity: 0.5;
  }
  .picked {
    opacity: 1;
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) rgba(236, 238, 243, 0.85);
  }
  .follow {
    background-color: rgba(34, 44, 66, 0.86);
  }
  .right button {
    flex-direction: row-reverse;
    text-align: right;
    direction: ltr;
  }
  .who {
    flex: 1;
    display: grid;
    grid-template-columns: minmax(0, 1fr);
    gap: calc(2 * var(--u));
    min-width: 0;
  }
  .name {
    display: flex;
    align-items: center;
    gap: calc(8 * var(--u));
    height: calc(21 * var(--u));
  }
  .many .name {
    height: calc(18 * var(--u));
  }
  .tight .who {
    gap: calc(1 * var(--u));
  }
  .tight .name {
    height: calc(17 * var(--u));
  }
  .tight u {
    height: calc(3 * var(--u));
  }
  .tight .plate {
    height: calc(2 * var(--u));
  }
  .right .name {
    flex-direction: row-reverse;
  }
  b {
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font: 600 calc(15.5 * var(--u)) / 1.35 var(--font-head);
  }
  .many b {
    font-size: calc(14 * var(--u));
  }
  small {
    flex: none;
    font-size: calc(14 * var(--u));
    color: var(--text-2);
  }
  u {
    position: relative;
    height: calc(4 * var(--u));
    border-radius: 999px;
    background: rgba(255, 255, 255, 0.13);
    overflow: hidden;
  }
  .plate {
    height: calc(3 * var(--u));
    background: none;
  }
  .hide {
    opacity: 0;
  }
  s {
    position: absolute;
    inset: 0;
    border-radius: inherit;
    background: var(--tone);
    transform: translateX(calc((var(--part) - 1) * 100%));
    transition: transform 250ms var(--ease);
  }
  .right s {
    transform: translateX(calc((1 - var(--part)) * 100%));
  }
  .plate s {
    background: #dfe7f4;
  }
</style>
