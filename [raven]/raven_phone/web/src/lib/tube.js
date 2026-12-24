// Plays the sound of a clip with the player of the site, in a frame nobody sees. It is spoken to with messages, nothing of the site
// runs in this page
const PLAYING = 1;
const PAUSED = 2;
const ENDED = 0;
const GIVE_UP = 15000;

let template = "";
export const setPlayer = (address) => (template = address);

function real({ onplay, onpause, onend, ontime, onbad }) {
  const { origin } = new URL(template.replace("%s", ""));
  let frame = null;
  let ready = false;
  let waits = [];
  let loud = 0;
  let hello = null;
  let late = null;

  const post = (message) => frame?.contentWindow?.postMessage(JSON.stringify({ ...message, id: 1, channel: "widget" }), origin);
  const call = (func, ...args) => {
    if (ready) post({ event: "command", func, args });
    else waits.push([func, args]);
  };
  const watch = () => {
    clearTimeout(late);
    late = setTimeout(() => onbad("song_away"), GIVE_UP);
  };
  function hear(e) {
    if (!frame || e.source !== frame.contentWindow || e.origin !== origin) return;
    let data;
    try {
      data = typeof e.data === "string" ? JSON.parse(e.data) : e.data;
    } catch {
      return;
    }
    if (!data) return;
    if (!ready && ["onReady", "initialDelivery", "infoDelivery"].includes(data.event)) {
      ready = true;
      clearInterval(hello);
      const calls = waits;
      waits = [];
      post({ event: "command", func: "unMute", args: [] });
      calls.forEach(([func, args]) => call(func, ...args));
    }
    if (data.event === "onError") {
      clearTimeout(late);
      return onbad("song_none");
    }
    const info = data.info;
    if (data.event !== "infoDelivery" || !info) return;
    if (typeof info.currentTime === "number") ontime(info.currentTime, info.duration || 0);
    if (info.playerState === PLAYING) {
      clearTimeout(late);
      onplay();
    } else if (info.playerState === PAUSED) onpause();
    else if (info.playerState === ENDED) onend();
  }

  return {
    load(id, start) {
      watch();
      if (frame) return call("loadVideoById", id, start);
      frame = document.createElement("iframe");
      const own = encodeURIComponent(location.origin);
      frame.src = `${template.replace("%s", id)}?enablejsapi=1&origin=${own}&autoplay=1&controls=0&disablekb=1&fs=0&playsinline=1&rel=0&iv_load_policy=3&start=${Math.floor(start)}`;
      frame.allow = "autoplay; encrypted-media";
      frame.referrerPolicy = "strict-origin-when-cross-origin";
      frame.tabIndex = -1;
      frame.setAttribute("aria-hidden", "true");
      frame.style.cssText = "position:fixed;right:0;bottom:0;width:200px;height:200px;border:0;opacity:0;pointer-events:none;z-index:-1";
      window.addEventListener("message", hear);
      hello = setInterval(() => post({ event: "listening" }), 250);
      document.body.append(frame);
      call("setVolume", loud);
    },
    play: () => call("playVideo"),
    pause() {
      clearTimeout(late);
      call("pauseVideo");
    },
    seek: (to) => call("seekTo", to, true),
    volume(value) {
      const next = Math.round(Math.min(1, Math.max(0, value)) * 100);
      if (next === loud) return;
      loud = next;
      if (frame) call("setVolume", next);
    },
    close() {
      clearTimeout(late);
      clearInterval(hello);
      window.removeEventListener("message", hear);
      frame?.remove();
      frame = null;
      ready = false;
      waits = [];
    },
  };
}

let make = real;
// The browser without the site brings its own
export const setTube = (own) => (make = own);
export const tube = (on) => make({ onplay() {}, onpause() {}, onend() {}, ontime() {}, onbad() {}, ...on });
