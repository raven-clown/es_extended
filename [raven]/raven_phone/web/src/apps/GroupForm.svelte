<script>
  import Avatar from "../components/Avatar.svelte";
  import Page from "../components/Page.svelte";
  import PickPicture from "../components/PickPicture.svelte";
  import { faceOf, nameOf } from "../lib/people.svelte.js";
  import { phone, request, t } from "../lib/phone.svelte.js";

  // A new group out of guests, or room with another name or picture
  let { guests = [], room = null, onback, ondone } = $props();
  let name = $state(room?.name || "");
  let picture = $state(room?.picture || null);
  let picking = $state(false);
  let busy = $state(false);

  async function save() {
    if (busy) return;
    busy = true;
    const got = room ? await request("chat", "look", room.id, name, picture) : await request("chat", "group", name, picture, guests.map((g) => g.number));
    busy = false;
    if (got) ondone(got);
  }
</script>

<Page title={t(room ? "group_edit" : "group_new")} {onback}>
  {#snippet foot()}<button class="btn main press" style="width:100%" onclick={save} disabled={busy || !name.trim()}>{t(room ? "save" : "group_make")}</button>{/snippet}
  <button class="face press" onclick={() => (picking = true)}><Avatar {name} {picture} size={120} icon="people" />{t("contact_photo")}</button>
  <div class="group"><label class="field"><span>{t("group_title")}</span><input bind:value={name} maxlength={phone.cfg.messages.groupName} /></label></div>
  {#if guests.length}
    <p class="lead">{t("group_people", guests.length + 1)}</p>
    <div class="guests">{#each guests as g (g.number)}<span><Avatar name={nameOf(g.number, g.name)} picture={faceOf(g.number, g.picture)} size={58} /><small class="cut">{nameOf(g.number, g.name)}</small></span>{/each}</div>
  {/if}
</Page>
{#if picking}<PickPicture fit="face" none={!!picture} onclose={() => (picking = false)} onpick={(v) => (picture = v)} />{/if}

<style>
  .face {
    display: grid;
    justify-items: center;
    gap: 10px;
    width: 100%;
    padding: 8px 20px 24px;
    color: var(--link);
    font-weight: 500;
  }
  .guests {
    display: grid;
    grid-template-columns: repeat(5, 1fr);
    gap: 14px 6px;
  }
  .guests span {
    display: grid;
    justify-items: center;
    gap: 5px;
    min-width: 0;
  }
  small {
    max-width: 100%;
    font-size: 12.5px;
  }
</style>
