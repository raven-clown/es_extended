<script>
  import { ui } from "../lib/state.svelte.js";
  import { sc } from "../lib/items.js";
  import Menu from "./Menu.svelte";

  let { onaction } = $props();

  const k = $derived(ui.keyMenu?.k);
  const at = $derived(ui.keyMenu ? { x: ui.keyMenu.x, y: ui.keyMenu.y } : null);

  const rows = $derived.by(() => {
    if (!k) return [];
    const t = ui.config.locale;
    const out = [{ id: "give", icon: "send", label: sc(t.key_give), disabled: !k.give, why: k.giveWhy }];
    if (k.role === "owner" && ui.keys?.rent?.enabled) out.push({ id: "rent", icon: "clock", label: sc(t.key_rent), disabled: !k.rent, why: k.rentWhy });
    out.push({ id: "info", icon: "info", label: sc(t.key_info) });
    return out;
  });

  let held = null;
  $effect(() => {
    if (k) held = k;
  });
</script>

<Menu {at} {rows} onselect={(id) => held && onaction(id, held)} />
