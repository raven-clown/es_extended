<script>
  let { need, score, tone, mirror = false, size = 22 } = $props();
</script>

<span class="pips" class:mirror style="--tone:{tone};--s:{Math.min(size, 260 / need)}">{#each Array.from({ length: need }) as _, i (i)}<i class:on={i < score}></i>{/each}</span>

<style>
  .pips {
    display: flex;
    gap: calc(var(--s) * 0.72 * var(--u));
    padding: calc(var(--s) * 0.22 * var(--u));
  }
  .mirror {
    flex-direction: row-reverse;
  }
  i {
    width: calc(var(--s) * var(--u));
    height: calc(var(--s) * var(--u));
    background: rgba(8, 12, 20, 0.6);
    box-shadow: inset 0 0 0 calc(2 * var(--u)) rgba(255, 255, 255, 0.42);
    transform: rotate(45deg);
  }
  .on {
    background: var(--tone);
    box-shadow: inset 0 0 0 calc(2 * var(--u)) #fff;
  }
</style>
