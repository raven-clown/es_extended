<script>
  import { onMount } from "svelte";
  import Icon from "../Icon.svelte";
  import Row from "../Row.svelte";
  import Sheet from "../Sheet.svelte";
  import { ask } from "../../lib/nui.js";
  import { t } from "../../lib/phone.svelte.js";
  import { FOR_ALL, FOR_CLOSE } from "../../lib/post.js";
  import { audienceIcon, audienceName, audiences, reaches } from "./audience.js";

  let { value, onpick, onclose, onfriends } = $props();
  const list = audiences();
  let friends = $state(null);
  onMount(async () => {
    if (!list.includes(FOR_CLOSE)) return;
    const { value } = await ask("feed", "close");
    friends = Array.isArray(value) ? value.length : 0;
  });
  const about = (one) => (one === FOR_ALL ? t("feed_who_all") : one === FOR_CLOSE ? t("feed_who_close", friends ?? 0) : t("feed_who_followers"));
  function pick(one) {
    // Without anybody on the list nobody would see it
    if (one === FOR_CLOSE && friends === 0) return onfriends();
    onpick(one);
    onclose();
  }
</script>

<Sheet title={t("feed_who")} {onclose}>
  <div class="group">
    {#each list as one (one)}<Row icon={audienceIcon(one)} label={t(audienceName(one))} text={about(one)} check={reaches(value) === one} onclick={() => pick(one)} />{/each}
  </div>
  {#if list.includes(FOR_CLOSE)}<button class="btn press" onclick={onfriends}><Icon name="star" size={20} />{t("feed_who_change")}</button>{/if}
</Sheet>

<style>
  .btn {
    width: 100%;
    margin-top: 12px;
    background: var(--card);
    box-shadow: var(--card-hi);
  }
</style>
