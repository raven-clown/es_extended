<script>
  import Avatar from "../Avatar.svelte";
  import { fade } from "../../lib/motion.js";
  import { SIZE, dots, encode } from "../../lib/qr.js";

  // text is null while the server makes one
  let { text, name = "", picture = null, icon = "user" } = $props();
  const spots = $derived(text ? dots(encode(text)) : []);
  const EYES = [[0, 0], [SIZE - 7, 0], [0, SIZE - 7]];
</script>

<div class="code">
  <svg viewBox="0 0 {SIZE} {SIZE}" aria-hidden="true">
    {#each EYES as [x, y] (`${x}:${y}`)}
      <rect x={x + 0.5} y={y + 0.5} width="6" height="6" rx="2" fill="none" stroke="currentColor" />
      <rect x={x + 2} y={y + 2} width="3" height="3" rx="1.05" fill="#0a94ee" />
    {/each}
    {#key text}<g in:fade={{}}>{#each spots as [x, y] (x * SIZE + y)}<circle cx={x + 0.5} cy={y + 0.5} r="0.43" />{/each}</g>{/key}
  </svg>
  <i><Avatar {name} {picture} {icon} size={50} /></i>
</div>

<style>
  .code {
    position: relative;
    width: 268px;
    padding: 19px;
    margin: 0 auto;
    border-radius: 30px;
    color: #121823;
    background: linear-gradient(#fff, #eef2f7);
    box-shadow: inset 0 1px 0 #fff, 0 20px 34px -20px rgba(0, 0, 0, 0.6), 0 0 0 1px rgba(16, 26, 44, 0.06);
  }
  svg {
    display: block;
    width: 230px;
    height: 230px;
    fill: currentColor;
  }
  i {
    position: absolute;
    left: 50%;
    top: 50%;
    margin: -25px;
  }
</style>
