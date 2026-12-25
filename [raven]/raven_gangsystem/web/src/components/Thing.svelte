<script>
  import CarArt from "./CarArt.svelte";
  import ItemArt from "./ItemArt.svelte";
  import { VEHICLE } from "../lib/logic.js";

  // The small picture of a thing somebody can win
  let { good } = $props();
</script>

<span class="thing">
  {#if good.kind === VEHICLE}<span class="car"><CarArt car={good} /></span>{:else}<ItemArt item={good.name} kind={good.kind} bare />{/if}
</span>

<style>
  .thing {
    display: grid;
    flex: none;
    place-items: center;
    width: 6.4rem;
    height: 4.4rem;
    border-radius: 0.6rem;
    background: linear-gradient(180deg, rgba(255, 255, 255, 0.09), rgba(255, 255, 255, 0.035));
    box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.07);
    --art: 4rem;
  }

  .car {
    display: block;
    width: 5.4rem;
    height: 3rem;
  }
</style>
