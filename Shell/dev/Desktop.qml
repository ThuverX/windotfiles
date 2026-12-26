import QtQuick
import waku
import waku.services as S
import qs.Commons
import qs.Commons as Commons      // QtQuick has a Color of its own
import qs.Data
import qs.Start

// A pretend Windows desktop: a wallpaper, a few example windows, and the real shell on top. desk.py
// shows it; check.py drives it through the functions below.
Item {
  id: root
  width: 1920
  height: 1080
  property string shell: ""              // set by the script: where shell.qml is

  Item {
    id: desktop
    anchors.fill: parent
    Image {
      anchors.fill: parent
      source: "file://" + S.Wallpapers.current
      fillMode: Image.PreserveAspectCrop
    }
    Repeater {
      model: ["Photoshop", "Firefox", "File Explorer", "Discord", "Spotify"]
      ExampleWindow {
        required property string modelData
        required property int index
        app: modelData
        x: 330 + index * 60
        y: 130 + index * 22
        width: 980
        height: 660
        visible: Desk.front === app && !Desk.desktopShown
      }
    }
  }
  MouseArea {
    anchors.fill: parent
    acceptedButtons: Qt.AllButtons
    onPressed: mouse => Desk.press(mouse.x, mouse.y)
  }
  Item {
    id: panels
    anchors.fill: parent
  }

  function load() {
    Desk.under = desktop;
    Desk.scene = panels;
    const component = Qt.createComponent(shell);
    if (component.status !== Component.Ready)
      return component.errorString();
    component.createObject(root);
    _whole = whole();
    return "";
  }

  // ---- for check.py and shake.py
  // Another PC to run on: "bare" has no network, sound, music, files or messages, "odd" has strange and
  // very long names and a lot of everything, "small" is a small screen, "portrait" one on its side and "laptop" has a battery and no Wallpaper Engine.
  function world(kind) {
    const change = (what, values) => Object.assign(what, values);
    if (kind === "bare") {
      change(S.Media, { available: false, title: "", artist: "", album: "", thumbnailUrl: "", duration: 0, position: 0, playing: false, sourceName: "" });
      change(S.Network, { kind: "none", ssid: "", signalPercent: 0, wifiAvailable: false, wifiEnabled: false, networks: [], vpnConnections: [] });
      change(S.AudioOutput, { available: false, devices: [] });
      change(S.AudioInput, { available: false, devices: [] });
      S.Notifications.items = [];
      Desk.recent = [];
      Desk.files = ({});
      Desk.engine = { exe: "", running: false, now: [], playlists: [], items: [] };
    } else if (kind === "odd") {
      S.AppsService.list = S.AppsService.list.concat(Array.from({ length: 320 }, (_, i) => ({ id: "x" + i, name: String.fromCharCode(65 + i % 26) + "ome program " + i + (i % 9 ? "" : " with a very long name that goes on"), icon: "app:" + i % 38, noDisplay: false })));
      S.AppsService.count = S.AppsService.list.length;
      change(S.Media, { title: "\u591c\u306b\u99c6\u3051\u308b ".repeat(12), artist: "", album: "", thumbnailUrl: "", duration: 0, sourceName: "" });
      S.Notifications.items = Array.from({ length: 40 }, (_, i) => ({ id: i, app: i % 3 ? "App <b>" + i : "", title: i % 2 ? "" : "A title ".repeat(9), body: "text ".repeat(i * 3), time: "" }));
      Desk.recent = Array.from({ length: 60 }, (_, i) => ({ name: "a long name with # % & and more ".repeat(1 + i % 5) + i + (i % 3 ? ".psd" : ""), path: "C:/x/" + i, app: "", time: i * 90000 }));
    } else if (kind === "small") {
      change(ScreenList.primary, { width: 1280, height: 720 });
    } else if (kind === "laptop") {
      change(ScreenList.primary, { width: 1536, height: 864 });
      change(S.ControlCenter, { brightnessAvailable: true });
      Desk.battery = { percent: 34, charging: false, plugged: false, seconds: 5000 };
      Desk.engine = { exe: "", running: false, now: [], playlists: [], items: [] };
    } else if (kind === "portrait") {
      change(ScreenList.primary, { width: 720, height: 1000 });
    }
  }
  // Something about the PC changes while the shell runs: { volume: 3 } of "AudioOutput"
  function become(service, values) {
    const services = { AudioOutput: S.AudioOutput, AudioInput: S.AudioInput, AudioStreams: S.AudioStreams.streams, Network: S.Network, Bluetooth: S.Bluetooth, Media: S.Media, ControlCenter: S.ControlCenter, Notifications: S.Notifications, Wallpapers: S.Wallpapers };
    Object.assign(services[service], values);
  }
  // Those that can go away, as they were at the start
  property var _whole: null
  function restore(service) {
    become(service, _whole[service]);
  }
  function whole() {
    const copy = (it, names) => names.reduce((all, name) => Object.assign(all, { [name]: it[name] }), {});
    const sound = ["available", "volume", "muted", "devices", "defaultDevice"];
    return {
      AudioOutput: copy(S.AudioOutput, sound),
      AudioInput: copy(S.AudioInput, sound),
      AudioStreams: copy(S.AudioStreams.streams, ["values"]),
      Network: copy(S.Network, ["kind", "ssid", "signalPercent", "networks", "wifiAvailable", "wifiEnabled", "vpnConnections"]),
      Bluetooth: copy(S.Bluetooth, ["available", "radioOn", "devices", "connectedCount", "connectedNames"]),
      Media: copy(S.Media, ["available", "title", "artist", "album", "sourceName", "thumbnailUrl", "playing", "position", "duration", "canNext", "canPrevious", "canPlayPause"])
    };
  }
  function players() {
    return Player.styles.map(style => style.key);
  }
  function closeAll() {
    Panels.closeAll();
  }
  function powerMenuOn(number) {
    Session.show(ScreenList.screens[number], -1);
  }
  function powerMenus() {
    return Session.styles.map(style => style.key);
  }
  // The windows you see, but for the taskbar
  function shown() {
    return Desk.windows.filter(w => w.visible && w.name !== "taskbar").map(w => w.name);
  }
  function hidePowerMenu() {
    Session.showing = null;
  }
  function battery(state) {
    Desk.battery = state;
  }
  function notice() {
    return Notices.now?.title ?? "";
  }
  function tick(id) {
    Controls.toggle(id);
  }
  function radios() {
    return { wifi: S.Network.wifiEnabled, bluetooth: S.Bluetooth.radioOn, mode: S.ControlCenter.powerModeName ?? S.ControlCenter.powerModes.find(m => m.active).name };
  }
  // A screen is plugged in, or taken out
  function plug(on) {
    const other = ScreenList.screens[1];
    ScreenList.screens = on ? [ScreenList.primary, ScreenList.another.createObject(root)] : [ScreenList.primary];
    if (!on && other)
      other.destroy();
  }
  // The other screen becomes the main one, as when a laptop closes its lid on a dock
  function lead() {
    const [first, second] = ScreenList.screens;
    first.primary = false;
    second.primary = true;
    ScreenList.primary = second;
  }
  function follow() {
    const [first, second] = ScreenList.screens;
    second.primary = false;
    first.primary = true;
    ScreenList.primary = first;
  }
  function toggleOn(panel, number) {
    Panels.toggle(panel, ScreenList.screens[number]);
  }
  function bars() {
    return Desk.windows.filter(w => w.name === "taskbar" && w.visible).map(w => ({ screen: w.screen.name, full: w.full }));
  }
  function screenSize() {
    return Qt.size(ScreenList.primary.width, ScreenList.primary.height);
  }
  // Panels that are open and larger than the screen (Cross goes 8 px past both sides, to hide its corners)
  function tooLarge() {
    return Desk.windows.filter(w => w.visible && w.name !== "taskbar" && w.contentItem.width > 0)
      .map(w => ({ name: w.name, at: w.contentItem.mapToItem(root, 0, 0), width: w.width, height: w.height }))
      .filter(w => w.width > ScreenList.primary.width + 16 || w.height > ScreenList.primary.height).map(w => w.name + " " + w.width + " x " + w.height);
  }
  function drawPlainly() {
    Desk.plain = true;
  }
  function remember(name, text) {
    Desk.files[name] = text;
  }
  // Somebody else, git for one, changed a file
  function pull(name, text) {
    Desk.files[name] = text;
    Desk.filesChanged();
  }
  function undo() {
    Settings.undo();
  }
  function setOwn(group, on) {
    Settings.setOwn(group, on);
  }
  function saved(name) {
    return Desk.files[name] ?? "";
  }
  function looks() {
    return Look.all.map(look => look.key);
  }
  function setLook(key) {
    Look.set(key);
  }
  // The look of one part: "look" (Start), "barLook", "clockLook" or "trayLook"
  function chooseLook(part, key) {
    Look.choose(part, key);
  }
  function lookParts() {
    return { start: Look.key, bar: Look.bar.key, clock: Look.clock.key, tray: Look.tray.key, centred: Look.centered };
  }
  function lookChoices() {
    return { bars: Look.bars.map(l => l.key), clocks: Look.clocks.map(l => l.key), trays: Look.trays.map(l => l.key) };
  }
  // Where an open panel is on the screen
  function panelRect(name) {
    const item = Desk.windows.find(w => w.name === "win-" + name && w.visible).contentItem;
    const at = item.mapToItem(root, 0, 0);
    return Qt.rect(at.x, at.y, item.width, item.height);
  }
  function align(centred) {
    Look.align(centred);
  }
  function folders() {
    return Folders.all;
  }
  function openFolder(name) {
    Folders.open(Folders.all.find(f => f.text === name));
  }
  // The menu's "Pin to taskbar" for an app from Start
  function pinToBar(name) {
    TaskPins.toggle(S.AppsService.heuristicLookup(name));
  }
  function barPins() {
    return TaskPins.order;
  }
  // What the taskbar shows, by the title of its buttons
  function barTitles() {
    const titles = [];
    function walk(item) {
      if (!item.visible)
        return;
      if (String(item).startsWith("AppButton"))
        titles.push(item.model.title);
      else if (item.entry && item.modelData && item.cell)
        titles.push("+" + item.entry.name);
      for (const child of item.children)
        walk(child);
    }
    walk(panels);
    return titles;
  }
  // The same from left to right, with where the middle of each button is
  function barPlaces() {
    const strip = part("AppStrip");
    return strip.layout.buttons.filter(b => b.model).map(b => {
      const at = b.mapToItem(root, b.width / 2, b.height / 2);
      return { title: b.model.title, x: at.x, y: at.y };
    });
  }
  // What Start found: { name, web }
  function hits() {
    return Desk.windows.find(w => w.name === "win-start" && w.visible).hits.map(hit => ({ name: hit.name, web: hit.web !== undefined }));
  }
  function chosen() {
    return Desk.windows.find(w => w.name === "win-start" && w.visible).chosen?.name ?? "";
  }
  // Every text you can see: what it says, where, in which colour, and how large
  function texts(panel) {
    const all = [];
    const window = panel === "" ? null : Desk.windows.find(w => w.name === "win-" + panel && w.visible);
    function walk(item, seen, room) {
      if (!item.visible || item.opacity === 0)
        return;
      if (item.clip) {
        const at = item.mapToItem(root, 0, 0);
        const left = Math.max(room.x, at.x), top = Math.max(room.y, at.y);
        room = Qt.rect(left, top, Math.min(room.x + room.width, at.x + item.width) - left, Math.min(room.y + room.height, at.y + item.height) - top);
      }
      const now = seen * item.opacity;
      if (item.text !== undefined && item.font !== undefined && item.color !== undefined && item.contentWidth > 0 && String(item.text).trim() !== "") {
        const at = item.mapToItem(root, 0, 0);
        const middle = at.y + item.height / 2;
        if (at.x >= room.x && at.x < room.x + room.width && middle - 6 > room.y && middle + 6 < room.y + room.height)
          all.push({ text: String(item.text), x: at.x + (item.horizontalAlignment === Text.AlignRight ? item.width - item.contentWidth : item.horizontalAlignment === Text.AlignHCenter ? (item.width - item.contentWidth) / 2 : 0), y: at.y, width: item.width, height: item.height, words: item.contentWidth, color: item.color, seen: now, icon: /fluent|mdl2/i.test(item.font.family), size: item.font.pixelSize > 0 ? item.font.pixelSize : item.font.pointSize * 1.33 });
      }
      for (const child of item.children)
        walk(child, now, room);
    }
    if (panel === "" || window)
      walk(window ? window.contentItem : panels, 1, Qt.rect(0, 0, root.width, root.height));
    return all;
  }
  function says(words) {
    return find(panels, item => item.text === words) !== null;
  }
  function startPins() {
    return Pins.apps.map(app => app.name);
  }
  // Where the pin at this place of Start is, or null
  function pinPlace(place) {
    const tile = find(Desk.windows.find(w => w.name === "win-start" && w.visible).contentItem, item => !!item.sorter && item.place === place);
    return tile ? tile.mapToItem(root, tile.width / 2, tile.height / 2) : null;
  }
  function phone() {
    return { connected: Phone.connected, name: Phone.name, battery: Phone.battery, links: Phone.links.map(l => l.text), recent: Phone.recent.length, wallpaper: Phone.wallpaper.slice(0, 26) };
  }
  // The middle of the first thing that says this, in a panel that is open
  function word(panel, words) {
    const window = Desk.windows.find(w => w.name === "win-" + panel && w.visible);
    const item = window ? find(window.contentItem, i => i.text === words) : null;
    return item ? item.mapToItem(root, item.width / 2, item.height / 2) : null;
  }
  // The middle of the drawn phone in the panel beside Start: the first thing there that can be pressed
  function phonePicture() {
    const item = find(Desk.windows.find(w => w.name === "win-phone" && w.visible).contentItem, i => i.pressable === true);
    return item.mapToItem(root, item.width / 2, item.height / 2);
  }
  // Another card, as if Phone Link just wrote it
  function phoneSays(change) {
    const name = "StartMenuCompanion.json";
    Desk.files[name] = change(Desk.files[name]);
    Desk.filesChanged();
  }
  function phoneLeaves() {
    phoneSays(card => card.replace("Connected to your PC", "Disconnected"));
  }
  function phoneReturns() {
    phoneSays(card => card.replace("Disconnected", "Connected to your PC"));
  }
  function middle(type) {
    const item = part(type);
    return item.mapToItem(root, item.width / 2, item.height / 2);
  }
  // An app that waku calls by another name than its pin
  function runOtherwise(title, exe) {
    for (const model of Desk.tasks)
      model.append({ key: "g" + exe, windowCount: 1, title: title, tooltip: "", iconUrl: "", pinned: false, running: true, active: false, minimized: false,
                     flashing: false, uniqueId: "path:C:/Other/" + exe, exe: exe, hwnd: 77, progressState: "none", progress: 0 });
  }
  function grownOf(title) {
    return find(panels, item => item.grown !== undefined && item.model && item.model.title === title).grown;
  }
  function quit(title) {
    for (const model of Desk.tasks)
      for (let i = model.count - 1; i >= 0; --i)
        if (model.get(i).title === title)
          model.remove(i);
  }
  // Something new in an app
  function toast(app, aumid) {
    S.NotificationFeed.add(app, aumid);
  }
  function tell(title, role, value) {
    for (const model of Desk.tasks)
      for (let i = 0; i < model.count; ++i)
        if (model.get(i).uniqueId === title || model.get(i).title === title)
          model.setProperty(i, role, value);
  }
  // The marks on the taskbar from left to right: numbers, or "dot"
  function pings() {
    const out = [];
    function walk(item) {
      if (String(item).startsWith("Ping_") && item.on)
        out.push(item.count > 0 ? item.count : "dot");
      for (const child of item.children)
        walk(child);
    }
    for (const button of part("AppStrip").layout.buttons)
      walk(button);
    return out;
  }
  function takeOffBar(title) {
    const model = Desk.tasks.find(m => m.grouping);
    for (let i = 0; i < model.count; ++i)
      if (model.get(i).title === title)
        model.togglePin(i);
  }
  function marks() {
    return Look.marks.map(mark => mark.key);
  }
  function setting(name) {
    return Settings[name];
  }
  function change(name, value) {
    Settings.set(name, value);
  }
  function powerMenu(screen) {
    const menu = Desk.windows.find(w => w.name === "win-power");
    if (screen)
      Session.show(ScreenList.primary, 1290);
    return { visible: menu.visible, current: menu.current };
  }
  function toggle(panel) {
    Panels.toggle(panel, ScreenList.primary);
  }
  // On a second screen that stands on its side; says how wide the screen is that it opened on
  function toggleOnNarrow(panel) {
    Panels.toggle(panel, { name: "DISPLAY2", x: -720, y: 0, width: 720, height: 1280, primary: false });
    const width = Desk.windows.find(w => w.name === "win-" + panel).screen.width;
    Panels.closeAll();
    return width;
  }
  FrameTest {
    id: frames
  }
  function testFrames() {
    frames.start = Desk.windows.find(w => w.name === "win-start");
    frames.run();
  }
  function framesSaid() {
    return frames.result;
  }
  function openPanel() {
    return Panels.open;
  }
  function settingsAt() {
    return Panels.page;
  }
  function settingsPage(key) {
    Panels.page = key;
  }
  // What tools/helper says when a key is pressed
  function helperSays(line) {
    Desk.helper.read(line);
  }
  function crashHelper() {
    Desk.helping.running = false;
    Desk.helping.exited(1, 1);
  }
  function helperRuns() {
    return Desk.helping.running;
  }
  function level() {
    return { now: Levels.now, volume: S.AudioOutput.volume, muted: S.AudioOutput.muted };
  }
  function inUse() {
    return [Helper.usesMic, Helper.usesCamera];
  }
  // What the colours come down to
  function colors() {
    return { accent: String(Commons.Color.accent), ink: String(Commons.Color.accentText), menu: String(Commons.Color.menuGlass) };
  }
  // The shades Windows keeps for dark and light mode
  function windowsAccent(shade) {
    Commons.Color.accentLight = Commons.Color.accentDark = shade;
  }
  function front() {
    return Desk.front;
  }
  function find(item, fits) {
    if (!item.visible)
      return null;
    if (fits(item))
      return item;
    for (const child of item.children) {
      const found = find(child, fits);
      if (found)
        return found;
    }
    return null;
  }
  // The first visible item of a type
  function part(type) {
    return find(panels, item => String(item).startsWith(type));
  }
  // How far the middle of an open panel is from the middle of the button it belongs to
  function offCentre(panel, button) {
    const middle = item => item.mapToItem(root, item.width / 2, 0).x;
    return middle(Desk.windows.find(window => window.name === "win-" + panel).contentItem) - middle(part(button));
  }
  function has(button) {
    return part(button) !== null;
  }
  function showDesktop() {
    find(panels, item => item.pressable === true && String(item).startsWith("QQuickItem")).press();
  }
  function press(button) {
    part(button).press();
  }
  function pickWallpaper() {
    Walls.show(ScreenList.primary);
  }
  // "front", "behind" the windows, or "gone"
  function picker() {
    const window = Desk.windows.find(w => w.name === "win-wallpaper");
    return !window.visible ? "gone" : window.layer < 2 ? "behind" : "front";
  }
  function wallpaper() {
    return S.Wallpapers.current;
  }
  function done() {
    return Desk.done;
  }
  function pressEscape() {
    Desk.pressEscape();
  }
}
