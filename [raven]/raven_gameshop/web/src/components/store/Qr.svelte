<script>
  import qrcode from "qrcode-generator";

  let { text, size = 320 } = $props();

  const drawn = $derived.by(() => {
    const code = qrcode(0, "M");
    code.addData(text);
    code.make();
    const n = code.getModuleCount();
    let path = "";
    for (let y = 0; y < n; y++) for (let x = 0; x < n; x++) if (code.isDark(y, x)) path += `M${x} ${y}h1v1h-1z`;
    return { n, path };
  });
</script>

<svg viewBox="-4 -4 {drawn.n + 8} {drawn.n + 8}" style="width:calc({size} * var(--u));height:calc({size} * var(--u))" shape-rendering="crispEdges" role="img" aria-label="QR">
  <rect x="-4" y="-4" width={drawn.n + 8} height={drawn.n + 8} fill="#fff" />
  <path d={drawn.path} fill="#05070c" />
</svg>

<style>
  svg {
    display: block;
    border-radius: calc(10 * var(--u));
  }
</style>
