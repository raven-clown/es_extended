<script>
  // A key. With hold a line runs around it while the key is down, with fill it runs by itself. Both are ms
  // turn starts the line over when it changes
  let { label, hold = 0, fill = 0, down = false, turn } = $props();
</script>

<span class="cap" class:ringed={hold || fill} class:down style={hold || fill ? `--length:${hold || fill}ms` : ""}
  >{label}{#if hold || fill}{#key turn}<svg class="around" class:running={fill} aria-hidden="true"
        ><rect class="rail" pathLength="1" /><rect class="run" pathLength="1" /></svg
      >{/key}{/if}</span
>
