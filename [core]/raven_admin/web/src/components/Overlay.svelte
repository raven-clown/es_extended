<script>
  import Icon from "./Icon.svelte";
  import { t } from "../lib/i18n.js";
  import { live as shared } from "../lib/state.svelte.js";

  let { banner, onbannerdone } = $props();

  let leaving = $state(false);
  let timer;
  let after;

  $effect(() => {
    if (!banner) return;
    leaving = false;
    clearTimeout(timer);
    clearTimeout(after);
    timer = setTimeout(() => {
      leaving = true;
      after = setTimeout(onbannerdone, 240);
    }, banner.seconds * 1000);
    return () => {
      clearTimeout(timer);
      clearTimeout(after);
    };
  });
</script>

{#if shared.tools.length || shared.spectating}
  <div class="hud">
    {#if shared.spectating}
      <div><i></i>{t("hud_watch", `#${shared.spectating}`)}<small>{t("hud_watchKey")}</small></div>
    {/if}
    {#each shared.tools as tool (tool)}
      <div><i></i>{t(`hud_${tool}`)}{#if tool === "noclip"}<small>{t("speed", shared.speed)}</small>{/if}</div>
    {/each}
  </div>
{/if}

{#if banner}
  {#key banner.id}
    <div class="announce" class:out={leaving}>
      <span class="glyph"><Icon name="megaphone" size={18} /></span>
      <div style="min-width: 0">
        <div class="t">{t("announceFrom")} <span>{banner.by}</span></div>
        <div class="m">{banner.text}</div>
      </div>
      <i class="timer" style="animation-duration: {banner.seconds}s"></i>
    </div>
  {/key}
{/if}
