<script>
  import Picture from "./Picture.svelte";
  import { ui } from "../lib/state.svelte.js";
  import { labelOf, picturesOf } from "../lib/rules.js";

  let { thing, srcs = null, eager = false } = $props();
</script>

<Picture {eager} srcs={srcs ?? picturesOf(thing, ui.images)} label={labelOf(thing, ui.names)} glyph={thing.kind === "account" ? (ui.icons[thing.name] ?? "cash") : thing.kind === "custom" ? (ui.customs[thing.name]?.icon ?? "star") : null} />
