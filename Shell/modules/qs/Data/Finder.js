.pragma library
// What the search field finds besides apps.

const pages = [
  ["Appearance", "shell:look", "palette", "shell settings look style theme dark light mode accent color colour transparent animations text size media player shutdown menu start button"],
  ["Taskbar", "shell:taskbar", "desktop", "centre center left previews size badges microphone camera indicator"],
  ["Start and search", "shell:start", "all-apps", "recent files folders web engine google phone link mobile"],
  ["Quick settings", "shell:quick", "bell", "notifications tiles messages do not disturb"],
  ["Date and time", "shell:clock", "calendar", "clock calendar seconds week numbers 24 hour"],
  ["Sound", "shell:sound", "volume-3", "volume output input speakers headphones microphone mixer apps popup"],
  ["Network and Bluetooth", "shell:network", "wifi-4", "wifi wi-fi vpn connect pair"],
  ["Power and display", "shell:power", "power", "screen brightness awake performance battery"],
  ["Change wallpaper", "shell:picker", "picture", "wallpaper picker background desktop"],
  ["Wallpaper", "shell:wallpaper", "picture", "background desktop slideshow"],
  ["System", "shell:system", "task-manager", "shell settings reset undo device version waku start with windows performance"],
  ["Bluetooth & devices", "bluetooth", "bluetooth", "headphones mouse pair"],
  ["Network & internet", "network", "wifi-4", "wifi ethernet internet"],
  ["Display", "display", "desktop", "screen resolution scale refresh rate hdr monitor"],
  ["Windows sound settings", "sound", "volume-3", "audio speakers microphone output input"],
  ["Volume mixer", "apps-volume", "volume-2", "app sound"],
  ["Notifications", "notifications", "bell", "alerts"],
  ["Power", "powersleep", "power", "sleep screen battery"],
  ["Storage", "storagesense", "folder", "disk space clean drive"],
  ["Installed apps", "appsfeatures", "all-apps", "uninstall remove programs"],
  ["Default apps", "defaultapps", "all-apps", "browser open with"],
  ["Startup apps", "startupapps", "all-apps", "autostart boot"],
  ["Personalization", "personalization", "palette", "theme personalisation"],
  ["Background", "personalization-background", "picture", "wallpaper"],
  ["Colors", "colors", "palette", "accent dark light mode colours"],
  ["Windows Update", "windowsupdate", "refresh", "updates"],
  ["Mouse", "mousetouchpad", "settings", "pointer speed"],
  ["Keyboard", "typing", "settings", "typing language"],
  ["Date & time", "dateandtime", "calendar", "clock timezone"],
  ["Night light", "nightlight", "brightness", "blue warm"],
  ["About this PC", "about", "desktop", "system specs name version"]
];

// Every word of the query must start a word of the name or its keywords.
function matches(words, text) {
  const parts = text.toLowerCase().split(/[^a-z0-9]+/);
  return words.every(w => parts.some(p => p.startsWith(w)));
}

function settings(query) {
  const words = query.toLowerCase().trim().split(/\s+/);
  return pages.filter(p => matches(words, p[0] + " " + p[3])).slice(0, 3).map(p => ({ id: "set:" + p[1], name: p[0], kind: "Settings", glyph: p[2], page: p[1] }));
}

function named(query, list, kind) {
  const q = query.toLowerCase().trim();
  return q.length < 2 ? [] : list.filter(x => x.name.toLowerCase().includes(q)).slice(0, 3).map(x => Object.assign({ kind: kind }, x));
}

// Sums: + - * / ^ %, brackets and decimals. Read by hand, never run as code.
function sum(text) {
  const s = text.replace(/^=/, "").replace(/,/g, ".").replace(/[x\u00d7]/g, "*").replace(/\u00f7/g, "/").replace(/\s+/g, "");
  if (/^\d+[-\/]\d+[-\/]\d+$/.test(s))
    return null;               // a date
  if (!/^[-+*/^%().\d]+$/.test(s) || !/\d/.test(s) || !(text.startsWith("=") || /\d[)%]*[-+*/^]/.test(s)))
    return null;
  let i = 0;
  function atom() {
    if (s[i] === "-") {
      i++;
      return -power();
    }
    if (s[i] === "+") {
      i++;
      return power();
    }
    if (s[i] === "(") {
      i++;
      const v = plus();
      if (s[i++] !== ")")
        throw new Error("bracket");
      return v;
    }
    const m = /^(\d+\.?\d*|\.\d+)/.exec(s.slice(i));
    if (!m)
      throw new Error("number");
    i += m[0].length;
    return Number(m[0]);
  }
  function percent() {
    let v = atom();
    while (s[i] === "%") {
      i++;
      v /= 100;
    }
    return v;
  }
  function power() {
    const v = percent();
    if (s[i] !== "^")
      return v;
    i++;
    return Math.pow(v, power());
  }
  function times() {
    let v = power();
    while (s[i] === "*" || s[i] === "/")
      v = s[i++] === "*" ? v * power() : v / power();
    return v;
  }
  function plus() {
    let v = times();
    while (s[i] === "+" || s[i] === "-")
      v = s[i++] === "+" ? v + times() : v - times();
    return v;
  }
  try {
    const v = plus();
    return i === s.length && isFinite(v) ? String(Number(v.toPrecision(12))) : null;
  } catch (e) {
    return null;
  }
}
