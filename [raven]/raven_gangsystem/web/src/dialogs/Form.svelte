<script>
  import Badge from "../components/Badge.svelte";
  import ColorPick from "../components/ColorPick.svelte";
  import FieldValue from "../components/FieldValue.svelte";
  import LogoPick from "../components/LogoPick.svelte";
  import Switch from "../components/Switch.svelte";
  import { app } from "../lib/store.svelte.js";
  import { changesOf, costOf, fieldsOf, fill, money, office as holds, on, openOf, rgbOf, tierOf, toneOf, typeOf } from "../lib/logic.js";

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
  const tier = $derived(tierOf(type, whole ? form.tier : base.tier));
  const before = gang && { type: gang.type, tier: gang.tierSet || gang.tier, name: gang.name, tag: gang.tag, color: gang.color, shape: gang.shape, logo: gang.logo || "", marks: gang.marks || [], most: gang.own || false };
  // What this person can change. The rules are those of the tier the gang has, not of the one the council picks right now
  const live = $derived(gang && app.own?.gang.id === gang.id ? app.own.gang : gang);
  const base = $derived(live ? { type: live.type, tier: live.tierSet || live.tier } : form);
  const can = $derived(fieldsOf(config, base, { council: office ? app.council : null, founding: !gang }));
  const whole = $derived(office && (!gang || holds(config, app.council, "edit")));
  const still = (name) => !office && live?.tills?.[name] > app.now;
  const upload = $derived(!!gang && !!can.logo && on(config, "logoUpload", base));
  // Without shapes to choose from there is only the logo, so nothing to switch between
  const halves = $derived(upload && !!can.shape);
  let own = $state(!!gang?.logo);
  // The logo that comes back when somebody only looked at the ready made badges
  let kept = gang?.logo || "";
  let picture = $state.raw(null);
  // A gang that is founded starts with what the config has first, where its founder does not choose
  const look = $derived(gang ? form : { ...form, color: can.color ? form.color : config.colors[0], shape: can.shape ? form.shape : config.shapes[0], logo: can.logo ? form.logo : "" });
  const link = $derived(!!can.logo && on(config, "logoLink", base));
  const marks = $derived(whole && gang && on(config, "marks", form) ? config.marks : []);
  const price = $derived(!gang && !office && config.create.price > 0 ? `${fill(t.found_price, { price: money(config.create.price, t.date_locale) })} ${t[`account_${config.create.account}`] || ""}` : "");
  const sum = $derived({ ...form, most: most.trim() ? Number(most) : false });
  const changes = $derived(gang ? openOf(changesOf(before, sum, whole), live, can, still) : null);
  const ready = $derived(gang ? Object.keys(changes).length > 0 : form.name.trim().length >= config.name.least && form.tag.length >= config.tag.least && (!office || /^\d+$/.test(leader)));

  const saves = $derived.by(() => {
    const { price: all, ask } = costOf(can, changes || {});
    if (!all) return ask ? t.ask_send : t.save;
    return fill(ask ? t.ask_send_price : t.field_save, { price: money(all, t.date_locale) });
  });

  function notes(name) {
    const { price: cost, from, days, ask } = can[name] || {};
    return [
      cost ? fill(ask ? t.field_cost_yes : t.field_cost, { price: money(cost, t.date_locale), from: t[`field_from_${from}`] }) : ask && t.field_ask_first,
      still(name) ? fill(t.field_till, { date: app.dates.stamp(live.tills[name]) }) : days > 0 && fill(t.field_days, { days }),
    ].filter(Boolean);
  }

  function side(to) {
    app.sound();
    if (to === own) return;
    own = to;
    if (!to) kept = form.logo;
    form.logo = to ? kept : "";
  }

  function setLogo(logo, file = null) {
    form.logo = logo;
    if (file) picture = file;
  }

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
    if (gang) {
      const given = { ...changes };
      if (picture && given.logo === picture.url) {
        // Sent once, also when the name has to be changed after it
        const key = picture;
        key.sent ||= await app.sendLogo(gang.id, key, office);
        if (!key.sent) return;
        given.logo = key.sent;
        done = await app.act(office ? "o_edit" : "edit", gang.id, given);
        if (!done && app.lastWhy === "logo_again") key.sent = null;
      } else done = await app.act(office ? "o_edit" : "edit", gang.id, given);
    } else {
      const given = { type: form.type };
      for (const name of Object.keys(can)) if (form[name]) given[name] = form[name];
      if (office) Object.assign(given, { tier: form.tier, most: sum.most || undefined });
      done = office ? await app.act("o_create", given, Number(leader)) : await app.act("create", given);
      if (done && office) app.office = await app.look("office", done);
    }
    if (done && app.dialog === dialog) app.dialog = null;
  }
</script>

