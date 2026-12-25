pragma Singleton
pragma ComponentBehavior: Bound
import QtQuick 6.10
import Quickshell
import Quickshell.Io
import waku.services as S
import qs.Commons
import "PinList.js" as PinList

// What is pinned to the taskbar. waku keeps that in taskbar_pinned.json, but can only pin an app that
// has a window; this adds apps from Start to the same file. waku reads the file again when something is
// pinned or unpinned, which Taskbar/PinKeeper.qml sees to.
//
// Your devices share a list of pins too, in settings\win11_taskbar.json; see further down.
QtObject {
  id: root
  property var pins: ({})                // by waku's id of the app: { title, shortcut_path, entry }
  property var order: []
  signal changed
  signal unpinAsked(string id)

  // The pin of an app from Start, or ""
  function pinOf(entry: var): string {
    const shortcut = "\\programs\\" + String(entry.id).replace(/\//g, "\\").toLowerCase() + ".lnk";
    return order.find(id => {
      const pin = pins[id] ?? {};
      return pin.entry === entry.id || (entry.aumid && id === "aumid:" + entry.aumid) || String(pin.shortcut_path ?? "").toLowerCase().endsWith(shortcut);
    }) ?? "";
  }
  // The pin a running app belongs to, or "". waku calls an app by the name its window carries, and that
  // can depend on how it was started; then it does not see its own pin. So this also goes by the program.
  // `row` is a row of a TaskbarModel.
  function pinOfWindow(row: var): string {
    if (row.pinned || order.includes(row.uniqueId))
      return row.uniqueId;
    const exe = String(row.exe ?? "").toLowerCase();
    if (exe === "" || hosts.includes(exe))
      return "";
    const name = plain(exe.replace(/\.exe$/, ""));
    const entry = S.AppsService.heuristicLookup(name);
    const known = entry && fileOf(entry.command?.[0]) === exe ? pinOf(entry) : "";
    return known || (order.find(id => (id.startsWith("path:") && fileOf(id.slice(5).split("|")[0]) === exe) || plain(String(pins[id]?.title ?? "")) === name) ?? "");
  }
  // Programs that many different apps run in
  readonly property var hosts: ["applicationframehost.exe", "explorer.exe", "java.exe", "javaw.exe", "python.exe", "pythonw.exe", "node.exe", "electron.exe", "cmd.exe", "mmc.exe", "rundll32.exe",
    "chrome.exe", "msedge.exe", "brave.exe", "vivaldi.exe", "opera.exe", "firefox.exe"]
  function fileOf(path: var): string {
    return String(path ?? "").replace(/^.*[\\/]/, "").toLowerCase();
  }
  function plain(name: string): string {
    return PinList.plain(name);
  }

  function toggle(entry: var): void {
    const id = pinOf(entry);
    if (id !== "") {
      unpinAsked(id);
    } else if (entry.isStoreApp) {
      add("aumid:" + entry.aumid, { title: entry.name, entry: entry.id });
    } else {
      ask(entry);
    }
  }
  function add(id: string, pin: var): void {
    const next = Object.assign({}, pins);
    next[id] = pin;
    write(next, order.filter(other => other !== id).concat([id]));
  }
  function remove(id: string): void {
    const next = Object.assign({}, pins);
    delete next[id];
    write(next, order.filter(other => other !== id));
  }
  // Another order; ids that are not pinned are left out.
  function arrange(ids: var): void {
    const next = ids.filter(id => pins[id]);
    write(pins, next.concat(order.filter(id => !next.includes(id))));
  }
  function write(nextPins: var, nextOrder: var): void {
    pins = nextPins;
    order = nextOrder;
    file.setText(JSON.stringify({ pinned_apps: pins, pinned_order: order }, null, 4));
    changed();
    telling.restart();
  }
  function refresh(): void {
    file.reload();
  }

  // What waku will call the app. Finding out takes a moment, so they are asked one after the other.
  property var asked: []                 // apps, the first is being asked about
  function ask(entry: var): void {
    if (asked.some(other => other.id === entry.id))
      return;
    asked = asked.concat([entry]);
    if (asked.length === 1)
      asker.createObject(root, { entry: entry });
  }
  function answered(entry: var, text: string): void {
    try {
      const said = JSON.parse(text);
      add(said.id, { title: entry.name, shortcut_path: said.shortcut, entry: entry.id });
    } catch (e) {
      console.warn("win11: could not find out how to pin", entry.name);
      unknown = unknown.concat([entry.id]);
    }
    asked = asked.slice(1);
    if (asked.length > 0) {
      asker.createObject(root, { entry: asked[0] });
    } else if (bringing) {
      bringing = false;
      settle();
    }
  }
  property Component asker: Component {
    Process {
      id: question
      required property var entry
      command: ["powershell.exe", "-NoProfile", "-NonInteractive", "-ExecutionPolicy", "Bypass", "-File", Quickshell.shellPath("tools/app-identity.ps1"), "-Entry", entry.id]
      running: true
      stdout: StdioCollector {
        onStreamFinished: {
          root.answered(question.entry, text);
          question.destroy(1000);
        }
      }
    }
  }
  property FileView file: FileView {
    path: Quickshell.env("LOCALAPPDATA") + "/waku/taskbar_pinned.json"
    printErrors: false
    watchChanges: true
    onFileChanged: reload()
    onLoaded: {
      try {
        const read = JSON.parse(text());
        root.pins = read.pinned_apps ?? {};
        root.order = read.pinned_order ?? [];
        root.changed();
        root.telling.restart();
      } catch (e) {
        console.warn("win11: could not read what is pinned to the taskbar:", e);
      }
    }
  }

  // ---- the list your devices share
  // What you pin, unpin or move here goes to the list a moment later, and what comes in with your dotfiles is done
  // here. Pins of apps that are not on this device stay in the list, but are not shown.
  readonly property var listed: Array.isArray(shared.values.pins) ? shared.values.pins.map(pin => ({ id: pin.id, shortcut: pin.shortcut, entry: pin.entry })) : PinList.fromCopy(shared.values)
  property var known: []                 // of the list, what is pinned here as far as we know
  property var leaving: []               // ids that are being unpinned
  property var unknown: []               // ids of apps in Start that cannot be pinned
  property bool bringing: false          // pins from the list are being added
  property string told: ""               // what was pinned here when the list was last looked at
  property bool ready: false             // the first look at the list was taken

  // A pin of this device as the list has it. Your user folder can have another name elsewhere.
  function described(id: string): var {
    const pin = pins[id] ?? {};
    const entry = pin.entry ?? appCalled(pin.title ?? "")?.id ?? "";
    return { id: anywhere(id), shortcut: anywhere(pin.shortcut_path ?? ""), entry: entry };
  }
  readonly property string home: String(Quickshell.env("USERPROFILE") || "")
  function anywhere(path: string): string {
    const at = home === "" ? -1 : path.toLowerCase().indexOf(home.toLowerCase());
    return at < 0 ? path : path.slice(0, at) + "%USERPROFILE%" + path.slice(at + home.length);
  }
  function hereabouts(path: string): string {
    return path.replace("%USERPROFILE%", () => home);
  }
  function appCalled(name: string): var {
    const words = plain(name);
    return words === "" ? null : Apps.all.find(app => plain(app.name) === words) ?? null;
  }
  readonly property var local: order.filter(id => pins[id] && !leaving.includes(id)).map(described)

  // From here to the list
  function tell(): void {
    leaving = [];
    if (!ready || asked.length > 0 || told === JSON.stringify(local))
      return;
    told = JSON.stringify(local);
    const next = PinList.join(listed, local, known);
    known = next.filter(pin => PinList.has(local, pin));
    if (JSON.stringify(next) !== JSON.stringify(shared.values.pins))
      shared.put({ pins: next });
  }
  // From the list to here
  function follow(): void {
    if (!Apps.ready)
      return;
    if (ready && telling.running)
      tell();
    const list = listed;
    // The first time on a device both have to give: what was pinned here goes in the list too.
    if (Settings.pinsJoined && !shared.fresh) {
      leaving = local.filter(pin => !PinList.has(list, pin)).map(pin => hereabouts(pin.id));
      leaving.forEach(id => unpinAsked(id));
    }
    known = list.filter(pin => PinList.has(local, pin));
    told = Settings.pinsJoined ? JSON.stringify(local) : "";
    ready = true;
    const missing = list.filter(pin => !PinList.has(local, pin));
    bringing = true;
    missing.forEach(bring);
    settle();
    bringing = asked.length > 0;
    telling.restart();
    if (!Settings.pinsJoined)
      Settings.set("pinsJoined", true);
    // Until 25 December 2026 the names of the apps were in it too.
    if (shared.values.pins?.some(pin => pin.name !== undefined))
      shared.put({ pins: list });
  }
  // Pins an app from the list here, if it is on this device.
  function bring(pin: var): void {
    const app = Apps.byId(pin.entry) ?? appCalled(PinList.called(pin));
    if (app && app.isStoreApp)
      add("aumid:" + app.aumid, { title: app.name, entry: app.id });
    else if (app && !unknown.includes(app.id))
      ask(app);
    else if (pin.shortcut !== "" && Starter.exists(hereabouts(pin.shortcut)))
      add(hereabouts(pin.id), { title: PinList.called(pin), shortcut_path: hereabouts(pin.shortcut) });
  }
  // The order of the list
  function settle(): void {
    const next = PinList.order(listed, local).map(hereabouts);
    if (JSON.stringify(next) !== JSON.stringify(order.filter(id => next.includes(id))))
      arrange(next);
  }
  property Timer telling: Timer {
    interval: 1200                       // PinKeeper may pin a window for a moment
    onTriggered: root.tell()
  }
  // Once waku's taskbar is there
  property Timer starting: Timer {
    interval: 1500
    running: Apps.ready
    onTriggered: root.follow()
  }
  property Store shared: Store {
    path: Quickshell.shellPath("settings/win11_taskbar.json")
    Component.onCompleted: load()
    // Not when it was us
    onValuesChanged: if (root.ready && !waiting)
      Qt.callLater(root.follow)
  }
}
