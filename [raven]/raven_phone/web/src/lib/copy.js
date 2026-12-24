export function copyText(value) {
  const box = document.createElement("textarea");
  box.value = value;
  document.body.append(box);
  box.select();
  document.execCommand("copy");
  box.remove();
}
