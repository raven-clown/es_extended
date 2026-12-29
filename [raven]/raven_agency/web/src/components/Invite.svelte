<script>
  import { fill } from "../lib/format.js";
  import { dissolve, rise } from "../lib/motion.js";

  // The card of who is asked to join. The game goes on, so it only has keys
  let { config, invite } = $props();

  const L = $derived(config.locale);
</script>

<aside style="{config.side === 'left' ? 'left' : 'right'}:calc(28 * var(--u));top:{config.top}%">
  {#if invite}
    <div class="frame r-cap" in:rise out:dissolve={{ duration: 150 }}>
      <div class="card">
        <b>{fill(L.invite_title, { agency: invite.agency })}</b>
        <p>{invite.by ? fill(L.invite_by, { name: invite.by, rank: invite.rank }) : fill(L.invite_rank, { rank: invite.rank })}</p>
        <div><kbd>{invite.yes}</kbd><span>{L.accept}</span><kbd>{invite.no}</kbd><span>{L.decline}</span></div>
        <span class="r-bar"><i style="animation-duration:{invite.seconds}s"></i></span>
      </div>
    </div>
  {/if}
</aside>

<style>
  aside {
    position: absolute;
  }
  /* The game shows through, it stands there while the player goes on */
  .frame {
    position: relative;
    width: calc(460 * var(--u));
    border-radius: calc(20 * var(--u));
    background: radial-gradient(calc(300 * var(--u)) calc(150 * var(--u)) at 6% 0, var(--wash), transparent 72%), rgba(8, 11, 18, 0.72);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--edge), 0 0 0 calc(3 * var(--u)) var(--frame-ring);
  }
  .card {
    padding: calc(20 * var(--u)) calc(24 * var(--u));
  }
  b,
  p {
    display: -webkit-box;
    -webkit-box-orient: vertical;
    -webkit-line-clamp: 2;
    margin: 0;
    overflow: hidden;
    overflow-wrap: anywhere;
  }
  b {
    font: 600 calc(20 * var(--u)) / 1.5 var(--font-head);
  }
  p {
    font-size: calc(16 * var(--u));
    line-height: 1.6;
    color: var(--text-2);
  }
  .card div {
    display: flex;
    align-items: center;
    gap: calc(9 * var(--u));
    margin-top: calc(14 * var(--u));
    font-size: calc(16 * var(--u));
  }
  .r-bar {
    display: block;
    height: calc(7 * var(--u));
    margin-top: calc(16 * var(--u));
    background: rgba(255, 255, 255, 0.14);
  }
  .card div span {
    margin-right: calc(18 * var(--u));
  }
  i {
    animation: drain linear both;
  }
  @keyframes drain {
    to {
      transform: translateX(-100%);
    }
  }
</style>
