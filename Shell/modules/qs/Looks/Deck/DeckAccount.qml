import QtQuick 6.10
import waku.services as S
import qs.Widgets

// The bottom row: who you are, settings, power. With `keycaps` the last two are hardware keys.
Item {
  id: root
  required property var start
  property bool keycaps: false
  height: 42
  NIconRow {
    y: 2
    inset: 12
    icon: "user"
    text: S.ControlCenter.userName
    onClicked: root.start.settings("yourinfo")
  }
  Row {
    visible: !root.keycaps
    anchors.right: parent.right
    y: 2
    NIconButton {
      baseSize: 40
      icon: "settings"
      onClicked: root.start.settings("")
    }
    NIconButton {
      id: power
      baseSize: 40
      icon: "power"
      onClicked: root.start.powerMenu(power)
    }
  }
  Row {
    visible: root.keycaps
    anchors.right: parent.right
    y: -2
    spacing: 8
    NKeyCap {
      width: 48
      height: 42
      icon: "settings"
      tip: "SETTINGS"
      onHint: text => root.start.hint = text
      onClicked: root.start.settings("")
    }
    NKeyCap {
      id: powerKey
      width: 48
      height: 42
      cap: "#b23a2e"
      ink: "#ffffff"
      icon: "power"
      tip: "POWER"
      onHint: text => root.start.hint = text
      onClicked: root.start.powerMenu(powerKey)
    }
  }
}
