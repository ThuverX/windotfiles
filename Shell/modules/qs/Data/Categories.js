.pragma library
// Windows sorts apps with data from the Store. There is no public source for that, so this goes by
// name. Move an app by adding a word of its name to a row; the first row that matches wins.
const rules = [
  ["Developer Tools", ["visual studio", "code", "git", "terminal", "powershell", "command prompt", "python", "node", "docker", "ghidra", "ida ", "x64dbg", "cmake", "qt ", "unity", "unreal", "wsl", "debug", "sdk", "android studio", "hex", "renderdoc"]],
  ["Games", ["steam", "epic games", "xbox", "minecraft", "game", "gog", "battle.net", "riot", "dolphin", "rpcs3", "pcsx", "emulator", "solitaire", "itch"]],
  ["Creativity", ["photoshop", "after effects", "premiere", "illustrator", "blender", "paint", "photos", "figma", "krita", "gimp", "audacity", "reaper", "fl studio", "ableton", "clipchamp", "bridge", "quixel", "substance", "camera", "sharex", "davinci"]],
  ["Entertainment", ["spotify", "vlc", "media player", "netflix", "youtube", "movies", "music", "mpv", "foobar", "itunes", "obs", "plex"]],
  ["Social", ["discord", "whatsapp", "telegram", "signal", "slack", "teams", "zoom", "skype", "phone link", "messenger", "instagram"]],
  ["Productivity", ["word", "excel", "powerpoint", "outlook", "onenote", "office", "notion", "obsidian", "chrome", "edge", "firefox", "brave", "mail", "calendar", "notepad", "to do", "acrobat", "claude", "libreoffice", "sticky notes", "drive"]],
  ["Utilities & Tools", ["settings", "calculator", "clock", "explorer", "task manager", "7-zip", "winrar", "control panel", "snipping", "security", "powertoys", "nvidia", "amd ", "realtek", "registry", "disk", "defrag", "event viewer", "services", "system", "cleanup", "monitor", "driver", "magnifier", "narrator", "keyboard", "voice", "remote desktop", "store", "get help", "weather", "maps", "file"]]
];

function push(map, key, app) {
  if (!map[key])
    map[key] = [];
  map[key].push(app);
}

function of(name) {
  const n = " " + String(name).toLowerCase() + " ";
  for (const [label, words] of rules)
    if (words.some(w => n.includes(w)))
      return label;
  return "Other";
}

// As Windows does: a category needs three apps, smaller ones go to Other, and Other comes last.
function group(apps) {
  const map = {};
  for (const app of apps)
    push(map, of(app.name), app);
  let other = map["Other"] ?? [];
  const out = [];
  for (const [label] of rules) {
    const list = map[label] ?? [];
    if (list.length >= 3)
      out.push({ label: label, apps: list });
    else
      other = other.concat(list);
  }
  out.sort((a, b) => b.apps.length - a.apps.length);
  if (other.length > 0)
    out.push({ label: "Other", apps: other });
  return out;
}

function letters(apps) {
  const map = {};
  for (const app of apps) {
    const c = app.name.charAt(0).toUpperCase();
    push(map, /[A-Z]/.test(c) ? c : "#", app);
  }
  return Object.keys(map).sort().map(k => ({ label: k, apps: map[k] }));
}
