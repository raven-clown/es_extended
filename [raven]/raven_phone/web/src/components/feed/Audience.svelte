<script>
  import { onMount } from "svelte";
  import Icon from "../Icon.svelte";
  import { feed, loadMe } from "../../lib/feed.svelte.js";
  import { can, t } from "../../lib/phone.svelte.js";
  import { audienceIcon, audienceName, audiences, reaches } from "./audience.js";

  // The button that says who a post or a story is for
  let { value, onclick, glass = false } = $props();
  onMount(() => feed.me.private === null && can("feedPrivate") && loadMe());
  const shown = $derived(reaches(value));
  const several = $derived(audiences().length > 1);
</script>

<button class="aud press" class:gd={glass} {onclick} disabled={!several} aria-label={t("feed_who")}>
  <Icon name={audienceIcon(shown)} size={18} width={2} /><span class="cut">{t(audienceName(shown))}</span>{#if several}<i><Icon name="next1" size={14} width={2.4} /></i>{/if}
</button>

<style>
  .aud {
    display: inline-flex;
    align-items: center;
    gap: 7px;
    min-width: 0;
    height: 34px;
    padding: 0 12px 0 10px;
    border-radius: 12px;
    font-size: calc(14px * var(--t));
    font-weight: 500;
    color: var(--link);
    background: var(--card);
    box-shadow: var(--card-hi);
  }
  .aud:disabled {
    opacity: 1;
  }
  .aud.gd {
    height: 52px;
    padding: 0 18px 0 15px;
    border-radius: 26px;
    font-size: calc(15.5px * var(--t));
    color: #fff;
    background: rgba(22, 24, 32, 0.62);
  }
  i {
    display: grid;
    transform: rotate(90deg);
  }
</style>
