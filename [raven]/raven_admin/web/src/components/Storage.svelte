<script>
  import { onMount } from "svelte";
  import { flip } from "svelte/animate";
  import Icon from "./Icon.svelte";
  import Skel from "./Skel.svelte";
  import { flipMotion, cardIn, cardOut } from "../lib/motion.js";
  import Seg from "./Seg.svelte";
  import Picker from "./Picker.svelte";
  import Stepper from "./Stepper.svelte";
  import Hold from "./Hold.svelte";
  import ItemImg from "./ItemImg.svelte";
  import { call } from "../lib/nui.js";
  import { t, num, errorText } from "../lib/i18n.js";
  import { tip } from "../lib/tip.js";

  let { ctx, license, char, canEdit, say } = $props();

  const WEAPON_MAX = 10;

  let vaults = $state([]);
  let trunkOn = $state(false);
  let picked = $state(null);
  let trunk = $state(null);
  let loading = $state(true);
  let busy = $state(false);
  let kind = $state("item");
  let name = $state("");
  let op = $state("add");
  let amount = $state(1);

  const kinds = $derived([
    { value: "item", label: t("catalogItems") },
    { value: "weapon", label: t("catalogWeapons") },
    { value: "money", label: t("catalogMoney") },
  ]);
  const ops = $derived([
    { value: "add", label: t("op_add") },
    { value: "remove", label: t("op_remove") },
    { value: "set", label: t("op_set") },
  ]);

  const contents = $derived(picked?.type === "vault" ? vaults.find((v) => v.id === picked.id) : picked?.type === "trunk" ? trunk : null);
  const empty = $derived(contents && !contents.items.length && !contents.weapons.length && !contents.accounts.length);
  const things = $derived(contents ? [...contents.items.map((row) => ({ key: `item:${row.name}`, kind: "item", row })), ...contents.weapons.map((row) => ({ key: `weapon:${row.name}`, kind: "weapon", row }))] : []);

  const options = $derived.by(() => {
    const list = (kind === "item" ? ctx.items : kind === "weapon" ? ctx.weapons : ctx.accounts).map((x) => ({ value: x.name, label: x.label, hint: x.name }));
    if (name && !list.some((o) => o.value === name)) list.unshift({ value: name, label: name, hint: name });
    return list;
  });

  const current = $derived.by(() => {
    if (!contents || !name) return 0;
    if (kind === "money") return contents.accounts.find((a) => a.name === name)?.money ?? 0;
    if (kind === "weapon") return contents.weapons.find((w) => w.name === name)?.count ?? 0;
    return contents.items.find((i) => i.name === name)?.count ?? 0;
  });

  const cap = $derived(kind === "money" ? ctx.limits.money : kind === "weapon" ? WEAPON_MAX : ctx.limits.items);
  const range = $derived(op === "add" ? [1, cap] : op === "remove" ? [1, Math.max(1, current)] : [0, current + cap]);
  const after = $derived(op === "add" ? current + amount : op === "remove" ? Math.max(0, current - amount) : amount);
  const step = $derived(kind === "money" ? 1000 : 1);
  const ready = $derived(Boolean(canEdit && picked && contents && name && !busy && (op !== "remove" || current > 0) && after !== current));
  const lower = $derived(after < current);

  $effect(() => {
    const [lo, hi] = range;
    if (amount < lo) amount = lo;
    else if (amount > hi) amount = hi;
  });

  function vaultLabel(v) {
    return v.key === "player" ? t("vaultPersonal") : t("vaultNamed", v.key);
  }

  async function load() {
    loading = true;
    const res = await call("storage", { license, identifier: char.identifier });
    loading = false;
    if (!res || !res.ok) return say(errorText(res?.error), true);
    vaults = res.vaults ?? [];
    trunkOn = res.trunk === true;
    if (!picked && vaults.length) picked = { type: "vault", id: vaults[0].id };
  }

  async function openTrunk(plate) {
    picked = { type: "trunk", id: plate };
    trunk = null;
    const res = await call("trunk", { license, identifier: char.identifier, plate });
    if (picked?.id !== plate) return;
    if (!res || !res.ok) return say(errorText(res?.error), true);
    trunk = res.trunk;
  }

  function choose(k, row) {
    kind = k;
    name = row.name;
    const have = k === "money" ? row.money : row.count;
    amount = op === "set" ? have : k === "money" ? Math.min(Math.max(1, have), 1000) : 1;
  }

  function changeKind() {
    name = "";
    amount = op === "set" ? 0 : kind === "money" ? 1000 : 1;
  }

  function changeOp() {
    amount = op === "set" ? current : kind === "money" ? 1000 : 1;
  }

  function isSel(k, n) {
    return kind === k && name === n;
  }

  async function apply() {
    if (!ready) return;
    const target = after;
    busy = true;
    const res = await call("storageEdit", { license, identifier: char.identifier, box: picked.type, id: picked.id, op, kind, name, amount });
    busy = false;
    if (!res || !res.ok) return say(errorText(res?.error), true);
    if (res.vaults) vaults = res.vaults;
    if (res.trunk) trunk = res.trunk;
    say(t("storageDone", num(target)));
    amount = op === "set" ? target : kind === "money" ? 1000 : 1;
  }

  const holdText = $derived(op === "add" ? t("hold_add", num(amount)) : op === "remove" ? t("hold_remove", num(amount)) : t("hold_set", num(amount)));

  onMount(load);
