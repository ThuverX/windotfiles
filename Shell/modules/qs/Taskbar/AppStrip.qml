pragma ComponentBehavior: Bound
import QtQuick 6.10
import QtQuick.Window 6.10
import waku
import waku.services as S
import qs.Commons
import qs.Data
import qs.Widgets

// The pinned and running apps: pins in your order, then what else runs. Drag to change the order; that of
// pins is kept.
Item {
  id: root
  property var bar: null
  property var previews: null
  property bool monitorExclusive: Settings.ownApps
  property real room: 1200               // how wide it may get before the buttons close up
  readonly property bool tabs: Look.bar.apps === "tab"
  readonly property int cell: tabs ? Math.min(184, Math.max(36, room / Math.max(1, apps.count))) : Math.min(Style.taskbarCell, Math.max(28, room / Math.max(1, apps.count)))
  height: Style.taskbar
  width: layout.width

  // ---- the order. waku has one too, but only takes over ours when something is pinned or unpinned.
  property var loose: []                 // ids of apps that only run, after you moved one
  property int changes: 0                // counts buttons that came and went
  function idOf(button: Item): string {
    return button.model ? button.model.uniqueId || "window " + button.model.hwnd : button.modelData;
  }
  // Running apps that waku does not see the pin of: their id to that of the pin
  readonly property var homes: {
    void changes;
    const found = {};
    for (const row of rows())
      if (row.running && !row.pinned) {
        const pin = TaskPins.pinOfWindow(row);
        if (pin !== "" && pin !== row.uniqueId)
          found[row.uniqueId || "window " + row.hwnd] = pin;
      }
    return found;
  }
  function pinIdOf(button: Item): string {
    return homes[idOf(button)] ?? idOf(button);
  }
  // A pin gives its place to its app that runs under another name.
  function covered(row: var): bool {
    return !row.running && Object.values(homes).includes(row.uniqueId);
  }
  function pinnedPlace(button: Item): int {
    const known = !button.model || button.model.pinned || homes[idOf(button)] !== undefined;
    return known ? TaskPins.order.indexOf(pinIdOf(button)) : -1;
  }
  function rank(button: Item): real {
    const pin = pinnedPlace(button);
    if (pin >= 0)
      return pin + (homes[idOf(button)] ? 0.5 : 0);
    const own = loose.indexOf(idOf(button));
    if (own >= 0)
      return 2000 + own;
    const index = button.model ? button.model.index : 0;
    return (button.model && button.model.pinned ? 1000 : 3000) + index;
  }
  // The buttons in order, and where each begins
  readonly property var layout: {
    void changes;
    const buttons = [];
    for (const kind of [tabButtons, appButtons, freshButtons])
      for (let i = 0; i < kind.count; ++i)
        if (kind.itemAt(i) && !(kind.itemAt(i).model && covered(kind.itemAt(i).model)))
          buttons.push(kind.itemAt(i));
    const ranks = new Map(buttons.map(button => [button, rank(button)]));
    buttons.sort((a, b) => ranks.get(a) - ranks.get(b) || (a.model && b.model ? a.model.index - b.model.index : 0));
    const starts = [];
    let x = 0;
    for (const button of buttons) {
      starts.push(x);
      x += button.visible ? button.width : 0;
    }
    return { buttons: buttons, starts: starts, width: x };
  }
  NSorter {
    id: order
    count: root.layout.buttons.length
    spot: place => Qt.point(root.layout.starts[place] + root.layout.buttons[place].width / 2, 0)
    // Pins among pins, the rest among the rest
    allowed: (from, to) => (root.pinnedPlace(root.layout.buttons[from]) >= 0) === (root.pinnedPlace(root.layout.buttons[to]) >= 0)
    onStarted: {
      if (root.previews)
        root.previews.dismiss();
      Panels.closeAll();
    }
    onMoved: (from, to) => {
      const buttons = root.layout.buttons;
      const id = root.pinIdOf(buttons[from]), other = root.pinIdOf(buttons[to]);
      const pinned = root.pinnedPlace(buttons[from]) >= 0;
      const ids = Array.from(new Set(buttons.filter(b => (root.pinnedPlace(b) >= 0) === pinned).map(b => root.pinIdOf(b)))).filter(i => i !== id);
      ids.splice(ids.indexOf(other) + (from < to ? 1 : 0), 0, id);
      if (id === other)
        return;
      if (pinned)
        TaskPins.arrange(ids);
      else
        root.loose = ids;
    }
  }

  S.TaskbarModel {
    id: apps
    service: S.TaskbarService
    window: root.Window.window
    grouping: !root.tabs
    showOnlyVisible: true
    monitorExclusive: root.monitorExclusive
  }

  AppMenu {
    id: menus
    source: apps
  }
  // Pins from Start. One taskbar looks after them for all.
  function rows(): var {
    const from = tabs ? tabButtons : appButtons;
    return Array.from({ length: from.count }, (_, i) => from.itemAt(i)?.model).filter(row => row);
  }
  PinKeeper {
    id: keeper
    on: root.bar.full
    source: apps
    rows: root.rows
  }
  // Win and a number
  Connections {
    target: Helper
    enabled: root.bar.full
    function onAppPressed(number: int): void {
      if (number <= root.layout.buttons.length)
        root.layout.buttons[number - 1].press();
    }
  }

  function hover(button: var, row: var): void {
    if (previews && row.running && !order.holding)
      previews.pointAt(button, bar.screen, bar.centreOf(button), row);
  }
  function unhover(button: var): void {
    if (previews)
      previews.leave(button);
  }
  function pick(row: var): void {
    if (previews)
      previews.dismiss();
    Panels.closeAll();
    const index = row.index;
    if (row.running)
      apps.activate(index);
    else
      Starter.pin(row.uniqueId, () => apps.activate(index));
  }
  // waku's own middleClick closes an app that runs, so this does not use it.
  function pickMiddle(row: var): void {
    if (!row.running) {
      pick(row);
      return;
    }
    if (previews)
      previews.dismiss();
    if (Settings.middleCloses)
      apps.closeAll(row.index);
    else
      menus.another(row);
  }
  function menu(button: var, row: var): void {
    if (previews)
      previews.dismiss();
    Panels.closeAll();
    Panels.menuRequested(bar.screen, bar.centreOf(button), menus.app(row, homes[row.uniqueId] ?? ""));
  }

  Repeater {
    id: tabButtons
    onItemAdded: root.changes++
    onItemRemoved: root.changes++
    model: root.tabs ? apps : null
    delegate: TabButton {
      id: tab
      visible: !root.covered(model)
      place: root.layout.buttons.indexOf(tab)
      sorter: order
      x: root.layout.starts[place] ?? 0
      cell: root.cell
      onClicked: root.pick(model)
      onMiddleClicked: root.pickMiddle(model)
      onRightClicked: root.menu(tab, model)
      onEntered: root.hover(tab, model)
      onExited: root.unhover(tab)
    }
  }
  Repeater {
    id: appButtons
    onItemAdded: root.changes++
    onItemRemoved: root.changes++
    model: root.tabs ? null : apps
    delegate: AppButton {
      id: button
      visible: !root.covered(model)
      place: root.layout.buttons.indexOf(button)
      sorter: order
      x: root.layout.starts[place] ?? 0
      cell: root.cell
      onClicked: root.pick(model)
      onMiddleClicked: root.pickMiddle(model)
      onRightClicked: root.menu(button, model)
      onEntered: root.hover(button, model)
      onExited: root.unhover(button)
    }
  }
  Repeater {
    id: freshButtons
    model: keeper.waiting
    onItemAdded: root.changes++
    onItemRemoved: root.changes++
    delegate: TaskbarItem {
      id: fresh
      required property string modelData
      readonly property var entry: S.AppsService.byId(TaskPins.pins[modelData]?.entry ?? "")
      readonly property var model: null
      place: root.layout.buttons.indexOf(fresh)
      active: Starter.starting[modelData] === true
      sorter: order
      x: root.layout.starts[place] ?? 0
      cell: Math.min(root.cell, Style.taskbarCell)
      visible: entry !== null
      onClicked: {
        Panels.closeAll();
        Starter.pin(modelData, () => Starter.app(entry));
      }
      onRightClicked: Panels.menuRequested(root.bar.screen, root.bar.centreOf(fresh), [
        { text: entry.name, icon: "new-window", action: () => Starter.app(entry) },
        { text: "Unpin from taskbar", icon: "unpin", action: () => TaskPins.toggle(entry) }
      ])
      Image {
        anchors.centerIn: parent
        width: Math.min(Style.taskbarIcon, fresh.side - 6)
        height: width
        source: fresh.entry ? Apps.icon(fresh.entry) : ""
        sourceSize: Qt.size(64, 64)
        mipmap: true
      }
      Tooltip {
        text: fresh.entry ? fresh.entry.name : ""
      }
    }
  }
}
