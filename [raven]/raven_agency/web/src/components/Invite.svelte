<script>
  import { fill } from "../lib/format.js";
  import { dissolve, rise } from "../lib/motion.js";

  // The card of who is asked to join. The game goes on, so it only has keys
  let { config, invite } = $props();

  const L = $derived(config.locale);
</script>

<aside style="{config.side === 'left' ? 'left' : 'right'}:calc(28 * var(--u));top:{config.top}%">
  {#if invite}
    <div class="frame" in:rise out:dissolve={{ duration: 150 }}>
      <div class="card">
        <b>{fill(L.invite_title, { agency: invite.agency })}</b>
        <p>{invite.by ? fill(L.invite_by, { name: invite.by, rank: invite.rank }) : fill(L.invite_rank, { rank: invite.rank })}</p>
        <div><kbd>{invite.yes}</kbd><span>{L.accept}</span><kbd>{invite.no}</kbd><span>{L.decline}</span></div>
        <i style="animation-duration:{invite.seconds}s"></i>
      </div>
    </div>
  {/if}
</aside>

<style>
  aside {
    position: absolute;
  }
  .frame {
    width: calc(460 * var(--u));
    padding: calc(5 * var(--u));
    border-radius: calc(13 * var(--u));
    background: var(--frame);
    box-shadow: inset 0 0 0 1px var(--frame-ring), 0 calc(18 * var(--u)) calc(44 * var(--u)) calc(-18 * var(--u)) rgba(0, 0, 0, 0.7);
  }
  .card {
    position: relative;
    overflow: hidden;
    padding: calc(16 * var(--u)) calc(20 * var(--u)) calc(20 * var(--u));
    border-radius: calc(8 * var(--u));
    background: rgba(10, 12, 18, 0.82);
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
  .card div span {
    margin-right: calc(18 * var(--u));
  }
  i {
    position: absolute;
    left: 0;
    right: 0;
    bottom: 0;
    height: calc(3 * var(--u));
    background: var(--accent);
    transform-origin: left;
    animation: drain linear both;
  }
  @keyframes drain {
    to {
      transform: scaleX(0);
    }
  }
</style>
