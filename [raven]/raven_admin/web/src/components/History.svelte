<script>
  import { onMount } from "svelte";
  import Skel from "./Skel.svelte";
  import { call } from "../lib/nui.js";
  import { t, ago, date, errorText } from "../lib/i18n.js";

  let { license, onpick, say } = $props();

  let data = $state(null);
  let loading = $state(true);

  onMount(async () => {
    const res = await call("history", { license });
    loading = false;
    if (!res || !res.ok) return say(errorText(res?.error), true);
    data = res;
  });

  function why(l) {
    return t("linkShares", l.shared.map((k) => (k === "hwid" ? t("linkHwid", l.hwid) : k)).join(", "));
  }
</script>

<Skel ready={!loading} count={4} height={54} scroll={false}>
{#if data}
  <div class="cols2">
    <div>
      <div class="sec"><span class="cap">{t("linked")}</span><span class="rule"></span></div>
      {#if data.links.length === 0}
        <p class="hint">{t("noLinks")}</p>
      {:else}
        <div class="rows">
          {#each data.links as l (l.license)}
            <button class="rec link" onclick={() => onpick(l.license)}>
              <span class="top">
                <span class="n">{l.name ?? l.license}</span>
                {#if l.online}<span class="pill ok">{l.online}</span>{/if}
                {#if l.banned}<span class="pill dead">{t("banned")}</span>{/if}
                <span class="when">{ago(l.last)}</span>
              </span>
              <span class="meta">{why(l)}</span>
            </button>
          {/each}
        </div>
      {/if}
    </div>
    <div>
      <div class="sec"><span class="cap">{t("pastNames")}</span><span class="rule"></span></div>
      {#if data.names.name.length === 0}
        <p class="hint">{t("noNames")}</p>
      {:else}
        <div class="rows">
          {#each data.names.name as n (n.name)}
            <div class="rec"><span class="top"><span class="n">{n.name}</span><span class="when">{date(n.first)} - {ago(n.last)}</span></span></div>
          {/each}
        </div>
      {/if}
      <div class="sec" style="margin-top: calc(14 * var(--u))"><span class="cap">{t("pastChars")}</span><span class="rule"></span></div>
      {#if data.names.char.length === 0}
        <p class="hint">{t("noNames")}</p>
      {:else}
        <div class="rows">
          {#each data.names.char as n (n.name)}
            <div class="rec"><span class="top"><span class="n">{n.name}</span><span class="when">{date(n.first)} - {ago(n.last)}</span></span></div>
          {/each}
        </div>
      {/if}
    </div>
  </div>
{/if}
</Skel>

<style>
  .link {
    text-align: left;
    cursor: pointer;
    transition: background var(--dur) var(--ease);
  }

  .link:hover {
    background: var(--surface-3);
  }

  .n {
    font-size: calc(12 * var(--u));
    font-weight: 600;
    color: #fff;
  }
</style>
