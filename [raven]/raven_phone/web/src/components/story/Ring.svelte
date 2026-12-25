<script>
  import Avatar from "../Avatar.svelte";
  // look: "new", "close", "seen" or nothing
  let { name = "", picture = null, size = 64, look = "" } = $props();
</script>

<i class="ring {look}" style:width="{size + (look ? 10 : 0)}px" style:height="{size + (look ? 10 : 0)}px"><Avatar {name} {picture} {size} /></i>

<style>
  .ring {
    display: grid;
    place-items: center;
    flex: none;
    border-radius: 50%;
    font-style: normal;
  }
  .new {
    background: linear-gradient(200deg, #5fd0ff, #0a94ee 45%, #0b55b8);
  }
  .close {
    background: linear-gradient(200deg, #8be8bd, #2fae78 45%, #14694f);
  }
  .seen {
    background: var(--line);
  }
  .new > :global(.av),
  .close > :global(.av),
  .seen > :global(.av) {
    outline: 2.5px solid var(--bg);
  }
</style>
