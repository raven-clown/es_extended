let el;
let timer;
let owner = null;

function ensure() {
  if (!el) {
    el = document.createElement("div");
    el.className = "tip";
    el.setAttribute("role", "tooltip");
    document.body.appendChild(el);
  }
  return el;
}

function place(node) {
  const r = node.getBoundingClientRect();
  const half = el.offsetWidth / 2;
  const left = Math.min(window.innerWidth - half - 6, Math.max(half + 6, r.left + r.width / 2));
  const below = r.top < el.offsetHeight + 16;
  el.classList.toggle("below", below);
  el.style.left = `${left}px`;
  el.style.top = `${below ? r.bottom : r.top}px`;
}

function show(node, text) {
  ensure();
  el.textContent = text;
  owner = node;
  place(node);
  el.classList.add("on");
}

function hide(node) {
  clearTimeout(timer);
  if (el && (!node || owner === node)) {
    el.classList.remove("on");
    owner = null;
  }
}

export function tip(node, text) {
  let value = text;
  const enter = () => {
    if (!value) return;
    clearTimeout(timer);
    timer = setTimeout(() => node.isConnected && show(node, value), 280);
  };
  const leave = () => hide(node);
  node.addEventListener("pointerenter", enter);
  node.addEventListener("pointerleave", leave);
  node.addEventListener("pointerdown", leave);
  return {
    update(v) {
      value = v;
      if (owner === node) {
        if (v) {
          el.textContent = v;
          place(node);
        } else hide(node);
      }
    },
    destroy() {
      hide(node);
      node.removeEventListener("pointerenter", enter);
      node.removeEventListener("pointerleave", leave);
      node.removeEventListener("pointerdown", leave);
    },
  };
}
