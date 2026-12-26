<script>
  import Choice from "./Choice.svelte";
  import Icon from "./Icon.svelte";
  import Sure from "./Sure.svelte";
  import { lockFixed, lockThere, partName, partNow, sexNow, t, ui, undoAll, value } from "../lib/ui.svelte.js";

  // Under the pieces: what is on the character right now, and its lock
  let { edit, unlock, note } = $props();

  let whole = $state("whole");

  const part = $derived(partNow());
  const piece = $derived(part?.piece ? value(part.piece) : null);
  const colour = $derived(part?.colour ? value(part.colour) : null);
  const fits = $derived(piece !== null && piece >= 0);
  const every = $derived(fits ? lockThere(sexNow(), part.name, piece) : null);
  const one = $derived(fits && colour !== null ? lockThere(sexNow(), part.name, piece, colour) : null);
  const lock = $derived(whole === "one" ? one : every);
  // Those of the config are only shown, a lock made here comes on top
  const fixedEvery = $derived(fits ? lockFixed(sexNow(), part.name, piece) : null);
  const fixedOne = $derived(fits && colour !== null ? lockFixed(sexNow(), part.name, piece, colour) : null);
  const fixed = $derived(whole === "one" ? fixedOne : fixedEvery);
  const reads = $derived([lock?.why, fixed && `${fixed.why} (${t("from_config")})`].filter(Boolean).join(", "));
  const dirty = $derived(Object.keys(ui.wanted).length > 0);

  const open = () => edit({ sex: sexNow(), part: part.name, piece, colour: whole === "one" ? colour : null, who: lock?.who ?? [], id: lock?.id ?? null });
</script>

<footer class="well">
  <div class="what">
    <b class="cut">{partName(part?.name)}{fits ? ` ${piece}` : ""}</b>
    <span class="cut" class:locked={reads}>{#if !ui.canLock}{:else if fits}<Icon name={reads ? "lock" : "open"} size={16} />{reads || t("lock_new")}{:else}{t("lock_pick")}{/if}</span>
    <button type="button" class:on={dirty} tabindex={dirty ? 0 : -1} onclick={undoAll}>{t("undo_all")}</button>
  </div>
  {#if ui.canLock}
    <div class="scope" class:off={!fits || colour === null}>
      <Choice
        items={[
          { name: "whole", label: t("lock_whole"), hint: every || fixedEvery ? t("lock_there") : t("lock_new") },
          { name: "one", label: `${t("lock_colour")} ${colour ?? 0}`, hint: one || fixedOne ? t("lock_there") : t("lock_new") },
        ]}
        value={whole}
        onchange={(name) => (whole = name)}
        label={t("lock_piece")}
      />
    </div>
    <p class="cut" class:bad={!note.ok} class:on={note.text} role="status">{note.text}</p>
    <div class="acts">
      <button type="button" class="act go" disabled={!fits || !ui.staff.rights.lock || ui.busy !== ""} onclick={open}><Icon name={lock ? "pen" : "lock"} />{lock ? t("who") : t("lock_piece")}</button>
      <Sure icon="open" label={t("unlock")} ask={t("unlock_sure")} disabled={!lock?.id || !ui.staff.rights.unlock || ui.busy !== ""} onclick={() => unlock(lock)} />
    </div>
  {/if}
</footer>

<style>
  footer {
    display: grid;
    grid-template-columns: minmax(0, 1fr);
    padding: calc(14 * var(--u)) calc(16 * var(--u)) calc(16 * var(--u));
  }
  .what {
    display: grid;
    grid-template-columns: auto minmax(0, 1fr) auto;
    align-items: center;
    gap: calc(14 * var(--u));
    height: calc(32 * var(--u));
  }
  b {
    font-family: var(--font-head);
    font-size: calc(17 * var(--u));
    font-weight: 600;
  }
  span {
    display: flex;
    align-items: center;
    gap: calc(6 * var(--u));
    font-size: calc(14 * var(--u));
    color: var(--muted);
  }
  .locked {
    color: #ffd694;
  }
  .what button {
    border: 0;
    background: none;
    color: var(--text-2);
    font-size: calc(14 * var(--u));
    opacity: 0;
    pointer-events: none;
    cursor: pointer;
    transition: opacity var(--dur-fast) var(--ease);
  }
  .what .on {
    opacity: 1;
    pointer-events: auto;
  }
  .scope {
    margin-top: calc(12 * var(--u));
    transition: opacity var(--dur) var(--ease);
  }
  .off {
    opacity: 0.35;
    pointer-events: none;
  }
  p {
    height: calc(28 * var(--u));
    margin: 0;
    font-size: calc(14 * var(--u));
    line-height: calc(28 * var(--u));
    color: var(--ok);
    opacity: 0;
    transition: opacity var(--dur) var(--ease);
  }
  p.on {
    opacity: 1;
  }
  .bad {
    color: #ff9c9c;
  }
  .acts {
    display: grid;
    grid-template-columns: minmax(0, 1.6fr) minmax(0, 1fr);
    gap: calc(8 * var(--u));
  }
</style>
