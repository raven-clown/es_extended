import { el, hint } from "./dom.js";
import { write } from "./markup.js";

// The key that opened the field may still be down
const EARLY_MS = 150;

export function createDialog(message, setup, send) {
  const { texts } = setup;
  const root = el("div", "view ask");
  const title = el("div", "at", root);
  const field = el(message.big ? "textarea" : "input", "af", root);
  field.spellcheck = false;
  field.autocomplete = "off";
  field.maxLength = message.big ? setup.letters.big : setup.letters.line;
  const line = el("div", "ae", root);
  const tip = el("span", "tip", line);
  const wrong = el("span", "wrong", line);
  if (message.big && setup.on.hints) hint(["Shift", "RETURN"], texts.line, tip);
  const foot = el("div", "ab", root);
  const cancel = el("button", "btn", foot, texts.cancel);
  const accept = el("button", "btn main r-go", foot, texts.accept);

  // A field nobody touched has no value at all, scripts tell that from an empty one
  let given = false;
  let since = 0;
  let fresh = false;
  let waiting = false;

  const value = () => (given ? field.value : undefined);
  const refuse = (name) => {
    line.classList.toggle("bad", Boolean(name));
    field.classList.toggle("bad", Boolean(name));
    if (name) wrong.textContent = texts[name] ?? name;
  };

  const submit = async () => {
    if (waiting) return;
    waiting = true;
    try {
      const answer = await send("submit", { id: message.id, value: value() });
      refuse(answer?.refused);
    } finally {
      waiting = false;
    }
  };
  const leave = () => send("cancel", { id: message.id, value: value() });

  accept.addEventListener("click", submit);
  cancel.addEventListener("click", leave);
  field.addEventListener("input", () => {
    given = true;
    refuse(null);
    send("change", { id: message.id, value: field.value });
  });

  const fillIn = (text) => {
    if (text === undefined || text === null) return;
    given = true;
    field.value = text;
  };

  const view = {
    root,
    set(next) {
      message = next;
      write(title, next.title, setup.on.colors);
      title.hidden = !next.title;
      fillIn(next.value);
    },
    // One line and many lines are not the same field
    fits: (next) => Boolean(next.big) === Boolean(message.big),
    again(next) {
      given = false;
      field.value = "";
      refuse(null);
      view.set(next);
    },
    refresh(change) {
      if (change.title !== undefined) write(title, change.title, setup.on.colors), (title.hidden = !change.title);
      fillIn(change.value);
    },
    focus() {
      since = performance.now();
      fresh = false;
      field.focus({ preventScroll: true });
    },
    key(event) {
      if (event.repeat && (!fresh || event.key === "Enter" || event.key === "Escape")) return event.preventDefault();
      if (!event.repeat) fresh = true;
      if (event.key === "Escape") {
        event.preventDefault();
        leave();
      } else if (event.key === "Enter" && !event.isComposing && document.activeElement?.tagName !== "BUTTON" && !(message.big && event.shiftKey)) {
        event.preventDefault();
        if (performance.now() - since > EARLY_MS) submit();
      }
    },
  };
  view.set(message);
  return view;
}
