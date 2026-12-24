<script>
  import Badge from "../components/Badge.svelte";
  import Switch from "../components/Switch.svelte";
  import { app } from "../lib/store.svelte.js";
  import { changesOf, fill, money, on, tierOf, toneOf, typeOf } from "../lib/logic.js";

  // Found a gang or change one. office: the council does it and sets more
  let { dialog } = $props();

  const t = $derived(app.t);
  const { config } = app;
  const { gang, office = false } = dialog;
  const types = config.types.filter((k) => (office || config.create.types.includes(k.name)) && (office || on(config, "create", { type: k.name })));
  const first = gang ? typeOf(config, gang.type) : types[0];
  const lowest = (type) => (!office && config.create?.tier && type.tiers.find((k) => k.name === config.create.tier)) || type.tiers[type.tiers.length - 1];

  let form = $state({
    type: first.name,
    tier: gang ? gang.tierSet || gang.tier : lowest(first).name,
    name: gang?.name || "",
    tag: gang?.tag || "",
    color: gang?.color || config.colors[0],
    shape: gang?.shape || config.shapes[0],
    logo: gang?.logo || "",
    marks: [...(gang?.marks || [])],
  });
  let most = $state(gang?.own ? String(gang.own) : "");
  let leader = $state("");

  const type = $derived(typeOf(config, form.type));
  const tier = $derived(tierOf(type, form.tier));
  const logos = $derived(on(config, "logo", form) && (office || config.logoBy === "leader"));
  const link = $derived(logos && on(config, "logoLink", form));
  const marks = $derived(office && gang && on(config, "marks", form) ? config.marks : []);
  const price = $derived(!gang && !office && config.create.price > 0 ? `${fill(t.found_price, { price: money(config.create.price, t.date_locale) })} ${t[`account_${config.create.account}`] || ""}` : "");
  const sum = $derived({ ...form, most: most.trim() ? Number(most) : false });
  const before = gang && { type: gang.type, tier: gang.tierSet || gang.tier, name: gang.name, tag: gang.tag, color: gang.color, shape: gang.shape, logo: gang.logo || "", marks: gang.marks || [], most: gang.own || false };
  const changes = $derived(gang ? changesOf(before, sum, office) : null);
  const ready = $derived(gang ? Object.keys(changes).length > 0 : form.name.trim().length >= config.name.least && form.tag.length >= config.tag.least && (!office || /^\d+$/.test(leader)));

  function pick(key, value) {
    app.sound();
    form[key] = value;
    if (key === "type") form.tier = lowest(typeOf(config, value)).name;
  }

  function turnMark(name, set) {
    app.sound();
    form.marks = config.marks.map((m) => m.name).filter((m) => (m === name ? set : form.marks.includes(m)));
  }

  async function save() {
    let done;
    if (gang) done = await app.act(office ? "o_edit" : "edit", gang.id, changes);
    else {
      const { marks: none, logo, tier: level, ...given } = form;
      if (logo) given.logo = logo;
      if (office) Object.assign(given, { tier: level, most: sum.most || undefined });
      done = office ? await app.act("o_create", given, Number(leader)) : await app.act("create", given);
      if (done && office) app.office = await app.look("office", done);
    }
    if (done && app.dialog === dialog) app.dialog = null;
  }
</script>

