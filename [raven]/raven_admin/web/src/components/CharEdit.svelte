<script>
  import Icon from "./Icon.svelte";
  import Seg from "./Seg.svelte";
  import Picker from "./Picker.svelte";
  import Stepper from "./Stepper.svelte";
  import Hold from "./Hold.svelte";
  import ItemImg from "./ItemImg.svelte";
  import { call } from "../lib/nui.js";
  import { t, num, errorText } from "../lib/i18n.js";
  import { tip } from "../lib/tip.js";
  import { flip } from "svelte/animate";
  import { flipMotion, cardIn, cardOut } from "../lib/motion.js";

  let { ctx, license, char, editable, live, say, onupdated } = $props();

  let busy = $state(false);
  let kind = $state("item");
  let name = $state("");
  let op = $state("add");
  let amount = $state(1);

  const can = (perm) => ctx.can(perm);
  const itemOk = $derived(editable && (can("items.give") || can("items.remove")));
  const weaponOk = $derived(editable && (can("weapons.give") || can("items.remove")));

  const kinds = $derived([
    { value: "item", label: t("catalogItems"), disabled: !itemOk },
    { value: "weapon", label: t("catalogWeapons"), disabled: !weaponOk },
  ]);
  const ops = $derived(
    kind === "weapon"
      ? [
          { value: "add", label: t("op_give"), disabled: !can("weapons.give") },
          { value: "remove", label: t("op_take"), disabled: !can("items.remove") },
          { value: "set", label: t("op_ammo") },
        ]
      : [
          { value: "add", label: t("op_add"), disabled: !can("items.give") },
          { value: "remove", label: t("op_remove"), disabled: !can("items.remove") },
          { value: "set", label: t("op_set") },
        ],
  );

  const options = $derived.by(() => {
    const list = (kind === "item" ? ctx.items : ctx.weapons).map((x) => ({ value: x.name, label: x.label, hint: x.name }));
    if (name && !list.some((o) => o.value === name)) list.unshift({ value: name, label: name, hint: name });
    return list;
  });

  const owned = $derived(kind === "weapon" ? char.weapons.find((w) => w.name === name) : null);
  const current = $derived.by(() => {
    if (!name) return 0;
    if (kind === "weapon") return owned ? owned.ammo ?? 0 : 0;
    return char.items.find((i) => i.name === name)?.count ?? 0;
  });

  const ammoCap = $derived(ctx.limits.ammo ?? 250);
  const range = $derived.by(() => {
    if (kind === "weapon") {
      if (op === "add") return [owned ? 1 : 0, ammoCap];
      if (op === "remove") return [0, 0];
      return [0, ammoCap];
    }
    return op === "add" ? [1, ctx.limits.items] : op === "remove" ? [1, Math.max(1, current)] : [0, current + ctx.limits.items];
  });
  const after = $derived.by(() => {
    if (op === "add") return current + amount;
    if (op === "remove") return kind === "weapon" ? 0 : Math.max(0, current - amount);
    return amount;
  });
  const permOk = $derived.by(() => {
    if (kind === "weapon") {
      if (op === "add") return can("weapons.give");
      if (op === "remove") return can("items.remove");
      return after > current ? can("weapons.give") : can("items.remove");
    }
    if (op === "add") return can("items.give");
    if (op === "remove") return can("items.remove");
    return after > current ? can("items.give") : can("items.remove");
  });
  const needOwned = $derived(kind === "weapon" && op !== "add");
  const ready = $derived(
    Boolean(editable && name && !busy && permOk && (!needOwned || owned) && (kind === "weapon" ? op === "remove" || after !== current || !owned : (op !== "remove" || current > 0) && after !== current)),
  );
  const lower = $derived(op === "remove" || after < current);

  $effect(() => {
    const [lo, hi] = range;
    if (amount < lo) amount = lo;
    else if (amount > hi) amount = hi;
  });

  $effect(() => {
    if (!ops.find((o) => o.value === op && !o.disabled)) {
      const first = ops.find((o) => !o.disabled);
      if (first) op = first.value;
    }
  });

  const holdText = $derived.by(() => {
    if (kind === "weapon") {
      if (op === "remove") return t("hold_takeWeapon");
      if (op === "add") return owned ? t("hold_addAmmo", num(amount)) : t("hold_giveWeapon", num(amount));
      return t("hold_setAmmo", num(amount));
    }
    return op === "add" ? t("hold_add", num(amount)) : op === "remove" ? t("hold_remove", num(amount)) : t("hold_set", num(amount));
  });

  function choose(k, row) {
    kind = k;
    name = row.name;
    if (k === "weapon") {
      amount = op === "set" ? row.ammo ?? 0 : 0;
    } else {
      amount = op === "set" ? row.count : 1;
    }
  }

  function changeKind() {
    name = "";
    amount = kind === "weapon" ? 0 : op === "set" ? 0 : 1;
  }

  function changeOp() {
    amount = op === "set" ? current : kind === "weapon" ? (owned ? 1 : 0) : 1;
  }

  function isSel(k, n) {
    return kind === k && name === n;
  }

  async function apply() {
    if (!ready) return;
    busy = true;
    const res = await call("charEdit", { license, identifier: char.identifier, op, kind, name, amount });
    busy = false;
    if (!res || !res.ok) return say(errorText(res?.error), true);
    say(kind === "weapon" && op === "remove" ? t("charTaken") : t("charDone", num(after)));
    if (res.char) onupdated(res.char);
    amount = op === "set" ? after : kind === "weapon" ? 0 : 1;
  }
