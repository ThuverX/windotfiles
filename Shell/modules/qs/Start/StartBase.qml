pragma ComponentBehavior: Bound
import QtQuick 6.10
import Quickshell
import waku.services as S
import qs.Commons
import qs.Data
import qs.Flyouts
import qs.Widgets

// What every Start menu does, whatever it looks like: starting apps, the right-click menu, power,
// and search. A look puts its picture inside and binds `query` to its search field.
Flyout {
  id: root
  key: "start"
  default property alias picture: scene.data
  property string query: ""
  property int current: 0
  readonly property bool searching: query.trim() !== ""
  // What was found: on this PC first, and the web always after that. Of the rows a look has `room` for, some are
  // kept for the web, so that nothing moves when suggestions come in.
  property int room: 9
  readonly property int webRoom: Settings.findWeb ? Math.max(2, Math.round(room / 3)) : 0
  readonly property var own: Apps.search(query, room - webRoom)
  readonly property var web: Web.rows(query, Math.min(6, room - own.length))
  readonly property var hits: own.concat(web)
  readonly property var chosen: hits.length > current ? hits[current] : null
  onQueryChanged: {
    current = 0;
    pin = -1;
    marked = "";
    Web.suggest(query);
    Files.ask(query);
  }
  // Files and suggestions come in later. What you went to with the arrows stays the one you are on.
  property string marked: ""             // its id; "" is whatever comes first
  function mark(): void {
    marked = current > 0 ? hits[current]?.id ?? "" : "";
  }
  onHitsChanged: {
    const at = marked === "" ? -1 : hits.findIndex(hit => hit.id === marked);
    if (at >= 0)
      current = at;
    else if (current >= hits.length)
      current = Math.max(0, hits.length - 1);
  }
  // Ctrl+Enter: to the web, whatever else was found
  function searchWeb(): void {
    if (web.length > 0)
      launch(web[0]);
  }
  // The arrow keys walk through the pins while nothing is typed; Enter opens the one you are on.
  property int pin: -1
  function walk(dx: int, dy: int, columns: int, list: var): void {
    if (list.length === 0)
      return;
    pin = pin < 0 ? 0 : Math.max(0, Math.min(list.length - 1, pin + dx + dy * columns));
  }
  function openPin(list: var): void {
    if (pin >= 0 && pin < list.length)
      launch(list[pin]);
  }
  signal reset

  onOpening: {
    pin = -1;
    TaskPins.refresh();
    reset();
    if (Settings.recommended)
      Recent.refreshSoon();
  }
  onVisibleChanged: if (!visible) {
    Web.stop();
    S.ControlCenter.cancelAction();
  }

  function move(step: int): void {
    current = Math.max(0, Math.min(hits.length - 1, current + step));
    mark();
  }
  function launch(entry: var): void {
    if (!entry)
      return;
    if (entry.copy !== undefined)
      Quickshell.clipboardText = entry.copy;
    else if (String(entry.page).startsWith("shell"))
      return settings(entry.page);
    else if (entry.page !== undefined)
      Controls.settings(entry.page);
    else if (entry.folder !== undefined)
      return Folders.open(entry.folder);
    else if (entry.path !== undefined)
      Starter.open(entry.path);
    else if (entry.web !== undefined)
      Starter.open(entry.url);
    else
      Starter.app(entry);
    Panels.closeAll();
  }
  // What you can do with something Start found, the first being what Enter does.
  function actions(entry: var): var {
    if (!entry)
      return [];
    if (entry.copy !== undefined)
      return [{ text: "Copy the answer", short: "Copy", icon: "document", run: () => launch(entry) }];
    if (entry.web !== undefined)
      return [{ text: entry.place === "" ? "Open website" : "Search " + entry.place, short: entry.place || "Open", icon: "globe", run: () => launch(entry) }].concat(Web.elsewhere(entry).map(site => ({
        text: "Search " + site.text, short: site.text, icon: site.icon,
        run: () => {
          Starter.open(site.url);
          Panels.closeAll();
        }
      })));
    const open = { text: "Open", short: "Open", icon: "new-window", run: () => launch(entry) };
    if (entry.path !== undefined)
      return [open, { text: "Open its folder", short: "Its folder", icon: "folder-open", run: () => openFolder({ path: entry.path.replace(/[\\/][^\\/]*$/, "") }) }];
    if (!Apps.isApp(entry))
      return [open];
    const pinned = Pins.has(entry.id);
    const onBar = TaskPins.pinOf(entry) !== "";
    return [
      open,
      { text: "Run as administrator", short: "As administrator", icon: "shield", run: () => runAsAdmin(entry) },
      { text: "Open file location", short: "File location", icon: "folder-open", run: () => showLocation(entry) },
      { text: pinned ? "Unpin from Start" : "Pin to Start", short: pinned ? "Unpin from Start" : "Pin to Start", icon: pinned ? "unpin" : "pin", run: () => Pins.toggle(entry.id) },
      { text: onBar ? "Unpin from taskbar" : "Pin to taskbar", short: onBar ? "Unpin from taskbar" : "Pin to taskbar", icon: onBar ? "unpin" : "pin", run: () => TaskPins.toggle(entry) }
    ];
  }
  function runAsAdmin(entry: var): void {
    S.AppsService.launchAsAdmin(entry.id);
    Panels.closeAll();
  }
  function showLocation(entry: var): void {
    S.AppsService.openLocation(entry.id);
    Panels.closeAll();
  }
  function openFile(file: var): void {
    Starter.open(file.path);
    Panels.closeAll();
  }
  function openFolder(folder: var): void {
    Controls.openFolder(folder.path);
    Panels.closeAll();
  }
  // Without a page: this shell's own settings, which lead on to Windows'
  function settings(page: string): void {
    if (page === "shell:picker") {
      Walls.show(screen);
      return;
    }
    Controls.goTo(page);
  }

  function appMenu(entry: var, item: Item, mouse: var): void {
    if (!Apps.isApp(entry))
      return;
    const pinned = Pins.has(entry.id);
    const rows = [
      { text: pinned ? "Unpin from Start" : "Pin to Start", icon: pinned ? "unpin" : "pin", action: () => Pins.toggle(entry.id) }
    ];
    const onBar = TaskPins.pinOf(entry) !== "";
    rows.push({ text: onBar ? "Unpin from taskbar" : "Pin to taskbar", icon: onBar ? "unpin" : "pin", action: () => TaskPins.toggle(entry) });
    if (pinned)
      rows.push({ text: "Move to front", icon: "sort-top", action: () => Pins.toFront(entry.id) });
    rows.push({ text: "Run as administrator", icon: "shield", action: () => runAsAdmin(entry) });
    rows.push({ text: "Open file location", icon: "folder-open", action: () => showLocation(entry) });
    rows.push({ text: "Uninstall", icon: "trash", action: () => settings("appsfeatures") });
    popup(item, mouse.x, mouse.y, rows, false);
  }
  // Sign out, restart and shut down go through waku, which wants to be asked twice; the menu comes
  // back with the row that would do it.
  property Item _powerItem: null
  function powerMenu(item: Item): void {
    _powerItem = item;
    const pending = S.ControlCenter.pendingAction;
    popup(item, item.width / 2 - 90, 0, [
      { text: "Lock", icon: "lock", action: () => { S.ControlCenter.requestAction("lock"); Panels.closeAll(); } },
      { text: "Sleep", icon: "sleep", action: () => { S.ControlCenter.requestAction("sleep"); Panels.closeAll(); } },
      { text: pending === "signOut" ? "Click again to sign out" : "Sign out", icon: "signout", action: () => confirm("signOut") },
      { text: pending === "shutdown" ? "Click again to shut down" : "Shut down", icon: "power", action: () => confirm("shutdown") },
      { text: pending === "restart" ? "Click again to restart" : "Restart", icon: "restart", action: () => confirm("restart") }
    ], true);
  }
  function confirm(id: string): void {
    if (Controls.confirm(id))
      Panels.closeAll();
    else
      powerMenu(_powerItem);
  }

  // Dragging pins into another order. A look says where the middle of a place is.
  readonly property alias sorter: pinSorter
  property var pinSpot: place => Qt.point(0, 0)
  property NSorter _sorter: NSorter {
    id: pinSorter
    count: Pins.apps.length
    spot: root.pinSpot
    onStarted: root.pin = -1
    onMoved: (from, to) => Pins.move(from, to)
  }
  // For tiles of one size, side by side
  function gridSpot(columns: int, width: real, height: real): var {
    return place => Qt.point(place % columns * width, Math.floor(place / columns) * height);
  }

  property PhonePanel _phone: PhonePanel {
    start: root
  }
  menu: MenuWindow {
    grabs: false
  }
  Item {
    id: scene
    anchors.fill: parent
  }
}
