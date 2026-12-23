const SVG = "http://www.w3.org/2000/svg";

const PATHS = {
  radio:
    "M8.500 8.500h7A1.500 1.500 0 0 1 17 10v9.500a1.500 1.500 0 0 1-1.500 1.500h-7A1.500 1.500 0 0 1 7 19.500V10a1.500 1.500 0 0 1 1.500-1.500zM9.500 8.500V3M10 12h4M10 15.500h.01M14 15.500h.01M10 18h.01M14 18h.01",
  person: "M12 11.500a3.500 3.500 0 1 0 0-7 3.500 3.500 0 0 0 0 7zM5 20c.4-3.400 3.300-5.500 7-5.500s6.600 2.100 7 5.500",
  minus: "M6 12h12",
  plus: "M12 6v12M6 12h12",
};

export function el(tag, name, parent, text) {
  const node = document.createElement(tag);
  if (tag === "button") node.type = "button";
  if (name) node.className = name;
  if (text !== undefined) node.textContent = text;
  if (parent) parent.append(node);
  return node;
}

export function icon(name) {
  const svg = document.createElementNS(SVG, "svg");
  svg.setAttribute("viewBox", "0 0 24 24");
  svg.setAttribute("class", `icon ${name}`);
  const path = document.createElementNS(SVG, "path");
  path.setAttribute("d", PATHS[name]);
  svg.append(path);
  return svg;
}

export const number = (value, fallback) =>
  value === null || value === undefined || value === "" || !Number.isFinite(Number(value)) ? fallback : Number(value);

export const fill = (text, ...values) => values.reduce((out, value) => out.replace(/%[sd]/, () => String(value)), String(text ?? ""));
