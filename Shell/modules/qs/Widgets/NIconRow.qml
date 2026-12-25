import QtQuick 6.10
import qs.Commons

// A line you can press: an icon and a few words.
NPlate {
  id: root
  property string icon: ""
  property string text: ""
  property real inset: 14                // before the icon
  property color tint: Color.text        // of the icon
  property bool bold: false
  implicitWidth: label.x + label.implicitWidth + 18
  implicitHeight: 40
  NIcon {
    x: root.inset
    height: parent.height
    icon: root.icon
    awake: root.hovering || root.active
    color: root.tint
  }
  NText {
    id: label
    x: root.inset + 30
    width: Math.min(implicitWidth, root.width - x - 6)
    height: parent.height
    text: root.text
    font.weight: root.bold ? 700 : 400
  }
}
