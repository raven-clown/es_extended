<script>
  import { app } from "../lib/store.svelte.js";
  import { fill, waitText } from "../lib/logic.js";

  // Kick, lead, leave and disband
  let { dialog } = $props();

  const t = $derived(app.t);
  const { kind, gang, member, prefix = "" } = dialog;
  let text = $state("");

  const days = (what) => app.config.wait?.[what] || 0;
  const values = { name: member?.name, gang: gang.name, tag: gang.tag, days: app.config.keep };

  const title = $derived(fill(t[`${kind}_title`], values));
  const body = $derived.by(() => {
    if (kind === "kick") return waitText(days("kick"), t, "kick", values);
    if (kind === "leave") return waitText(days("leave"), t, "leave", values);
    if (kind === "lead") return fill(prefix ? t.lead_text_council : t.lead_text, values);
    return fill(app.config.keep > 0 ? t.disband_text : t.disband_text_last, values);
  });
  const go = $derived({ kick: t.kick, leave: t.leave, lead: t.give_lead, disband: t.disband }[kind]);
  const ready = $derived(kind !== "disband" || text.trim().toUpperCase() === gang.tag);

  async function run() {
    if (!ready) return;
    let done;
    if (kind === "kick") done = await app.act(`${prefix}kick`, gang.id, member.n, text.trim() || null);
    else if (kind === "lead") done = await app.act(`${prefix}lead`, gang.id, member.n);
    else if (kind === "leave") done = await app.act("leave", gang.id);
    else done = await app.act(`${prefix}disband`, gang.id, gang.tag);
    if (!done) return;
    if (kind === "disband") app.turn++;
    if (app.dialog === dialog) app.dialog = null;
  }
</script>

<h2>{title}</h2>
<p class="text">{body}</p>
{#if kind === "kick" || kind === "disband"}
  <div class="fields">
    <label class="field">
      <input
        type="text"
        maxlength={kind === "kick" ? app.config.reason : app.config.tag.most}
        placeholder={kind === "kick" ? t.kick_reason : gang.tag}
        spellcheck="false"
        bind:value={text}
        onkeydown={(e) => e.key === "Enter" && run()}
      />
    </label>
  </div>
{/if}
<div class="ends">
  <button type="button" class="btn" onclick={() => app.back()}>{t.cancel}</button>
  <button type="button" class="btn" class:bad={kind !== "lead"} class:main-one={kind === "lead"} disabled={!ready || app.busy} onclick={run}>{go}</button>
</div>
