<script>
  import Icon from "../Icon.svelte";
  import { cover } from "../../lib/music.svelte.js";

  let { id = null, size = 54, round = 12, large = false, live = false } = $props();
  // 0: the asked size, 1: the small one, 2: there is none
  let less = $state(0);
  let shown = $state(null);
  $effect.pre(() => {
    if (id !== shown) [shown, less] = [id, large ? 0 : 1];
  });
  // Instead of a missing large one the site sends a tiny grey picture
  const loaded = (e) => less === 0 && e.currentTarget.naturalWidth <= 120 && (less = 1);
</script>

<i class="cov" style:width="{size}px" style:height="{size}px" style:border-radius="{round}px">
  {#if id && less < 2}<img src={cover(id, less === 0)} alt="" draggable="false" onload={loaded} onerror={() => (less += 1)} />{:else}<Icon name="music" size={size * 0.44} width={1.6} />{/if}
  {#if live}<span class="live"><b></b><b></b><b></b></span>{/if}
</i>

<style>
  .cov {
    position: relative;
    display: grid;
    place-items: center;
    flex: none;
    overflow: hidden;
    color: rgba(255, 255, 255, 0.75);
    background: linear-gradient(160deg, #3d4659, #1a1e29);
  }
  img {
    width: 100%;
    height: 100%;
    object-fit: cover;
  }
  .live {
    position: absolute;
    inset: 0;
    display: flex;
    align-items: center;
    justify-content: center;
    gap: 3px;
    background: rgba(6, 9, 16, 0.55);
  }
  .live b {
    width: 3.5px;
    height: 17px;
    border-radius: 2px;
    background: #fff;
    transform-origin: center;
    animation: live 900ms ease-in-out infinite alternate;
  }
  .live b:nth-child(2) {
    animation-delay: -400ms;
    animation-duration: 700ms;
  }
  .live b:nth-child(3) {
    animation-delay: -650ms;
  }
  @keyframes live {
    from {
      transform: scaleY(0.3);
    }
  }
</style>
