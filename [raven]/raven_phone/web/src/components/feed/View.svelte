<script>
  import Icon from "../Icon.svelte";
  import { awake } from "../../lib/awake.js";
  import { drag } from "../../lib/drag.js";
  import { pop } from "../../lib/motion.js";
  import { darkens, pictureUrl, t } from "../../lib/phone.svelte.js";

  let { pictures, start = 0, onclose } = $props();
  let at = $state(start);
  let shift = $state(0);
  let node = $state();
  const turn = (by) => (at = Math.min(pictures.length - 1, Math.max(0, at + by)));
  function key(e) {
    if (!awake(node)) return;
    if (e.key === "ArrowRight") turn(1);
    else if (e.key === "ArrowLeft") turn(-1);
    else if (e.key === "Escape") {
      e.stopPropagation();
      onclose();
    }
  }
</script>

<svelte:window onkeydowncapture={key} />
<div class="view" bind:this={node} use:darkens={"feed"} transition:pop={{}} use:drag={{ start: (e) => !e.target.closest("button"), move: (by) => (shift = by.x), end: (by) => { shift = 0; if (Math.abs(by.x) > 70) turn(by.x < 0 ? 1 : -1); else if (by.y > 120) onclose(); } }}>
  {#key at}<img src={pictureUrl(pictures[at].name)} alt="" style:transform="translateX({shift}px)" />{/key}
  <button class="rnd gd press" onclick={onclose} aria-label={t("back")}><Icon name="back" size={26} width={2} /></button>
  {#if pictures.length > 1}<p aria-hidden="true">{#each pictures as p, i (p.name)}<i class:on={i === at}></i>{/each}</p>{/if}
</div>

<style>
  .view {
    position: absolute;
    inset: 0;
    z-index: 9;
    display: grid;
    background: #000;
  }
  img {
    width: 100%;
    height: 100%;
    min-height: 0;
    object-fit: contain;
    animation: in var(--dur) var(--ease);
  }
  @keyframes in {
    from {
      opacity: 0;
    }
  }
  button {
    position: absolute;
    left: 16px;
    top: 60px;
    width: 46px;
    height: 46px;
  }
  p {
    position: absolute;
    left: 0;
    right: 0;
    bottom: 40px;
    display: flex;
    justify-content: center;
    gap: 7px;
  }
  i {
    width: 7px;
    height: 7px;
    border-radius: 50%;
    background: rgba(255, 255, 255, 0.4);
    transition: background-color var(--dur) var(--ease);
  }
  i.on {
    background: #fff;
  }
</style>
