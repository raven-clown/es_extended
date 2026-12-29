import { el, units } from "./dom.js";

// A script often closes one menu and opens the next a moment later. Until then the frame waits
const WAIT_MS = 50;

// The panel at one place of the screen. Menus of the same place and width share it, their pages slide in it
export function createFrame(parent, menu, setup) {
  const place = el("div", "place", parent);
  place.dataset.align = menu.align;
  place.dataset.kind = menu.kind;
  const margin = setup.margin.places?.[menu.align] ?? setup.margin;
  place.style.padding = `${units(margin.y)} ${units(margin.x)}`;
  const panel = el("div", menu.kind === "default" ? "fr off" : `fr r-win ${menu.kind === "dialog" ? "r-cap" : "r-lit"} off`, place);
  panel.style.width = units(menu.width);
  const views = el("div", "views", el("div", "in", panel));
  const long = (ms) => (setup.still() ? 0 : ms * setup.motion);

  let current = null;
  let gone = true;
  let waiting = 0;
  let closing = 0;

  const size = () => {
    if (current) views.style.height = `${current.height?.() ?? current.root.offsetHeight}px`;
  };
  const quiet = (work) => {
    panel.classList.add("still");
    work();
    panel.offsetHeight;
    panel.classList.remove("still");
  };

  const frame = {
    panel,
    get current() {
      return current;
    },
    show(view, forward) {
      clearTimeout(waiting);
      clearTimeout(closing);
      waiting = closing = 0;
      const last = current;
      if (last !== view) {
        current = view;
        if (gone || !last) {
          views.replaceChildren();
          quiet(() => {
            view.root.classList.remove("next", "past");
            views.append(view.root);
            size();
          });
        } else {
          // One that is still on its way out turns around where it is
          if (view.root.parentNode !== views) {
            quiet(() => {
              view.root.classList.toggle("next", forward);
              view.root.classList.toggle("past", !forward);
              views.append(view.root);
            });
          }
          last.root.classList.add(forward ? "past" : "next");
          view.root.classList.remove("next", "past");
          setTimeout(() => {
            if (last !== current) last.root.remove();
          }, long(280));
        }
        view.shown?.();
      }
      size();
      gone = false;
      place.classList.add("on");
      panel.offsetHeight;
      panel.classList.remove("off", "closing");
    },
    hide(now) {
      if (gone || waiting || closing) return;
      const leave = () => {
        waiting = 0;
        panel.classList.add("off", "closing");
        closing = setTimeout(() => {
          closing = 0;
          gone = true;
          current = null;
          place.classList.remove("on");
          views.replaceChildren();
        }, long(160));
      };
      // At once and in the same picture, or a covered menu would flash with every refresh
      if (now) return leave();
      waiting = setTimeout(leave, WAIT_MS);
    },
    size,
  };
  return frame;
}
