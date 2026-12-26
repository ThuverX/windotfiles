pragma ComponentBehavior: Bound
import QtQuick 6.10
import qs.Commons
import qs.Widgets

// Things you can show or hide: filled is shown. `key` holds the names of the hidden ones.
Flow {
  id: root
  property string key: ""
  property var model: []                 // [{ text, icon, name }]
  width: parent ? parent.width : 0
  spacing: 8
  bottomPadding: 10
  Repeater {
    model: root.model.length
    NPlate {
      id: chip
      required property int index
      readonly property var info: root.model[index]
      readonly property bool shown: !Settings[root.key].includes(info.name)
      width: label.implicitWidth + 52
      height: 36
      colorIdle: shown ? Color.accent : Color.over("#14ffffff")
      colorHover: shown ? Qt.lighter(Color.accent, 1.08) : Color.over("#1fffffff")
      onClicked: Settings.hide(root.key, info.name, shown)
      NIcon {
        x: 12
        height: parent.height
        icon: chip.info.icon
        awake: chip.hovering
        color: chip.shown ? Color.accentText : Color.textSecondary
      }
      NText {
        id: label
        x: 38
        height: parent.height
        text: chip.info.text
        pointSize: Style.fontSizeS
        color: chip.shown ? Color.accentText : Color.textSecondary
      }
    }
  }
}
