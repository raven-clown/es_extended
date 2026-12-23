<script>
  import { initial, toneOf } from "../lib/format.js";

  let { name = "", me = false, color = null, size = 30 } = $props();

  const TONES = ["#4aa8b8", "#c4578c", "#b98a3a", "#5f7fc4", "#8b6bc9", "#4a9b6e"];
</script>

<span class="face" style="--s:{size};--tone:{color ? color : me ? '#3d8fc0' : TONES[toneOf(name)]}">{initial(name)}</span>

<style>
  .face {
    flex-shrink: 0;
    width: calc(var(--s) * var(--u));
    height: calc(var(--s) * var(--u));
    display: grid;
    place-items: center;
    border-radius: 50%;
    background: linear-gradient(160deg, rgba(255, 255, 255, 0.22), rgba(255, 255, 255, 0) 60%), var(--tone);
    box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.25);
    font-family: var(--font-head);
    font-size: calc(var(--s) * 0.42 * var(--u));
    font-weight: 600;
    color: #fff;
  }
</style>
