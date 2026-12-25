// A button that has to be held. It asks the server on the way down and sends on its own once the time is up
export function holder({ seconds, begin, finish, early, show }) {
  let turn = 0;
  let timer = 0;
  let held = false;
  let full = false;

  function set(nowHeld, nowFull) {
    held = nowHeld;
    full = nowFull;
    show(held, full);
  }

  function stop() {
    clearTimeout(timer);
    turn += 1;
    set(false, false);
  }

  async function press() {
    if (held) return;
    const mine = ++turn;
    set(true, false);
    const time = new Promise((done) => {
      timer = setTimeout(() => {
        if (mine === turn) set(true, true);
        done();
      }, seconds() * 1000);
    });
    const go = await begin();
    if (mine !== turn) return;
    if (go) {
      await time;
      if (mine !== turn) return;
      await finish();
      if (mine !== turn) return;
    }
    stop();
  }

  function release() {
    if (!held || full) return;
    stop();
    early();
  }

  return { press, release, stop };
}
