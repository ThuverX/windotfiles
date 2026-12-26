pragma Singleton
import QtQuick 6.10
import Quickshell

// Everything you can change, and what it is when you have not changed it.
//
// The settings panel (qs.Prefs) writes through `set`; the rest of the shell only reads. A property here and its key
// in the file have the same name, so adding a setting is one line here and one control on a page.
//
// The files are in the folder of the shell, for your dotfiles: settings\win11_settings.json is for all your devices,
// settings\devices\<name>.json for one. Which setting is where, see `always` and `groups`.
QtObject {
  id: root

  // ---- look
  readonly property string look: pick("look", "axis")                  // of Start and the panels
  readonly property string barLook: pick("barLook", "")                // of the taskbar; "" is that of Start
  readonly property string clockLook: pick("clockLook", "")
  readonly property string trayLook: pick("trayLook", "")
  readonly property var centered: pick("centered", ({ axis: true }))    // per look of the taskbar: true, false, or as drawn
  readonly property string theme: pick("theme", "system")               // "dark", "light" or "system", which is that of Windows
  readonly property string accent: pick("accent", "look")               // "look", "windows", "wallpaper" or a colour
  readonly property string wallAccent: pick("wallAccent", "#9db9ff")    // the colour of the wallpaper, found by Data/WallColor
  readonly property string backing: pick("backing", "same")             // the colour behind things: a key from Color.harmonies
  readonly property real backingPower: pick("backingPower", 0.5)        // 0 grey, 0.5 normal, 1 strong
  readonly property real seeThrough: pick("seeThrough", 0.5)            // 0 solid, 0.5 as drawn, 1 clearest
  readonly property real textScale: pick("textScale", 1)
  readonly property string motion: pick("motion", "normal")             // "off", "normal" or "expressive"
  readonly property string rise: pick("rise", "full")                   // how panels come in: "full", "short" or "still"
  readonly property real speed: pick("speed", 1)                        // of animations
  readonly property real noise: 0.02                                    // grain on the glass

  // ---- taskbar
  readonly property string startMark: pick("startMark", "look")         // "look" or a key from Look.marks
  readonly property bool panelGap: pick("panelGap", false)              // room between the panels and the bar
  readonly property int size: pick("size", 0)                           // -1 compact, 0 as drawn, 1 large
  readonly property bool allMonitors: pick("allMonitors", true)
  readonly property bool ownApps: pick("ownApps", false)                // each screen shows only its own windows
  readonly property bool previews: pick("previews", true)
  readonly property bool levelPopup: pick("levelPopup", true)           // our own popup for volume and brightness
  readonly property bool inUse: pick("inUse", true)                     // a dot while an app uses the microphone or camera
  readonly property bool language: pick("language", true)               // of the keyboard, with more than one
  readonly property bool pings: pick("pings", true)                     // numbers on apps with something new
  readonly property bool middleCloses: pick("middleCloses", false)
  readonly property bool song: pick("song", true)
  readonly property bool corner: pick("corner", true)                   // show desktop, at the very end
  readonly property int volumeStep: pick("volumeStep", 2)

  // ---- start and search
  readonly property bool winKey: pick("winKey", true)                   // the Windows key opens this Start
  readonly property bool recommended: pick("recommended", true)         // recent files
  readonly property bool phone: pick("phone", true)                     // your phone beside Start, if Phone Link knows one
  readonly property string phonePicture: pick("phonePicture", "")       // behind the phone; "" is its own wallpaper
  readonly property bool large: pick("large", true)                     // the Windows look: 8 columns or 6
  readonly property bool findSettings: pick("findSettings", true)
  readonly property bool findFolders: pick("findFolders", true)
  readonly property bool findFiles: pick("findFiles", true)             // in the index of Windows
  readonly property bool findAnswers: pick("findAnswers", true)         // sums, units and time
  readonly property bool findWeb: pick("findWeb", true)
  readonly property bool webSuggest: pick("webSuggest", true)           // sends what you type to the search engine
  readonly property string web: pick("web", "https://www.google.com/search?q=")     // one of Web.engines
  readonly property var folderHidden: pick("folderHidden", [])
  readonly property var folderPaths: pick("folderPaths", ({}))          // by name, where Windows has it wrong

  // ---- clock and calendar
  readonly property string hours: pick("hours", "windows")              // "windows", "24" or "12"
  readonly property bool seconds: pick("seconds", false)
  readonly property bool clockRolls: pick("clockRolls", true)           // to the next minute; only when expressive
  readonly property int weekStart: pick("weekStart", -1)                // -1 as Windows, 0 Sunday, 1 Monday
  readonly property bool weekNumbers: pick("weekNumbers", false)

  // ---- quick settings and notifications
  readonly property var quickHidden: pick("quickHidden", [])
  readonly property bool quickSong: pick("quickSong", true)
  readonly property bool noteText: pick("noteText", true)               // false hides what messages say

  // ---- music
  readonly property string player: pick("player", "cover")             // the style of the music panel

  // ---- wallpaper
  readonly property string wallFolder: pick("wallFolder", "")           // "" is the folder Windows comes with
  readonly property int wallEvery: pick("wallEvery", 0)                 // seconds between changes; 0 never
  readonly property bool wallLock: pick("wallLock", false)              // the lock screen too

  // ---- power
  readonly property string powerMenu: pick("powerMenu", "corner")       // the style of the menu to shut down
  readonly property bool batteryNumber: pick("batteryNumber", false)    // the percentage on the taskbar
  readonly property bool batteryWarns: pick("batteryWarns", true)
  readonly property bool batterySaves: pick("batterySaves", true)       // calmer while it is not plugged in
  property bool calm: false                                             // it is now; Data/Power says so

  // ---- system
  readonly property var wakuVersions: pick("wakuVersions", ({}))        // by device, the last one that worked
  readonly property bool pinsJoined: pick("pinsJoined", false)          // the taskbar pins here are in the shared list
  readonly property real warnAt: pick("warnAt", 0.9)                    // meters turn red above this

  // ---- where they are kept
  readonly property string localFolder: Quickshell.env("LOCALAPPDATA") + "/waku"      // for what is not in the dotfiles
  // What Windows calls this PC: Settings, System, About
  readonly property string deviceName: String(Quickshell.env("COMPUTERNAME") || "this-device").replace(/[^\w-]/g, "_")
  readonly property var always: ["folderPaths", "wallFolder", "phonePicture", "own"]   // these are never the same elsewhere
  readonly property var hidden: ["wallAccent", "pinsJoined", "device"]   // nothing you set, so not for the dotfiles
  readonly property var unasked: hidden.concat(["wakuVersions"])         // `undo` and `reset` leave these alone
  // What a device can have of its own, if you want that
  readonly property var groups: [
    { key: "sizes", text: "Sizes", sub: "Taskbar size and text size", keys: ["size", "textScale"] },
    { key: "looks", text: "Appearance and colors", sub: "Styles, colors and transparency", keys: ["look", "barLook", "clockLook", "trayLook", "centered", "startMark", "theme", "accent", "backing", "backingPower", "seeThrough", "panelGap", "powerMenu"] },
    { key: "motion", text: "Animations", sub: "Animation level and speed", keys: ["motion", "speed", "rise", "clockRolls"] },
    { key: "bar", text: "Taskbar and quick settings", sub: "Items, buttons and behavior", keys: ["allMonitors", "ownApps", "previews", "pings", "middleCloses", "song", "corner", "language", "inUse", "levelPopup", "quickHidden", "quickSong"] },
    { key: "wallpaper", text: "Wallpaper", sub: "Automatic changes and lock screen", keys: ["wallEvery", "wallLock"] }
  ]
  readonly property var own: {
    const list = device.values.own;
    return Array.isArray(list) ? list : ["sizes"];
  }
  readonly property var _apart: always.concat(...groups.filter(group => own.includes(group.key)).map(group => group.keys))
  function storeOf(key: string): Store {
    return hidden.includes(key) ? here : _apart.includes(key) ? device : shared;
  }
  // Gives this device a group of settings to itself, starting from how they are, or goes back to the shared ones.
  function setOwn(group: string, on: bool): void {
    const keys = groups.find(g => g.key === group).keys;
    const next = Object.assign({}, device.values, { own: own.filter(g => g !== group).concat(on ? [group] : []) });
    for (const key of keys) {
      delete next[key];
      if (on && key in shared.values)
        next[key] = shared.values[key];
    }
    device.put(next);
  }

  property Store shared: Store {
    path: Quickshell.shellPath("settings/win11_settings.json")
    before: root.localFolder + "/win11_settings.json"
  }
  property Store device: Store {
    path: Quickshell.shellPath("settings/devices/" + root.deviceName + ".json")
  }
  property Store here: Store {
    path: root.localFolder + "/win11_here.json"
  }
  Component.onCompleted: {
    shared.load();
    device.load();
    here.load();
    rename();
    // The shared file had everything until 25 December 2026. The first device to see it takes what is its own.
    const mine = always.concat(hidden).filter(key => key in shared.values);
    if (device.fresh || mine.length > 0) {
      const next = Object.assign({ own: own }, device.values), left = Object.assign({}, shared.values);
      for (const key of _apart)
        if (key in left && !(key in next))
          next[key] = left[key];
      mine.forEach(key => delete left[key]);
      device.put(next);
      if (mine.length > 0)
        shared.put(left);
    }
  }

  // When Windows got another name, what is only for this device comes along. The file with the old name stays.
  property Store former: Store {
    path: Quickshell.shellPath("settings/devices/" + (root.here.values.device ?? root.deviceName) + ".json")
  }
  function rename(): void {
    const old = here.values.device ?? "";
    if (old === deviceName)
      return;
    if (old !== "" && device.fresh) {
      former.load();
      device.put(former.values);
      device.fresh = false;
      const versions = Object.assign({}, shared.values.wakuVersions);
      delete versions[old];
      _put(shared, "wakuVersions", versions);
    }
    _put(here, "device", deviceName);
  }

  // ---- reading and changing them
  property var trying: ({})              // goes over what is saved until it is emptied; for Start/FrameTest
  // The saved value, if it is of the kind it should be. A file somebody edited by hand can hold anything.
  function pick(key: string, fallback: var): var {
    const value = trying[key] ?? storeOf(key).values[key];
    const fits = typeof value === typeof fallback && value !== null && Array.isArray(value) === Array.isArray(fallback);
    return fits ? value : fallback;
  }
  function set(key: string, value: var): void {
    change({ [key]: value });
  }
  // Several at once, which are one step for `undo`. An undefined value goes back to how it came.
  function change(wanted: var): void {
    const step = [];
    for (const key of Object.keys(wanted)) {
      const store = storeOf(key);
      if (!unasked.includes(key))
        step.push({ key: key, had: key in store.values, value: store.values[key] });
      _put(store, key, wanted[key]);
    }
    if (step.length > 0)
      history.add(step);
  }
  function _put(store: Store, key: string, value: var): void {
    const next = Object.assign({}, store.values);
    if (value === undefined)
      delete next[key];
    else
      next[key] = value;
    store.put(next);
  }
  // Puts a name in, or takes it out of, a list of hidden things.
  function hide(key: string, name: string, hidden: bool): void {
    const others = root[key].filter(n => n !== name);
    set(key, hidden ? others.concat([name]) : others);
  }
  // Everything as it came, except which looks you use and where your folders are.
  function reset(): void {
    const keep = ["look", "barLook", "clockLook", "trayLook"].concat(always, unasked);
    const wanted = {};
    for (const key of Object.keys(shared.values).concat(Object.keys(device.values)))
      if (!keep.includes(key))
        wanted[key] = undefined;
    change(wanted);
  }

  // ---- taking changes back
  readonly property var last: history.steps[history.steps.length - 1] ?? null       // { at, keys: [{ key, had, value }] }
  function undo(): void {
    if (last === null)
      return;
    for (const was of last.keys)
      _put(storeOf(was.key), was.key, was.had ? was.value : undefined);
    history.drop();
  }
  property QtObject history: QtObject {
    readonly property var steps: Array.isArray(file.values.steps) ? file.values.steps : []
    function add(keys: var): void {
      const now = Date.now(), before = steps[steps.length - 1];
      // Dragging a slider is one step
      const again = before && keys.length === 1 && before.keys.length === 1 && before.keys[0].key === keys[0].key && now - before.at < 3000;
      const step = again ? { at: now, keys: before.keys } : { at: now, keys: keys };
      file.put({ steps: (again ? steps.slice(0, -1) : steps).concat([step]).slice(-50) });
    }
    function drop(): void {
      file.put({ steps: steps.slice(0, -1) });
    }
    readonly property Store file: Store {
      path: root.localFolder + "/win11_undo.json"
      Component.onCompleted: load()
    }
  }
}
