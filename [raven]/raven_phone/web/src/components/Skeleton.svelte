<script>
  import { leave } from "../lib/motion.js";

  // top is the room above it, for a title that comes with the rows
  let { rows = 6, height = 56, columns = 1, top = 0 } = $props();
</script>

<div class="wait" out:leave={{}} style:margin-top="{top}px" style:grid-template-columns="repeat({columns}, 1fr)" style:gap="{columns > 1 ? 3 : 1}px" aria-hidden="true">
  {#each { length: rows } as _, i (i)}<i style:height="{height}px" style:animation-delay="{i * 60}ms"></i>{/each}
</div>

<style>
  .wait {
    display: grid;
    border-radius: 20px;
    overflow: hidden;
    animation: come 200ms var(--ease) 120ms backwards;
  }
  i {
    background: var(--card);
    animation: wait 1000ms ease-in-out infinite;
  }
  @keyframes come {
    from {
      opacity: 0;
    }
  }
  @keyframes wait {
    50% {
      opacity: 0.5;
    }
  }
</style>