</script>

<div class="storage">
  <div class="boxlist scroll">
    <Skel ready={!loading} count={4} height={44} scroll={false}>
      {#each vaults as v (v.id)}
        <button class="boxrow" class:on={picked?.id === v.id} onclick={() => (picked = { type: "vault", id: v.id })}>
          <span class="glyph"><Icon name="vault" size={15} /></span>
          <span class="who"><span class="n">{vaultLabel(v)}</span><span class="c">{t("boxCount", v.items.length + v.weapons.length + v.accounts.length)}</span></span>
        </button>
      {:else}
        <p class="hint">{ctx.boxes?.vault ? t("noVault") : t("vaultOff")}</p>
      {/each}
      {#if trunkOn && char.vehicles.length}
        <div class="sec" style="margin: calc(6 * var(--u)) 0 0"><span class="cap">{t("trunks")}</span><span class="rule"></span></div>
        {#each char.vehicles as veh (veh.plate)}
          <button class="boxrow" class:on={picked?.id === veh.plate} onclick={() => openTrunk(veh.plate)}>
            <span class="glyph"><Icon name="car" size={15} /></span>
            <span class="who"><span class="n">{veh.plate}</span><span class="c">{veh.label ?? veh.model ?? ""}</span></span>
          </button>
        {/each}
      {/if}
    </Skel>
  </div>

  <div class="boxbody">
    {#if canEdit}
      <div class="editor">
        <div class="erow">
          <div class="eseg"><Seg options={kinds} bind:value={kind} onchange={changeKind} /></div>
          <div class="grow"><Picker {options} bind:value={name} placeholder={t("pickThing")} searchable /></div>
        </div>
        <div class="erow">
          <div class="eseg"><Seg options={ops} bind:value={op} onchange={changeOp} /></div>
          <div class="grow"><Stepper bind:value={amount} min={range[0]} max={range[1]} {step} wide /></div>
          <div class="eapply"><Hold label={holdText} danger={lower} ms={lower ? 1000 : 600} disabled={!ready} ondone={apply} /></div>
        </div>
        <div class="enow">
          {#if !picked}
            <span class="muted">{t("pickBox")}</span>
          {:else if !name}
            <span class="muted">{t("editHint")}</span>
          {:else}
            <span class="muted">{t("inside")}</span><b class="num">{num(current)}</b>
            <span class="arrow"><Icon name="arrow" size={12} /></span>
            <span class="muted">{t("afterThis")}</span><b class="num" class:down={lower} class:up={after > current}>{num(after)}</b>
          {/if}
        </div>
      </div>
    {/if}

    <div class="contents">
      {#key picked?.type === "trunk" ? `trunk:${picked.id}` : "vault"}
      <Skel ready={!loading && (!picked || Boolean(contents))} kind="tiles" count={12} scroll={false}>
      {#if !picked}
        <div class="empty small"><span class="ring"><Icon name="vault" size={22} /></span>{t("pickBox")}</div>
      {:else if !contents}
        <span></span>
      {:else if empty}
        <div class="empty small"><span class="ring"><Icon name="box" size={22} /></span>{t("boxEmpty")}</div>
      {:else}
        {#if contents.accounts.length}
          <div class="tiles" style="margin-bottom: calc(10 * var(--u))">
            {#each contents.accounts as a (a.name)}
              <button class="tile pickable" class:on={isSel("money", a.name)} disabled={!canEdit} onclick={() => choose("money", a)}>
                <span class="cap">{a.label}</span>
                <span class="big num">{num(a.money)}</span>
              </button>
            {/each}
          </div>
        {/if}
        <div class="grid g6">
          {#each things as it (it.key)}
            <button class="item" class:on={isSel(it.kind, it.row.name)} disabled={!canEdit} onclick={() => choose(it.kind, it.row)} use:tip={it.row.name} animate:flip={flipMotion} in:cardIn out:cardOut>
              <div class="img"><ItemImg base={ctx.images} name={it.row.name} label={it.row.label} kind={it.kind} size={26} /><span class="qty" class:accent={it.kind === "weapon"}>x{num(it.row.count)}</span></div>
              <div class="label">{it.row.label}</div>
            </button>
          {/each}
        </div>
      {/if}
      </Skel>
      {/key}
    </div>
  </div>
</div>
