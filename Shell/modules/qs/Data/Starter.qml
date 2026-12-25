pragma Singleton
import QtQuick 6.10
import Quickshell
import Quickshell.Io
import waku.services as S

// Starts apps in the background. waku's own launch waits for Windows, and until a slow program is up
// nothing in the shell moves: Start would stay on the screen, frozen. Shell.open does not wait. What
// it cannot start goes through waku after all.
//
// Clicking fast never opens something twice. `open` skips what was opened less than a second ago, and
// a pin that is still starting is left alone until its window is there.
//
// waku ranks search results by what it started itself, so what is started here is counted here too.
QtObject {
  id: root

  function open(target: string): void {
    if (!again(target))
      S.Shell.open(target);
  }
  function app(entry: var): void {
    if (again("app " + entry.id))
      return;
    count(entry.id);
    const target = entry.isStoreApp ? store(entry.aumid) : shortcut(entry.id);
    if (target !== "")
      S.Shell.open(target);
    else
      S.AppsService.launch(entry.id);
  }
  // Every click counts from the one before, so ten in a row are still one.
  property string _last: ""
  property double _lastAt: 0
  function again(what: string): bool {
    const now = Date.now();
    const same = what === _last && now - _lastAt < 1000;
    _last = what;
    _lastAt = now;
    return same;
  }

  // ---- pins on the taskbar, by waku's id
  property var starting: ({})            // ids that were clicked and have no window yet
  // `otherwise` starts it when it cannot be done here.
  function pin(id: string, otherwise: var): void {
    if (starting[id])
      return;
    starting = Object.assign({}, starting, { [id]: true });
    patience.restart();
    if (!openPin(id))
      otherwise();
  }
  // One more window of something that runs. `id` is its pin's or its button's, `entry` what Start knows of it.
  function another(id: string, entry: var): void {
    const link = String(TaskPins.pins[id]?.shortcut_path ?? "");
    if (link !== "" && exists(link))
      S.Shell.open(link);
    else if (entry && !entry.isStoreApp && shortcut(entry.id) !== "")
      S.Shell.open(shortcut(entry.id));
    else if (entry)
      entry.executeNew();
    else if (id.startsWith("path:"))
      S.Shell.open(id.slice(5));
  }
  function arrived(id: string): void {
    if (!starting[id])
      return;
    const next = Object.assign({}, starting);
    delete next[id];
    starting = next;
  }
  // Some programs never show a window, or take very long. After this you may try again.
  property Timer patience: Timer {
    interval: 6000
    onTriggered: root.starting = ({})
  }
  function openPin(id: string): bool {
    const link = String(TaskPins.pins[id]?.shortcut_path ?? "");
    const target = link !== "" ? (exists(link) ? link : "") : id.startsWith("aumid:") && id.includes("!") ? store(id.slice(6)) : "";
    if (target !== "")
      S.Shell.open(target);
    return target !== "";
  }
  function store(aumid: string): string {
    return aumid ? "shell:AppsFolder\\" + aumid : "";
  }
  // The id of an app is the place of its shortcut in the Start menu, yours or everybody's.
  function shortcut(id: string): string {
    return ["APPDATA", "ProgramData"].map(place => Quickshell.env(place) + "\\Microsoft\\Windows\\Start Menu\\Programs\\" + id.replace(/\//g, "\\") + ".lnk").find(exists) ?? "";
  }
  function exists(path: string): bool {
    probe.path = path;
    return probe.text() !== "";
  }
  property FileView probe: FileView {
    printErrors: false
    preload: false
    blockLoading: true
  }

  // ---- how much an app is used: one point each time, worth half after two weeks
  property var uses: ({})                // by id: { points, at }
  readonly property real halfLife: 14 * 24 * 3600 * 1000
  function points(id: string): real {
    const use = uses[id];
    return use ? use.points * Math.pow(0.5, (Date.now() - use.at) / halfLife) : 0;
  }
  function count(id: string): void {
    const next = Object.assign({}, uses);
    next[id] = { points: points(id) + 1, at: Date.now() };
    uses = next;
    file.setText(JSON.stringify(uses));
  }
  // Search results with the ones you use first, among those that fit the words equally well.
  function rank(found: var, query: string): var {
    const words = query.trim().toLowerCase();
    const fit = entry => {
      const name = entry.name.toLowerCase();
      return name === words ? 0 : name.startsWith(words) ? 1 : name.includes(" " + words) ? 2 : 3;
    };
    const out = [];
    let same = [];
    for (const entry of Array.from(found)) {
      if (same.length > 0 && fit(entry) !== fit(same[0])) {
        out.push(...same.sort((a, b) => points(b.id) - points(a.id)));
        same = [];
      }
      same.push(entry);
    }
    return out.concat(same.sort((a, b) => points(b.id) - points(a.id)));
  }
  property FileView file: FileView {
    path: Quickshell.env("LOCALAPPDATA") + "/waku/win11_uses.json"
    printErrors: false
    onLoaded: {
      try {
        const read = JSON.parse(text());
        if (read && typeof read === "object")
          root.uses = Object.assign({}, read, root.uses);
      } catch (e) {
        console.warn("win11: could not read how much apps are used:", e);
      }
    }
  }
}
