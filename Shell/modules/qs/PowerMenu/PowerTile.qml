import QtQuick 6.10
import qs.Commons
import qs.Data
import qs.Widgets

// One choice of the power menu. The one you point at, or went to with the arrows, is in the accent colour,
// or in red when it closes your apps.
NPlate {
  id: root
  required property int index
  required property var menu
  readonly property var action: Session.actions[index]
  readonly property bool chosen: menu.current === index
  readonly property color tone: action.ends ? Color.danger : Color.accent
  readonly property color ink: !chosen ? Color.text : action.ends ? "#ffffff" : Color.accentText
  // Each comes in a little after the one before it
  property real come: Math.max(0, Math.min(1, menu.up * 1.6 - index * 0.12))
  colorIdle: chosen ? tone : Color.control
  colorHover: colorIdle
  colorPressed: Qt.alpha(tone, 0.8)
  opacity: come
  readonly property bool pointed: hovering && menu.moved
  onPointedChanged: if (pointed)
    menu.point(index)
  onClicked: menu.run(index)
}