</script>

<div class="charedit">
  {#if editable && (itemOk || weaponOk)}
    <div class="editor">
      <div class="erow">
        <div class="eseg"><Seg options={kinds} bind:value={kind} onchange={changeKind} /></div>
        <div class="grow"><Picker {options} bind:value={name} placeholder={t("pickItemWeapon")} searchable /></div>
      </div>
      <div class="erow">
        <div class="eseg"><Seg options={ops} bind:value={op} onchange={changeOp} /></div>
        <div class="grow">
          {#if kind === "weapon" && op === "remove"}
            <div class="estat">{t("takeWeaponHint")}</div>
          {:else}
            <Stepper bind:value={amount} min={range[0]} max={range[1]} wide />
          {/if}
        </div>
        <div class="eapply"><Hold label={holdText} danger={lower} ms={lower ? 1000 : 600} disabled={!ready} ondone={apply} /></div>
      </div>
      <div class="enow">
        {#if !name}
          <span class="muted">{live ? t("charHintLive") : t("charHintSaved")}</span>
        {:else if needOwned && !owned}
          <span class="muted">{t("notOwned")}</span>
        {:else if kind === "weapon" && op === "remove"}
          <span class="muted">{t("ammoNow")}</span><b class="num">{num(current)}</b>
          <span class="arrow"><Icon name="arrow" size={12} /></span>
          <b class="down">{t("gone")}</b>
        {:else}
          <span class="muted">{kind === "weapon" ? t("ammoNow") : t("onPerson")}</span><b class="num">{kind === "weapon" && !owned ? t("none") : num(current)}</b>
          <span class="arrow"><Icon name="arrow" size={12} /></span>
          <span class="muted">{t("afterThis")}</span><b class="num" class:down={after < current} class:up={after > current}>{num(after)}</b>
        {/if}
      </div>
    </div>
  {/if}

  <div>
    <div class="sec"><span class="cap">{t("items")}</span><span class="rule"></span><span class="cap">{char.items.length}</span></div>
    {#if char.items.length === 0}
      <p class="hint">{t("noItems")}</p>
    {:else}
      <div class="grid g6">
        {#each char.items as it (it.name)}
          <button class="item" class:on={isSel("item", it.name)} disabled={!itemOk} onclick={() => choose("item", it)} use:tip={it.name} animate:flip={flipMotion} in:cardIn out:cardOut>
            <div class="img"><ItemImg base={ctx.images} name={it.name} label={it.label} size={26} /><span class="qty">x{num(it.count)}</span></div>
            <div class="label">{it.label}</div>
          </button>
        {/each}
      </div>
    {/if}
  </div>
  <div>
    <div class="sec"><span class="cap">{t("weapons")}</span><span class="rule"></span><span class="cap">{char.weapons.length}</span></div>
    {#if char.weapons.length === 0}
      <p class="hint">{t("noWeapons")}</p>
    {:else}
      <div class="grid g6">
        {#each char.weapons as w (w.name)}
          <button class="item" class:on={isSel("weapon", w.name)} disabled={!weaponOk} onclick={() => choose("weapon", w)} use:tip={w.name} animate:flip={flipMotion} in:cardIn out:cardOut>
            <div class="img"><ItemImg base={ctx.images} name={w.name} label={w.label} kind="weapon" size={26} /><span class="qty accent">{w.ammo ?? 0}</span></div>
            <div class="label">{w.label}</div>
          </button>
        {/each}
      </div>
    {/if}
  </div>
</div>

<style>
  .charedit {
    display: flex;
    flex-direction: column;
    gap: calc(14 * var(--u));
  }
</style>
