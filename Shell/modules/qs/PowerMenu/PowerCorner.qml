pragma ComponentBehavior: Bound
import QtQuick 6.10
import qs.Commons
import qs.Data
import qs.Widgets

// A popup over the button you pressed: what you mostly come for is large, the rest is small.
Item {
  id: root
  required property var menu
  readonly property var order: [4, 3, 1, 0, 2]
  readonly property bool behind: true    // comes up from behind the taskbar
  readonly property int high: menu.windows > 0 ? 330 : 298
  readonly property rect area: Qt.rect(Math.max(12, Math.min(menu.wide - 300 - 12, (Session.at < 0 ? menu.wide / 2 : Session.at) - 150)), menu.risen(high), 300, high)
  NAcrylic {
    anchors.fill: parent
    tint: Color.menuGlass
  }
  PowerTile {
    id: main
    index: 4
    menu: root.menu
    x: 8
    y: 8
    width: parent.width - 16
    height: 136
    come: 1
    NIcon {
      x: 20
      y: 18
      height: 40
      icon: main.action.icon
      awake: main.chosen
      pointSize: 24
      color: main.ink
    }
    NText {
      x: 20
      y: 84
      height: 36
      text: main.action.text
      family: Look.now.head
      font.weight: Look.now.strong
      pointSize: 17
      color: main.ink
    }
  }
  Repeater {
    model: [3, 1]
    PowerTile {
      id: half
      required property int modelData
      index: modelData
      menu: root.menu
      x: index === 3 ? 8 : root.width / 2 + 3
      y: 150
      width: root.width / 2 - 11
      height: 64
      come: 1
      NIcon {
        x: 16
        height: parent.height
        icon: half.action.icon
        awake: half.chosen
        color: half.ink
      }
      NText {
        x: 44
        height: parent.height
        text: half.action.text
        color: half.ink
      }
    }
  }
  Repeater {
    model: [0, 2]
    PowerTile {
      id: small
      required property int modelData
      index: modelData
      menu: root.menu
      x: 8
      y: index === 0 ? 220 : 254
      width: root.width - 16
      height: 34
      come: 1
      colorIdle: chosen ? tone : "transparent"
      NText {
        x: 16
        height: parent.height
        text: small.action.text
        color: small.ink
      }
    }
  }
  NText {
    x: 24
    y: 294
    height: 26
    visible: root.menu.windows > 0
    text: root.menu.stillOpen
    pointSize: Style.fontSizeS
    color: root.menu.danger ? Color.error : Color.textSecondary
  }
}