<div class="form">
  <div class="preview" style="--tone:{toneOf(form.color)}">
    <Badge gang={form} size={170} lift />
    <h3>{form.name.trim() || t.field_name}</h3>
    <div>{fill(t.type_tier, { type: type.label, tier: tier.name })}</div>
  </div>
  <div class="scroll">
    <h2>{gang ? t.edit : t.found}</h2>
    {#if price}<p class="text">{price}</p>{/if}
    <div class="fields">
      {#if !gang && types.length > 1}
        <div>
          <div class="label">{t.field_type}</div>
          <div class="picks">
            {#each types as k (k.name)}<button type="button" class="pick" class:chosen={k.name === form.type} onclick={() => pick("type", k.name)}>{k.label}</button>{/each}
          </div>
        </div>
      {/if}
      <div class="names">
        <div>
          <div class="label">{t.field_name}</div>
          <label class="field"><input type="text" maxlength={config.name.most} spellcheck="false" bind:value={form.name} /></label>
        </div>
        <div>
          <div class="label">{t.field_tag}</div>
          <label class="field"><input type="text" maxlength={config.tag.most} spellcheck="false" value={form.tag} oninput={(e) => (form.tag = e.currentTarget.value = e.currentTarget.value.toUpperCase().replace(/[^A-Z0-9]/g, ""))} /></label>
        </div>
      </div>
      {#if office}
        <div>
          <div class="label">{t.field_tier}</div>
          <div class="picks">
            {#each type.tiers as k (k.name)}<button type="button" class="pick" class:chosen={k.name === tier.name} onclick={() => pick("tier", k.name)}>{k.name}</button>{/each}
          </div>
        </div>
        <div class="two">
          <div>
            <div class="label">{t.field_most}</div>
            <label class="field"><input type="text" inputmode="numeric" maxlength="4" placeholder={fill(t.field_most_tier, { count: tier.members })} bind:value={most} /></label>
          </div>
          {#if !gang}
            <div>
              <div class="label">{t.field_leader}</div>
              <label class="field"><input type="text" inputmode="numeric" maxlength="5" bind:value={leader} /></label>
            </div>
          {/if}
        </div>
      {/if}
      {#if config.shapes.length > 1}
        <div>
          <div class="label">{t.field_shape}</div>
          <div class="picks">
            {#each config.shapes as shape (shape)}
              <button type="button" class="shape" class:chosen={shape === form.shape && !form.logo} aria-label={shape} onclick={() => ((form.logo = ""), pick("shape", shape))}><Badge gang={{ color: form.color, shape }} size={46} /></button>
            {/each}
          </div>
        </div>
      {/if}
      <div>
        <div class="label">{t.field_color}</div>
        <div class="picks">
          {#each config.colors as color (color)}<button type="button" class="color" class:chosen={color === form.color} style="--tone:{toneOf(color)}" aria-label={color} onclick={() => pick("color", color)}></button>{/each}
        </div>
      </div>
      {#if logos && (config.logos.length > 0 || link)}
        <div>
          <div class="label">{t.field_logo}</div>
          {#if config.logos.length > 0}
            <div class="picks">
              <button type="button" class="shape" class:chosen={!form.logo} onclick={() => pick("logo", "")}>{t.field_logo_none}</button>
              {#each config.logos as logo (logo)}
                <button type="button" class="shape" class:chosen={logo === form.logo} aria-label={logo} onclick={() => pick("logo", logo)}><Badge gang={{ ...form, logo }} size={46} /></button>
              {/each}
            </div>
          {/if}
          {#if link}
            <label class="field link"><input type="text" maxlength="250" spellcheck="false" placeholder={t.field_logo_link} value={form.logo.includes("://") ? form.logo : ""} onchange={(e) => (form.logo = e.currentTarget.value.trim())} /></label>
          {/if}
        </div>
      {/if}
      {#if marks.length > 0}
        <div>
          <div class="label">{t.field_marks}</div>
          {#each marks as mark (mark.name)}
            <div class="set">{mark.label}<Switch on={form.marks.includes(mark.name)} label={mark.label} onchange={(set) => turnMark(mark.name, set)} /></div>
          {/each}
        </div>
      {/if}
    </div>
  </div>
</div>
<div class="ends">
  <button type="button" class="btn" onclick={() => app.back()}>{t.cancel}</button>
  <button type="button" class="btn main-one" disabled={!ready || app.busy} onclick={save}>{gang ? t.save : t.found}</button>
</div>

<style>
  .names {
    display: grid;
    grid-template-columns: minmax(0, 1fr) 14rem;
    gap: 1.4rem;
  }

  .scroll {
    padding: 0.4rem;
  }

  .link {
    margin-top: 1rem;
  }

  .set {
    display: flex;
    align-items: center;
    justify-content: space-between;
    min-height: 4rem;
  }
</style>
