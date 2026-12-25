import QtQuick 6.10
import waku
import qs.Commons
import qs.Widgets

// A right-click menu in a window of its own, so it gets real acrylic and can reach past the edge of
// what it was opened from. With `grabs` it takes the focus and closes when you click elsewhere;
// without, the window that opened it keeps the focus and closes it.
PanelWindow {
  id: root
  property bool grabs: true
  property var rows: []
  property real left: 0
  property real bottom: 0

  visible: false
  anchors.left: true
  anchors.bottom: true
  margins.left: Math.round(left)
  margins.bottom: Math.round(bottom)
  implicitWidth: menu.implicitWidth
  implicitHeight: menu.implicitHeight
  exclusionMode: ExclusionMode.Ignore
  layer: WlrLayer.Overlay
  keyboardFocus: grabs ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
  dismissOnEscape: true
  dismissOnBlur: true
  color: "transparent"
  backdrop: Backdrop.Blur

  // Above the taskbar, centred on x.
  function openAbove(on: var, x: real, model: var): void {
    visible = false;
    rows = model;
    screen = on;
    left = Math.max(12, Math.min(x - menu.implicitWidth / 2, on.width - menu.implicitWidth - 12));
    bottom = Style.above;
    visible = true;
  }
  // At a point of the screen: down and to the right, or up where there is no room.
  function openAt(on: var, x: real, y: real, model: var): void {
    visible = false;
    rows = model;
    screen = on;
    left = Math.max(8, Math.min(x, on.width - menu.implicitWidth - 8));
    const below = on.height - y - menu.implicitHeight;
    bottom = below >= Style.taskbarSpace ? below : Math.min(on.height - y, on.height - menu.implicitHeight - 8);
    visible = true;
  }

  Item {
    anchors.fill: parent
    NAcrylic {
      anchors.fill: parent
      tint: Color.menuGlass
    }
    NMenu {
      id: menu
      model: root.rows
      onTriggered: row => {
        root.visible = false;
        if (row.action)
          row.action();
      }
    }
  }
}
