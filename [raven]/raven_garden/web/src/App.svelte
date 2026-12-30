<script>
  import Plate from "./components/Plate.svelte";
  import { garden, over } from "./lib/garden.svelte.js";
</script>

{#if garden.setup}
  {#each garden.items as item (item.key)}
    <div
      class={["spot", { away: item.x < 0 }]}
      style="transform:translate({item.x * 100}vw, {item.y * 100}vh)"
      onanimationend={(event) => item.leaving && event.target.classList.contains("whole") && over(item.key)}
    >
      <div class="foot"><Plate plate={item.plate} setup={garden.setup} leaving={item.leaving} swap={item.swap} /></div>
    </div>
  {/each}
{/if}

<style>
  .spot {
    position: absolute;
    left: 0;
    top: 0;
    pointer-events: none;
  }
  .spot.away {
    visibility: hidden;
  }
  /* The place in the world is under the middle of the plate */
  .foot {
    position: absolute;
    left: 0;
    bottom: 0;
    width: max-content;
    transform: translateX(-50%);
  }
</style>
