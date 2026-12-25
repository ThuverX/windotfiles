.pragma library
// What happens when somebody else changed a file of ours too: git, or you in an editor.

function same(a, b) {
  return JSON.stringify(a) === JSON.stringify(b);
}
function isObject(value) {
  return typeof value === "object" && value !== null && !Array.isArray(value);
}

// The values in a file: { values, conflict }, or null when nobody can read it. A file git could not merge holds both
// versions of some lines. Each version is a whole file again without the lines of the other, so both are read and
// put together: nothing that was in either list is lost, and of a single value yours counts.
function read(text) {
  const parse = part => {
    try {
      const values = JSON.parse(part);
      return isObject(values) ? values : null;
    } catch (e) {
      return null;
    }
  };
  const plain = parse(text);
  if (plain)
    return { values: plain, conflict: false };
  const lines = /^<{7}[^\n]*\n([\s\S]*?)(?:^\|{7}[^\n]*\n[\s\S]*?)?^={7}[^\n]*\n([\s\S]*?)^>{7}[^\n]*\n?/gm;
  if (!lines.test(text))
    return null;
  const ours = parse(text.replace(lines, "$1")), theirs = parse(text.replace(lines, "$2"));
  return ours && theirs ? { values: join(ours, theirs), conflict: true } : ours || theirs ? { values: ours ?? theirs, conflict: true } : null;
}
function join(ours, theirs) {
  if (Array.isArray(ours) && Array.isArray(theirs))
    return ours.concat(theirs.filter(value => !ours.some(own => same(own, value))));
  if (!isObject(ours) || !isObject(theirs))
    return ours;
  const out = Object.assign({}, theirs, ours);
  for (const key of Object.keys(ours))
    if (key in theirs)
      out[key] = join(ours[key], theirs[key]);
  return out;
}

// Both sides changed `base` meanwhile. Whatever only one of them touched is as that one has it; of what both
// touched, lists are put together and for the rest `mine` counts.
function merge(base, mine, theirs) {
  const out = {};
  for (const key of new Set(Object.keys(theirs).concat(Object.keys(mine)))) {
    const from = same(mine[key], base[key]) ? theirs : same(theirs[key], base[key]) ? mine : null;
    if (from === null)
      out[key] = Array.isArray(mine[key]) && Array.isArray(theirs[key]) ? lists(base[key] ?? [], mine[key], theirs[key])
        : isObject(mine[key]) && isObject(theirs[key]) ? merge(isObject(base[key]) ? base[key] : {}, mine[key], theirs[key]) : mine[key];
    else if (key in from)
      out[key] = from[key];
  }
  return out;
}
function lists(base, mine, theirs) {
  const has = (list, value) => list.some(other => same(other, value));
  return mine.filter(value => has(theirs, value) || !has(base, value)).concat(theirs.filter(value => !has(mine, value) && !has(base, value)));
}

// Always in the same order and one thing on a line, so that git sees only what really changed.
function write(values) {
  const out = {};
  for (const key of Object.keys(values).sort())
    out[key] = values[key];
  return JSON.stringify(out, null, 2) + "\n";
}
