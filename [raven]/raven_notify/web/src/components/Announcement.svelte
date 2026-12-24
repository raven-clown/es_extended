<script>
  import Banner from "./Banner.svelte";
  import Row from "./Row.svelte";
  import { colorOf } from "../lib/look.js";

  let { entry, setup, design } = $props();
</script>

<Row {entry} {design} color={colorOf(setup.kinds?.[entry.note.kind]?.color)} kind="banner {entry.note.style === 'line' ? 'strip' : ''}">
  <Banner note={entry.note} {design} run={entry.run} timeLine={setup.timeLine !== false} />
</Row>