{#snippet about(name)}
  {@const lines = notes(name)}
  {#if lines.length > 0}<p class="note muted">{#each lines as line (line)}<span>{line}</span>{/each}</p>{/if}
  {#if !office && live?.asks?.[name] && !(name === "logo" && upload)}
    <div class="waits">
      {#if name === "logo"}<Badge gang={{ ...live, logo: live.asks.logo.to }} size={46} />{:else}<FieldValue gang={live} field={name} value={live.asks[name].to} />{/if}
      <span class="muted cut">{t.ask_mark}</span>
      <button type="button" class="btn slim" disabled={app.busy} onclick={() => app.act("ask_back", gang.id, name)}>{t.ask_back}</button>
    </div>
  {/if}
{/snippet}

{#snippet shapes()}
  {#if still("shape")}
    <FieldValue gang={live} field="shape" value={live.shape} />
  {:else}
    <div class="picks">
      {#each config.shapes as shape (shape)}
        <button type="button" class="shape" class:chosen={shape === form.shape && !(can.logo && form.logo)} aria-label={shape} onclick={() => (can.logo && (form.logo = ""), pick("shape", shape))}><Badge gang={{ color: form.color, shape }} size={46} /></button>
      {/each}
    </div>
  {/if}
  {@render about("shape")}
{/snippet}

{#snippet ready_logos()}
  {#if config.logos.length > 0}
    <div class="picks">
      {#if !upload}<button type="button" class="shape" class:chosen={!form.logo} onclick={() => pick("logo", "")}>{t.field_logo_none}</button>{/if}
      {#each config.logos as logo (logo)}
        <button type="button" class="shape" class:chosen={logo === form.logo} disabled={still("logo")} aria-label={logo} onclick={() => pick("logo", logo)}><Badge gang={{ ...form, logo }} size={46} /></button>
      {/each}
    </div>
  {/if}
  {#if link}
    <label class="field link"><input type="text" maxlength="250" spellcheck="false" disabled={still("logo")} placeholder={t.field_logo_link} value={/^https?:/.test(form.logo) ? form.logo : ""} onchange={(e) => (form.logo = e.currentTarget.value.trim())} /></label>
  {/if}
  {@render about("logo")}
{/snippet}

{#snippet picture_own()}
  <LogoPick gang={live} look={form} {office} still={still("logo")} onpick={setLogo} />
  {@render ready_logos()}
{/snippet}

<div class="form">
  <div class="preview" style="--tone:{toneOf(look.color)}">
    <Badge gang={look} size={170} lift />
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
      {#if can.name || can.tag}
        <div class="names" class:under={!can.name || !can.tag || notes("tag").length > 0 || (!office && live?.asks?.tag)}>
          {#if can.name}
            <div>
              <div class="label">{t.field_name}</div>
              {#if still("name")}<FieldValue gang={live} field="name" value={live.name} />{:else}<label class="field"><input type="text" maxlength={config.name.most} spellcheck="false" bind:value={form.name} /></label>{/if}
              {@render about("name")}
            </div>
          {/if}
          {#if can.tag}
            <div>
              <div class="label">{t.field_tag}</div>
              {#if still("tag")}<FieldValue gang={live} field="tag" value={live.tag} />{:else}<label class="field tag"><input type="text" maxlength={config.tag.most} spellcheck="false" value={form.tag} oninput={(e) => (form.tag = e.currentTarget.value = e.currentTarget.value.toUpperCase().replace(/[^A-Z0-9]/g, ""))} /></label>{/if}
              {@render about("tag")}
            </div>
          {/if}
        </div>
      {/if}
      {#if whole}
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
      {#if halves}
        <div>
          <div class="label">{t.field_shape}</div>
          <div class="picks kinds">
            <button type="button" class="pick" class:chosen={own} onclick={() => side(true)}>{t.logo_own}</button>
            <button type="button" class="pick" class:chosen={!own} onclick={() => side(false)}>{t.logo_ready}</button>
          </div>
          <div class="both">
            <div class="half" class:away={!own} inert={!own || undefined}>
              {@render picture_own()}
            </div>
            <div class="half" class:away={own} inert={own || undefined}>{@render shapes()}</div>
          </div>
        </div>
      {:else if can.shape}
        <div>
          <div class="label">{t.field_shape}</div>
          {@render shapes()}
        </div>
      {/if}
      {#if can.color}
        <div>
          <div class="label">{t.field_color}</div>
          {#if still("color")}
            <FieldValue gang={live} field="color" value={live.color} />
          {:else}
            <div class="picks">
              {#each config.colors as color (color)}<button type="button" class="color" class:chosen={color === form.color} style="--tone:{rgbOf(color)}" aria-label={color} onclick={() => pick("color", color)}></button>{/each}
            </div>
            {#if on(config, "colorOwn", base)}<ColorPick value={form.color} onpick={(color) => (form.color = color)} />{/if}
          {/if}
          {@render about("color")}
        </div>
      {/if}
      {#if can.logo && !halves}
        <div>
          <div class="label">{t.field_logo}</div>
          {#if upload}{@render picture_own()}{:else}{@render ready_logos()}{/if}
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
  <button type="button" class="btn main-one" disabled={!ready || app.busy} onclick={save}>{gang ? saves : t.found}</button>
</div>

<style>
  .names {
    display: grid;
    grid-template-columns: minmax(0, 1fr) 14rem;
    gap: 1.4rem;
  }

  .scroll {
    padding: 0.5rem;
  }

  .link {
    margin-top: 1rem;
  }

  .kinds {
    margin-bottom: 1.4rem;
  }

  /* Both stay in the same place, so the window keeps its size */
  .both {
    display: grid;
  }

  .half {
    grid-area: 1 / 1;
    min-width: 0;
    transition: opacity var(--slow) var(--ease), visibility 0s;
  }

  .half.away {
    visibility: hidden;
    opacity: 0;
    transition: opacity var(--fast) var(--ease), visibility 0s var(--fast);
  }

  .names.under {
    grid-template-columns: minmax(0, 1fr);
  }

  .under .tag {
    width: 14rem;
  }

  .note {
    display: flex;
    flex-wrap: wrap;
    justify-content: space-between;
    gap: 0 2rem;
    margin-top: 0.8rem;
    font-size: 1.45rem;
  }

  .waits {
    display: flex;
    align-items: center;
    gap: 1.4rem;
    min-height: 4.6rem;
    margin-top: 0.8rem;
  }

  .waits .btn {
    margin-left: auto;
  }

  .shape:disabled {
    opacity: 0.45;
  }

  .set {
    display: flex;
    align-items: center;
    justify-content: space-between;
    min-height: 4rem;
  }
</style>
