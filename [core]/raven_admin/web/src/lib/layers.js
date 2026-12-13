const stack = [];

export function pushLayer(close) {
  stack.push(close);
  return () => {
    const i = stack.lastIndexOf(close);
    if (i >= 0) stack.splice(i, 1);
  };
}

export function closeTopLayer() {
  const top = stack[stack.length - 1];
  if (!top) return false;
  top();
  return true;
}
