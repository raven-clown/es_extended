<script>
  import { untrack } from "svelte";
  import { ui } from "../lib/state.svelte.js";
  import { parseTitle, sc } from "../lib/items.js";
  import { mayPut, mayTake, slotsUsed } from "../lib/moves.js";
  import { pageOf, pagesOf } from "../lib/vaults.js";
  import { pageIn } from "../lib/motion.js";
  import { tooltip } from "../lib/tip.svelte.js";
  import Icon from "./Icon.svelte";
  import ItemGrid from "./ItemGrid.svelte";
  import PaneHead from "./PaneHead.svelte";
  import Segmented from "./Segmented.svelte";
  import HistoryPage from "./HistoryPage.svelte";
  import PeoplePage from "./PeoplePage.svelte";
  import UpgradePage from "./UpgradePage.svelte";
  import SettingsPage from "./SettingsPage.svelte";
  import VaultList from "./VaultList.svelte";

  let { box = null, picker = null, slot, pane, list = [], foot = false, searching = false, target = "", onlist, onback, ontakeall, onask, onpickask, onpick, onmenu, oncancel, onquick, onmove } = $props();

  const t = $derived(ui.config.locale);
  const parsed = $derived(parseTitle(box?.title));
  const info = $derived(box?.info);
  const label = $derived(sc(box?.label || t.storage));
  const pages = $derived(pagesOf(box).map((p) => ({ ...p, label: t[`box_${p.name}`] })));
  const page = $derived(pageOf(box));
  const used = $derived(box ? slotsUsed(box.items) : 0);
  const slots = $derived(box?.slots ? { used, max: box.slots } : null);
  const cap = $derived(parsed.cap ? { ...parsed.cap, unit: box.unit } : slots ? { used, max: box.slots, decimals: 0, unit: t.slots } : null);
  const several = $derived(ui.boxes.length > 1);
  const only = $derived(
    !info || mayTake(box) ? ""
      : mayPut(box) ? (info.rights?.craft ? t.box_put_craft : t.box_put_only)
        : info.rights?.craft ? t.box_craft_only : t.box_look_only,
  );

  const hint = $derived(
    searching ? t.no_match_hint
      : box?.access ? (box.access.put ? "Drag items here to hand them over" : "Nothing left to take")
        : mayPut(box) ? t.box_drop : t.box_no_put,
  );

  // The page that slides away keeps showing what it had, one that is opened again asks again
  let last = $state(null);
  let visit = $state(0);
  let away = true;
  $effect.pre(() => {
    const now = page;
    untrack(() => {
      if (now === "items") {
        away = true;
      } else if (away || now !== last) {
        away = false;
        last = now;
        visit += 1;
      }
    });
  });
</script>

{#snippet tools()}
  {#if info?.list}
    <button type="button" class="tool" aria-label={t.box_list} use:tooltip={{ title: t.box_list }} onclick={() => onlist(slot)}><Icon name="list" size={16} /></button>
  {/if}
  {#if info?.two && !several && !ui.picker}
    <button type="button" class="tool" aria-label={t.box_second} use:tooltip={{ title: t.box_second }} onclick={() => onlist(2)}><Icon name="columns" size={16} /></button>
  {/if}
  {#if several}
    <button type="button" class="tool" aria-label={t.box_close} use:tooltip={{ title: t.box_close }} onclick={() => onask(box, "close")}><Icon name="x" size={15} /></button>
  {/if}
{/snippet}

{#snippet back()}
  {#if ui.boxes.length}
    <button type="button" class="tool" aria-label={t.box_back} use:tooltip={{ title: t.box_back }} onclick={onback}><Icon name="x" size={15} /></button>
  {/if}
{/snippet}

<section class="pane r-well" role="presentation" in:pageIn|global onpointerenter={() => (ui.hovered = pane)}>
  {#if picker}
    <PaneHead icon={picker.icon || "vault"} title={sc(picker.title || t.pick_title)} tools={back} />
    <div class="pages"><VaultList {picker} {slot} onask={onpickask} /></div>
    {#if foot}<footer class="foot"></footer>{/if}
  {:else if box}
    {#key box.uid}
      <PaneHead
        icon={box.icon}
        title={info?.name || label}
        tag={box.access?.id != null ? `#${box.access.id}` : ""}
        name={info?.owner || (info ? (info.name ? label : "") : parsed.name)}
        {cap}
        slots={parsed.cap ? slots : null}
        stat={cap ? null : { value: list.length, unit: list.length === 1 ? "item" : "items" }}
        tools={info ? tools : null}
        tight={several}
      />
      <div class="pages t-page-slide" data-page={page === "items" ? 1 : 2}>
        <div class="t-page" data-page-id="1">
          <ItemGrid {list} from={pane} zone={pane} empty={searching ? t.no_match : t.box_empty} {hint} {onquick} {onmove} {onpick} {onmenu} {oncancel} />
        </div>
        {#if pages.length}
          <div class="t-page" data-page-id="2">
            {#key visit}
              <div class="full" in:pageIn>
                {#if last === "history"}
                  <HistoryPage {box} onask={(q) => onask(box, "history", q)} />
                {:else if last === "people" && info?.share}
                  <PeoplePage {box} onask={(act, data) => onask(box, act, data)} />
                {:else if last === "upgrade" && info?.levels}
                  <UpgradePage {box} onask={(act, data) => onask(box, act, data)} />
                {:else if last === "settings"}
                  <SettingsPage {box} onask={(act, data) => onask(box, act, data)} />
                {/if}
              </div>
            {/key}
          </div>
        {/if}
      </div>
      {#if foot}
        <footer class="foot">
          {#if pages.length}<Segmented compact items={pages} value={page} onchange={(v) => (ui.boxes[slot - 1].page = v)} />{:else}<span></span>{/if}
          {#if only}
            <span class="only"><Icon name="lock" size={12} /><span>{only}</span></span>
          {:else if box.all}
            <button type="button" class="act" class:away={page !== "items"} disabled={page !== "items" || !list.length || !mayTake(box)} use:tooltip={several ? { title: target } : null} onclick={() => ontakeall(pane)}>
              {t.take_all}{#if ui.config.moveKeys?.takeAll}<span class="kcap">{ui.config.moveKeys.takeAll}</span>{/if}
            </button>
          {/if}
        </footer>
      {/if}
    {/key}
  {/if}
</section>

<style>
  .full {
    position: absolute;
    inset: 0;
  }
  .foot {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: calc(8 * var(--u));
    height: calc(36 * var(--u));
    width: 0;
    min-width: 100%;
  }
  .only {
    min-width: 0;
    display: inline-flex;
    align-items: center;
    gap: calc(6 * var(--u));
    font-family: var(--font-body);
    font-size: calc(11 * var(--u));
    color: var(--muted);
    white-space: nowrap;
  }
  .only span {
    overflow: hidden;
    text-overflow: ellipsis;
  }
  .foot .act {
    transition:
      background-color var(--dur-fast) var(--ease),
      opacity var(--dur) var(--ease);
  }
  .foot .away {
    opacity: 0;
  }
</style>
