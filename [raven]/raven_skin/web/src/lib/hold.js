import { pace } from "./rules.js";

// Calls run(step, held) at once, and again and again while the button is held. The keyboard repeats on its own
export function hold(node, run) {
  let timer = 0;
  let steps = 0;

  const stop = () => {
    clearTimeout(timer);
    window.removeEventListener("pointerup", stop);
    window.removeEventListener("pointercancel", stop);
    window.removeEventListener("blur", stop);
  };

  function again() {
    const next = pace(steps);
    timer = setTimeout(() => {
      if (node.disabled || !node.isConnected) return stop();
      steps += 1;
      run(next.step, true);
      again();
    }, next.wait);
  }

  function press(e) {
    if (e.button !== 0 || node.disabled) return;
    stop();
    steps = 0;
    run(1, false);
    window.addEventListener("pointerup", stop);
    window.addEventListener("pointercancel", stop);
    window.addEventListener("blur", stop);
    again();
  }

  const key = (e) => {
    if (e.detail === 0) run(1, false);
  };

  node.addEventListener("pointerdown", press);
  node.addEventListener("click", key);
  return {
    update: (next) => (run = next),
    destroy() {
      stop();
      node.removeEventListener("pointerdown", press);
      node.removeEventListener("click", key);
    },
  };
}
