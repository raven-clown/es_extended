<script>
  import Avatar from "../components/Avatar.svelte";
  import Icon from "../components/Icon.svelte";
  import Page from "../components/Page.svelte";
  import PickPicture from "../components/PickPicture.svelte";
  import { ask } from "../lib/nui.js";
  import { complain, number, phone, pictureUrl, say, t } from "../lib/phone.svelte.js";

  let { onback } = $props();
  let name = $state(phone.me.name);
  let about = $state(phone.me.about);
  let picture = $state(phone.me.picture);
  let picking = $state(false);
  let busy = $state(false);
  const hours = phone.cfg.nameHours;
  const until = $derived(phone.me.named ? (phone.me.named + hours * 3600) * 1000 : 0);
  const waits = $derived(until > phone.now);
  const at = $derived(new Date(until).toLocaleString(t("date_locale"), { weekday: "short", hour: "2-digit", minute: "2-digit" }));
  const changed = $derived(name.trim() !== phone.me.name || about.trim() !== phone.me.about || picture !== phone.me.picture);

  async function save() {
    busy = true;
    const { value, why } = await ask("self", "profile", name, about, picture);
    busy = false;
    if (why) return complain(why, why === "name_wait" ? at : phone.cfg.limits.profileName);
    Object.assign(phone.me, { name: name.trim(), about: about.trim(), picture, named: value || null });
    say(t("profile_saved"));
    onback();
  }
</script>

<Page title={t("profile")} {onback}>
  {#snippet foot()}<button class="btn main press" style="width:100%" onclick={save} disabled={busy || !changed || !name.trim()}>{t("save")}</button>{/snippet}
  <button class="card press" onclick={() => (picking = true)}>
    {#if picture}<img src={pictureUrl(picture)} alt="" />{:else}<Avatar {name} size={150} />{/if}
    <span class="shade"><b class="cut">{name || " "}</b>{number(phone.me.number)}</span>
    <i class="rnd gd"><Icon name="photo" size={24} /></i>
  </button>
  <p class="hint">{t("profile_text")}</p>
  <div class="group" style="margin-top:18px">
    <label class="field"><span>{t("field_name")}</span><input bind:value={name} maxlength={phone.cfg.limits.profileName} disabled={waits} /></label>
    <label class="field"><span>{t("field_about")}</span><textarea bind:value={about} rows="3" maxlength={phone.cfg.limits.profileAbout}></textarea></label>
  </div>
  {#if hours > 0}<p class="hint">{waits ? t("name_wait", at) : t("profile_name_text", hours)}</p>{/if}
</Page>
{#if picking}<PickPicture fit="face" none={!!picture} onclose={() => (picking = false)} onpick={(v) => (picture = v)} />{/if}

<style>
  .card {
    position: relative;
    display: grid;
    place-items: center;
    width: 100%;
    height: 330px;
    border-radius: 30px;
    overflow: hidden;
    color: #fff;
    background: linear-gradient(160deg, #3c4858, #191e27);
    box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.2), 0 20px 34px -22px rgba(0, 0, 0, 0.7);
  }
  img {
    position: absolute;
    inset: 0;
    width: 100%;
    height: 100%;
    object-fit: cover;
  }
  .shade {
    position: absolute;
    left: 0;
    right: 0;
    bottom: 0;
    padding: 60px 78px 20px 24px;
    background: linear-gradient(transparent, rgba(6, 8, 13, 0.82));
  }
  b {
    display: block;
    font: 600 27px/1.35 var(--head);
  }
  i {
    position: absolute;
    right: 18px;
    bottom: 20px;
    width: 50px;
    height: 50px;
  }
  input:disabled {
    color: var(--tx2);
  }
</style>
