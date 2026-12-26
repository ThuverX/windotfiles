pragma ComponentBehavior: Bound
import QtQuick 6.10
import waku
import waku.services as S
import qs.Commons
import qs.Data

// The menu to lock, sleep, sign out, restart or shut down. The style in use draws it, and says where it is.
//   Left, Right, Up, Down   another one        Enter   do it
//   Escape, or a click beside it               back
PanelWindow {
  id: root
  property int current: -1               // nothing yet, so Enter alone never shuts anything down
  property real up: 0                    // 0 gone, 1 in place
  property int doing: -1                 // what was chosen, while the menu takes its leave
  property real end: 0                   // 0 to 1, how far that is
  readonly property bool danger: Session.actions[current]?.ends === true
  property int windows: 0                // how many were open when the menu came
  readonly property string stillOpen: windows === 1 ? "1 window is still open" : windows + " windows are still open"
  readonly property string warning: !danger || windows === 0 ? "" : stillOpen + ". Save your work first"
  readonly property alias tasks: every
  property bool ready: false             // the second half of a double click on the button must not choose
  property bool moved: false             // the mouse did. Where it happens to rest chooses nothing.
  // waku rounds the corners of a blurred window. Alone on one screen it can go past the edges, so they do not show.
  readonly property int bleed: ScreenList.screens.length === 1 ? 8 : 0

  property var rest: null                // where the mouse was when the menu came
  function point(index: int): void {
    current = index;
  }
  function run(index: int): void {
    if (!ready || index < 0 || doing >= 0)
      return;
    current = doing = index;
    const time = Style.ms(Session.style.farewell ?? 0);
    if (time === 0) {
      Session.run(Session.actions[index].id);
      return;
    }
    farewell.duration = time;
    farewell.restart();
  }
  property NumberAnimation _farewell: NumberAnimation {
    id: farewell
    target: root
    property: "end"
    from: 0
    to: 1
    onFinished: if (root.doing >= 0)
      Session.run(Session.actions[root.doing].id)
  }
  function recount(): void {
    windows = count();
  }
  function count(): int {
    let open = 0;
    for (let i = 0; i < apps.count; i++)
      if (apps.itemAt(i)?.running)
        open++;
    return open;
  }
  function step(by: int): void {
    // As the style has them, from the first to the last
    const order = drawn.item?.order ?? Session.actions.map((action, i) => i);
    const at = order.indexOf(current);
    current = order[at < 0 ? (by > 0 ? 0 : order.length - 1) : (at + by + order.length) % order.length];
  }

  name: "win-power"
  visible: Session.showing !== null
  property var on: null                  // stays while it goes
  screen: on ?? ScreenList.primary
  // Where the style wants to be: its `area` on the screen, or all of it
  readonly property int wide: screen ? screen.width : 1920
  readonly property int high: screen ? screen.height : 1080
  readonly property bool whole: drawn.item?.area === undefined
  readonly property rect area: whole ? Qt.rect(-bleed, -bleed, wide + 2 * bleed, high + 2 * bleed) : drawn.item.area
  // The top of something this high that comes up from behind the taskbar, like the other panels
  function risen(height: int): real {
    const from = Settings.rise === "still" ? 0 : Settings.rise === "short" ? Style.above : height + Style.above;
    return high - Style.above - height + (1 - up) * from;
  }
  anchors.left: true
  anchors.bottom: true
  margins.left: Math.round(area.x)
  margins.bottom: Math.round(high - area.y - area.height)
  implicitWidth: Math.round(area.width)
  implicitHeight: Math.round(area.height)
  exclusionMode: ExclusionMode.Ignore
  layer: WlrLayer.Overlay
  keyboardFocus: WlrKeyboardFocus.OnDemand
  dismissOnEscape: true
  dismissOnBlur: true
  hideDelay: Style.ms(200)
  color: "transparent"
  backdrop: Backdrop.Blur

  onBackingWindowVisibleChanged: if (backingWindowVisible && drawn.item?.behind)
    Qt.callLater(() => Panels.raiseTaskbar())

  property Connections _session: Connections {
    target: Session
    function onShowingChanged(): void {
      if (Session.showing)
        root.on = Session.showing;
      root.visible = Session.showing !== null;
    }
  }
  onVisibleChanged: {
    ready = false;
    if (visible) {
      current = -1;
      moved = false;
      doing = -1;
      end = 0;
      windows = count();
      rest = null;
      keys.forceActiveFocus();
      waiting.restart();
    } else {
      farewell.stop();
      Session.showing = null;
    }
    up = visible ? 1 : 0;
  }
  property Timer _waiting: Timer {
    id: waiting
    interval: 350
    onTriggered: root.ready = true
  }
  Behavior on up {
    NumberAnimation {
      duration: Style.ms(root.visible ? 360 : 200)
      easing.type: Easing.BezierSpline
      easing.bezierCurve: root.visible ? Style.decelerate : Style.accelerate
    }
  }

  Item {
    id: keys
    anchors.fill: parent
    anchors.margins: root.whole ? root.bleed : 0
    focus: true
    HoverHandler {
      onPointChanged: {
        const at = point.position;
        if (!root.ready || root.rest === null)
          root.rest = at;
        else if (Math.abs(at.x - root.rest.x) + Math.abs(at.y - root.rest.y) > 4)
          root.moved = true;
      }
    }
    Keys.onPressed: event => {
      event.accepted = true;
      if (event.key === Qt.Key_Left || event.key === Qt.Key_Up || event.key === Qt.Key_Backtab)
        root.step(-1);
      else if (event.key === Qt.Key_Right || event.key === Qt.Key_Down || event.key === Qt.Key_Tab)
        root.step(1);
      else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
        root.run(root.current);
      else if (event.key === Qt.Key_Escape)
        root.visible = false;
      else if (!drawn.item?.type || !drawn.item.type(event.text, event.key === Qt.Key_Backspace))
        event.accepted = false;
    }
    Rectangle {
      visible: root.whole
      anchors.fill: parent
      anchors.margins: -root.bleed
      color: Color.backing("#0b0c12")
      opacity: (Color.dark ? 0.66 : 0.84) * root.up
    }
    MouseArea {
      anchors.fill: parent
      hoverEnabled: true
      onClicked: if (root.ready && root.whole)
        root.visible = false
    }
    // Every window, to know how many there are
    S.TaskbarModel {
      id: every
      service: S.TaskbarService
      window: root.backingWindow
      grouping: false
      showOnlyVisible: true
    }
    Repeater {
      id: apps
      model: every
      Item {
        required property bool running
        onRunningChanged: if (root.visible)
          Qt.callLater(root.recount)
        Component.onDestruction: Qt.callLater(root.recount)
      }
    }
    Loader {
      id: drawn
      anchors.fill: parent
      Component.onCompleted: load()
      function load(): void {
        setSource(Session.file, { menu: root });
      }
    }
    Connections {
      target: Session
      function onFileChanged(): void {
        drawn.load();
      }
    }
  }
}
