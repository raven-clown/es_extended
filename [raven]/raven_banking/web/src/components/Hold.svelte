<script>
  let { seconds, disabled = false, label, begin, finish, early } = $props();

  let held = $state(false);
  let full = $state(false);
  let turn = 0;
  let timer = 0;

  async function press() {
    if (disabled || held) return;
    const mine = ++turn;
    held = true;
    const time = new Promise((done) => {
      timer = setTimeout(() => {
        if (mine === turn) full = true;
        done();
      }, seconds * 1000);
    });
    const go = await begin();
    if (mine !== turn) return;
    if (go) {
      await time;
      if (mine !== turn) return;
      await finish();
    }
    stop();
  }

  function stop() {
    clearTimeout(timer);
    turn += 1;
    held = full = false;
  }

  function release() {
    if (!held || full) return;
    stop();
    early();
  }

  function down(e) {
    if (e.button !== 0) return;
    e.currentTarget.setPointerCapture(e.pointerId);
    press();
  }

  const isKey = (e) => e.key === "Enter" || e.key === " ";

  function onkeydown(e) {
    if (!isKey(e)) return;
    e.preventDefault();
    if (!e.repeat) press();
  }

  function onkeyup(e) {
    if (!isKey(e)) return;
    e.preventDefault();
    release();
  }
</script>

<button
  type="button"
  class="act hold"
  class:held
  class:full
  style="--time:{seconds}s"
  disabled={disabled && !held}
  onpointerdown={down}
  onpointerup={release}
  onpointercancel={release}
  onblur={release}
  {onkeydown}
  {onkeyup}
  oncontextmenu={(e) => e.preventDefault()}
>
  <span>{label}</span>
  <span class="fill" aria-hidden="true">{label}</span>
</button>

<style>
  .hold {
    position: relative;
    flex: 1 1 0;
    min-width: 0;
    height: calc(46 * var(--u));
    overflow: hidden;
    font-size: calc(15 * var(--u));
    touch-action: none;
  }
  .hold:not(:disabled) {
    background: rgba(var(--accent-rgb), 0.2);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--accent-line);
  }
  .hold:hover:not(:disabled) {
    background-color: rgba(var(--accent-rgb), 0.28);
  }
  .fill {
    position: absolute;
    inset: 0;
    display: grid;
    place-items: center;
    border-radius: inherit;
    background: var(--accent);
    color: #061420;
    clip-path: inset(0 100% 0 0);
    transition: clip-path var(--dur) var(--ease);
  }
  .held .fill {
    clip-path: inset(0 0 0 0);
    transition: clip-path var(--time) linear;
  }
  @media (prefers-reduced-motion: reduce) {
    .fill,
    .held .fill {
      transition: none;
    }
    .held:not(.full) .fill {
      opacity: 0.45;
    }
  }
</style>
