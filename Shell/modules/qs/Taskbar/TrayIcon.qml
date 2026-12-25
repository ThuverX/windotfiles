import QtQuick 6.10
import waku
import waku.services as S
import qs.Commons
import qs.Widgets

// Another program's tray icon. Clicks go to the program; Ctrl+click moves the icon between the
// taskbar and the hidden ones. waku saves which is which.
NPlate {
  id: root
  required property var model
  property bool named: false
  readonly property bool hiddenIcon: model.hidden === true
  signal used
  visible: !hiddenIcon
  width: hiddenIcon ? 0 : 32
  height: 40
  colorHover: Color.plateHover
  colorPressed: Color.platePressed

  onClicked: mouse => {
    if (mouse.modifiers & Qt.ControlModifier) {
      root.pins.setPinned(model.id, !root.pins.isPinned(model.id));
      return;
    }
    S.Systray.click(model.id, Qt.LeftButton);
    root.used();
  }
  doubles: true
  onDoubleClicked: S.Systray.doubleClick(model.id)
  onRightClicked: {
    S.Systray.click(model.id, Qt.RightButton);
    root.used();
  }
  onMiddleClicked: S.Systray.click(model.id, Qt.MiddleButton)
  property var pins: null

  Image {
    x: root.named ? 12 : (parent.width - width) / 2
    anchors.verticalCenter: parent.verticalCenter
    width: root.named ? 20 : 16
    height: width
    source: root.model.iconUrl
    cache: false
    smooth: true
    mipmap: true
  }
  NText {
    visible: root.named
    x: 44
    width: parent.width - 56
    height: parent.height
    text: String(root.model.tooltip || root.model.exe || "").split("\n")[0]
    pointSize: Style.fontSizeS
  }
  Tooltip {
    text: root.named ? "" : root.model.tooltip
  }
}
