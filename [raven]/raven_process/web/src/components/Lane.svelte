<script>
  let { w } = $props();
</script>

<i style="--w:{w}"></i>

<style>
  i {
    position: relative;
    flex: none;
    width: calc(var(--w) * var(--k));
    height: calc(2.5 * var(--k));
    border-radius: 9px;
    background: linear-gradient(90deg, rgba(var(--accent-rgb), 0), var(--accent) calc(100% - 7 * var(--k)), transparent calc(100% - 7 * var(--k)));
  }
  i::after {
    content: "";
    position: absolute;
    right: 0;
    top: 50%;
    border: solid transparent;
    border-width: calc(4 * var(--k)) 0 calc(4 * var(--k)) calc(8 * var(--k));
    border-left-color: var(--accent);
    transform: translateY(-50%);
  }
</style>
