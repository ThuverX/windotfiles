pragma ComponentBehavior: Bound
import QtQuick 6.10
import qs.Commons
import qs.Widgets

// A plain question in the middle of the screen, with the apps that are still open.
Item {
  id: root
  required property var menu
  readonly property var order: [0, 2, 1, 3, 4]
  readonly property int high: menu.windows > 0 ? 226 : 174
  readonly property rect area: Qt.rect((menu.wide - 500) / 2, (menu.high - high) / 2 - 40 + 24 * (1 - menu.up), 500, high)
  readonly property var questions: ["Lock this PC?", "Put this PC to sleep?", "Sign out?", "Restart this PC?", "Shut down this PC?"]
  NAcrylic {
    anchors.fill: parent
    tint: Color.menuGlass
  }
  NText {
    x: 28
    y: 24
    height: 36
    text: root.questions[root.menu.current < 0 ? 4 : root.menu.current]
    family: Look.now.head
    font.weight: Look.now.strong
    pointSize: 17
  }
  Row {
    id: icons
    x: 28
    y: 78
    spacing: 8
    visible: root.menu.windows > 0
    Repeater {
      model: root.menu.tasks
      Image {
        required property var model
        visible: model.running && x < 300
        y: 2
        width: 24
        height: 24
        source: model.iconUrl
        cache: false
        mipmap: true
      }
    }
  }
  NText {
    x: 28
    y: 108
    height: 26
    visible: root.menu.windows > 0
    text: root.menu.stillOpen + (root.menu.danger ? ". Save your work first" : "")
    color: root.menu.danger ? Color.error : Color.textSecondary
  }
  component Choice: PowerTile {
    id: choice
    property bool quiet: false
    menu: root.menu
    y: root.high - 60
    width: name.implicitWidth + (quiet ? 24 : 40)
    height: 38
    come: 1
    colorIdle: chosen ? tone : quiet ? "transparent" : Color.control
    NText {
      id: name
      anchors.centerIn: parent
      text: choice.action.text
      font.weight: choice.index === 4 ? Style.fontWeightSemiBold : Style.fontWeightRegular
      color: choice.ink
    }
  }
  Row {
    x: 16
    Choice { index: 0; quiet: true }
    Choice { index: 2; quiet: true }
  }
  Row {
    anchors.right: parent.right
    anchors.rightMargin: 22
    spacing: 8
    Choice { index: 1 }
    Choice { index: 3 }
    Choice { index: 4 }
  }
}
