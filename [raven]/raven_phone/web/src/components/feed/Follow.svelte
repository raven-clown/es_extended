<script>
  import Icon from "../Icon.svelte";
  import { feed, follow } from "../../lib/feed.svelte.js";
  import { t } from "../../lib/phone.svelte.js";

  // back: this person follows the player already
  let { uid, back = false, small = false, onchange = null } = $props();
  const on = $derived(!!feed.follows[uid]);
  const asked = $derived(!on && !!feed.asked[uid]);
  let busy = $state(false);
  async function turn(e) {
    e.stopPropagation();
    if (busy) return;
    busy = true;
    const next = !on && !asked;
    const was = on;
    if ((await follow(uid, next)) && !!feed.follows[uid] !== was) onchange?.(next);
    busy = false;
  }
</script>

<button class="btn press" class:main={!on && !asked} class:small onclick={turn} disabled={busy} aria-pressed={on} aria-label={t(asked ? "feed_asked" : on ? "feed_unfollow" : back ? "feed_follow_back" : "feed_follow")}>
  {#if !small}<Icon name={asked ? "clock" : on ? "check" : "plus"} size={20} width={2.2} />{/if}<span class="cut">{t(asked ? "feed_asked" : on ? "feed_follows" : back ? "feed_follow_back" : "feed_follow")}</span>
</button>

<style>
  .btn {
    min-width: 0;
    padding: 0 14px;
    font-size: calc(15.5px * var(--t));
  }
  .btn:not(.main) {
    background: var(--card);
    box-shadow: var(--card-hi);
  }
  .btn.small {
    flex: none;
    height: 38px;
    min-height: 0;
    padding: 0 15px;
    border-radius: 13px;
    font-size: calc(14px * var(--t));
  }
  .btn.small:not(.main) {
    background: var(--card2);
    box-shadow: none;
  }
</style>
