<script>
  import { ui } from "../lib/state.svelte.js";
  import { actionAllowed, favOf, boundOf, fillIn, formatAmount, priceText, sc } from "../lib/items.js";
  import Menu from "./Menu.svelte";

  let { onaction } = $props();

  const item = $derived(ui.menu?.item);
  const at = $derived(ui.menu ? { x: ui.menu.x, y: ui.menu.y } : null);

  function amounts(it) {
    if (it.type === "weapon") return null;
    const n = Math.floor(Number(it.count) || 0);
    if (n <= 1) return null;
    const steps = it.type === "accounts" ? [100, 1000, 10000] : [1, 10, 100];
    const list = steps.filter((v) => v < n).map((v) => ({ value: v, label: formatAmount(it, v) }));
    list.push({ value: n, label: "All", hint: formatAmount(it, n) });
    list.push({ value: "custom", label: "Other amount" });
    return list;
  }

  const rows = $derived.by(() => {
    if (!item) return [];
    const t = ui.config.locale;
    const fav = ui.favorites.includes(favOf(item));
    const bound = boundOf(ui.bound, item);
    const steps = amounts(item);
    const works = (ui.menu.works || []).map((w) => {
      const price = priceText(w.price);
      const why = price ? fillIn(t.work_need, price) : t.work_free;
      return { id: w.how, icon: w.how, label: t[w.how], hint: fillIn(t.work_after, w.left), note: w.ok ? price || t.work_free : why, why, disabled: !w.ok, ok: true };
    });
    return [
      { id: "use", icon: "use", label: sc(t.use), ok: actionAllowed(ui.config, "use", item) },
      ...works,
      { id: "give", icon: "send", label: sc(t.give), children: steps, ok: actionAllowed(ui.config, "give", item) && (!bound || bound.give) },
      { id: "drop", icon: "drop", label: sc(t.drop), children: steps, ok: actionAllowed(ui.config, "drop", item) && (!bound || bound.drop) },
      { id: "favorite", icon: fav ? "star-fill" : "star", label: sc(fav ? t.unfavorite : t.favorite), ok: true },
    ].filter((b) => b.ok);
  });

  let held = null;
  $effect(() => {
    if (item) held = item;
  });
</script>

<Menu {at} {rows} onselect={(id, value) => held && onaction(id, held, value)} />
