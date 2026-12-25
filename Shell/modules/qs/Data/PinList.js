.pragma library
// The pins of the taskbar that your devices share. A pin is { id, shortcut, entry }: what waku calls the app and
// where its shortcut is can differ from one device to the next, its place in the Start menu does not.

function plain(name) {
  return String(name ?? "").toLowerCase().replace(/[^\p{L}\p{N}]/gu, "");
}
// What the shortcut is called, for a pin whose place in Start is not known
function called(pin) {
  return String(pin.entry || pin.shortcut || "").replace(/^.*[\\\/]/, "").replace(/\.lnk$/i, "");
}
function same(a, b) {
  return a.id.toLowerCase() === b.id.toLowerCase() || (!!a.entry && a.entry === b.entry) || (plain(called(a)) !== "" && plain(called(a)) === plain(called(b)));
}
function has(list, pin) {
  return list.some(other => same(other, pin));
}

// The shared list after a change here. `local` is what is pinned on this device, `known` what of the shared list was
// before that. What is not on this device because the app is not there stays, in the place it had.
function join(shared, local, known) {
  const kept = shared.filter(pin => has(local, pin) || !has(known, pin));
  const out = local.map(pin => kept.find(other => same(other, pin)) ?? pin);
  kept.forEach((pin, i) => {
    if (has(local, pin))
      return;
    const before = kept.slice(0, i).reverse().map(other => out.findIndex(o => same(o, other))).find(at => at >= 0);
    out.splice((before ?? -1) + 1, 0, pin);
  });
  return out;
}

// The ids of `local` in the order of the shared list, the unknown ones last
function order(shared, local) {
  const place = pin => {
    const at = shared.findIndex(other => same(other, pin));
    return at < 0 ? shared.length : at;
  };
  return local.map((pin, i) => ({ id: pin.id, at: place(pin), i: i })).sort((a, b) => a.at - b.at || a.i - b.i).map(pin => pin.id);
}

// What the file held until 25 December 2026: a copy of waku's own
function fromCopy(values) {
  return (values.pinned_order ?? []).map(id => {
    const pin = values.pinned_apps?.[id] ?? {};
    return { id: id, shortcut: pin.shortcut_path ?? "", entry: pin.entry ?? "" };
  });
}
