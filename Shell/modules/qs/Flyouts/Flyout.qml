import QtQuick 6.10
import waku
import qs.Commons
import qs.Data
import qs.Widgets

// A window that slides out from behind the taskbar, with Windows' own blur, corners and shadow.
// Declare `key` and put the content inside. It closes on Escape or a click anywhere else.
PanelWindow {
  id: root
  property string key: ""
  property int panelWidth: 360
  property int panelHeight: 400
  property color glass: Color.flyoutGlass
  property real slide: 0                 // 0 behind the taskbar, 1 in place
  readonly property int restingGap: Style.above
  // Without a gap the sheet goes on behind the taskbar, so its round lower corners do not show.
  readonly property int tuck: Style.gap === 0 ? 8 : 0
  readonly property bool shown: visible && slide > 0.08   // for content that comes in after the sheet
  // Where the sheet is on its screen once it is in place
  readonly property real originX: anchors.left ? margins.left : anchors.right ? (screen ? screen.width : 1920) - margins.right - panelWidth : ((screen ? screen.width : 1920) - panelWidth) / 2
  readonly property real originY: (screen ? screen.height : 1080) - restingGap - panelHeight
  // Expressive: 0 to 1 while the content catches up with the sheet. Otherwise it is simply 1.
  property real arrive: 1
  property bool lags: true               // false for content that covers the sheet to its edges
  default property alias body: holder.data
  signal opening
  // How far below its place a sheet of this height starts: out of sight, only behind the taskbar, or not at all
  function drop(height: real): real {
    return Settings.rise === "still" ? 0 : Settings.rise === "short" ? restingGap - tuck : height + restingGap;
  }

  // ---- a right-click menu, for a panel that gives itself one
  property MenuWindow menu: null
  // Opens it at a point of `item`; `up` puts it above that point.
  function popup(item: Item, x: real, y: real, rows: var, up: bool): void {
    const p = item.mapToItem(holder, x, y);
    const height = rows.reduce((h, row) => h + (row.separator ? 9 : 32), 8);
    menu.openAt(screen, originX + p.x, originY + p.y - (up ? height + 4 : 0), rows);
  }
  // For the switches: Bluetooth, do not disturb, the microphone and so on
  function switchMenu(id: string, item: Item, mouse: var): void {
    const page = Controls.allToggles.find(t => t.id === id).page;
    popup(item, mouse.x, mouse.y, [{ text: "Go to settings", icon: "settings", action: () => Controls.goTo(page) }], false);
  }

  name: "win-" + key
  visible: false
  anchors.bottom: true
  margins.bottom: Math.round(restingGap - tuck - (1 - slide) * drop(panelHeight))
  implicitWidth: panelWidth
  implicitHeight: panelHeight + tuck
  exclusionMode: ExclusionMode.Ignore
  layer: WlrLayer.Overlay
  keyboardFocus: WlrKeyboardFocus.OnDemand
  dismissOnEscape: true
  dismissOnBlur: true
  hideDelay: atOnce ? 0 : Style.leave
  color: "transparent"
  backdrop: Backdrop.Blur

  // ---- coming and going. Asked back halfway, it turns round where it is.
  property bool atOnce: false
  property bool lostFocus: false         // it closed because you went elsewhere
  function appear(): void {
    // waku only gives the focus to a window that was gone, so one still sliding out goes first.
    if (backingWindowVisible && lostFocus) {
      atOnce = true;
      visible = true;
      visible = false;
      atOnce = false;
    }
    visible = true;
  }
  onVisibleChanged: {
    if (atOnce)
      return;
    if (visible) {
      leave.stop();
      if (Panels.open !== key)
        Panels.open = key;
      opening();
      enter.restart();
      if (Style.expressive && slide < 0.2)
        settle.restart();
    } else {
      lostFocus = Panels.open === key;
      if (menu)
        menu.visible = false;
      enter.stop();
      leave.restart();
      Panels.dismissed(key);
    }
  }
  // Later, because waku raises this window itself right after it is shown.
  onBackingWindowVisibleChanged: {
    if (backingWindowVisible)
      Qt.callLater(() => Panels.raiseTaskbar());
    else if (!visible && !atOnce)
      slide = 0;
  }

  property Connections _panels: Connections {
    target: Panels
    function onOpenChanged(): void {
      const mine = Panels.open === root.key;
      if (mine && !root.visible && Panels.screen) {
        root.screen = Panels.screen;
        // A screen on its side can be too narrow; then it opens on the main one.
        if (root.panelWidth > root.screen.width + 16 && ScreenList.primary.width > root.screen.width) {
          root.screen = ScreenList.primary;
          Panels.screen = ScreenList.primary;
        }
      }
      if (mine && !root.visible)
        root.appear();
      else
        root.visible = mine;
    }
  }
  property NumberAnimation _enter: NumberAnimation {
    id: enter
    target: root
    property: "slide"
    to: 1
    duration: Style.enter
    easing.type: Easing.BezierSpline
    easing.bezierCurve: Style.decelerate
  }
  property NumberAnimation _settle: NumberAnimation {
    id: settle
    target: root
    property: "arrive"
    from: 0
    to: 1
    duration: Style.ms(620)
    easing.type: Easing.BezierSpline
    easing.bezierCurve: Style.decelerate
  }
  property NumberAnimation _leave: NumberAnimation {
    id: leave
    target: root
    property: "slide"
    to: 0
    duration: Style.leave
    easing.type: Easing.BezierSpline
    easing.bezierCurve: Style.accelerate
  }

  Item {
    anchors.fill: parent
    NAcrylic {
      anchors.fill: parent
      tint: root.glass
    }
    Item {
      id: holder
      width: parent.width
      height: root.panelHeight
      y: root.lags ? 64 * (1 - root.arrive) : 0
      opacity: root.lags ? Math.min(1, root.arrive * 1.8) : 1
    }
    // While a menu is open, the next press only closes it.
    MouseArea {
      anchors.fill: parent
      visible: root.menu !== null && root.menu.visible
      acceptedButtons: Qt.AllButtons
      onPressed: root.menu.visible = false
    }
    // On its way out nothing in it can be pressed any more.
    MouseArea {
      anchors.fill: parent
      visible: !root.visible
      acceptedButtons: Qt.AllButtons
      hoverEnabled: true
    }
  }
}
