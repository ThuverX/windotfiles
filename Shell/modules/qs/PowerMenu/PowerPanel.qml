pragma ComponentBehavior: Bound
import QtQuick 6.10
import waku.services as S
import qs.Commons
import qs.Widgets

// A panel along the right side with everything that is still open: go to it, close it, or leave.
Item {
  id: root
  required property var menu
  readonly property var order: [4, 3, 1, 0, 2]
  readonly property bool behind: true    // comes up from behind the taskbar
  readonly property int high: menu.high - Style.above - (Style.gap > 0 ? 12 : 0)
  readonly property rect area: Qt.rect(menu.wide - 380 - (Style.gap > 0 ? 12 : 0), menu.risen(high), 380, high)
  NAcrylic {
    anchors.fill: parent
  }
  NText {
    x: 24
    y: 22
    width: parent.width - 48
    height: 36
    text: S.ControlCenter.userName
    family: Look.now.head
    font.weight: Look.now.strong
    pointSize: 16
  }
  NText {
    x: 24
    y: 58
    height: 24
    text: root.menu.windows > 0 ? root.menu.stillOpen : "Nothing is open any more"
    color: root.menu.danger && root.menu.windows > 0 ? Color.error : Color.textSecondary
  }
  Flickable {
    id: list
    x: 12
    y: 100
    width: parent.width - 24
    height: buttons.y - y - 12
    contentHeight: rows.implicitHeight
    boundsBehavior: Flickable.StopAtBounds
    clip: true
    Column {
      id: rows
      width: parent.width
      Repeater {
        model: root.menu.tasks
        NPlate {
          id: row
          required property var model
          visible: model.running
          width: rows.width
          height: 44
          acceptedButtons: Qt.LeftButton
          onClicked: {
            if (!model.active)
              root.menu.tasks.activate(model.index);
            root.menu.visible = false;
          }
          Image {
            x: 12
            y: 12
            width: 20
            height: 20
            source: row.model.iconUrl
            cache: false
            mipmap: true
          }
          NText {
            x: 44
            width: parent.width - 88
            height: parent.height
            text: row.model.title
          }
          NIconButton {
            parent: row
            z: 2
            x: parent.width - width - 6
            y: 6
            iconSize: 7.5
            icon: "close"
            visible: row.hovering || hovering
            onClicked: root.menu.tasks.closeWindow(row.model.index)
          }
        }
      }
    }
  }
  NScrollRail {
    visible: list.contentHeight > list.height
    target: list
    anchors.right: parent.right
    y: list.y
    height: list.height
  }
  Column {
    id: buttons
    x: 16
    y: parent.height - height - 16
    width: parent.width - 32
    spacing: 8
    PowerTile {
      id: main
      index: 4
      menu: root.menu
      width: parent.width
      height: 52
      come: 1
      NText {
        anchors.centerIn: parent
        text: main.action.text
        font.weight: Style.fontWeightSemiBold
        pointSize: Style.fontSizeL
        color: main.ink
      }
    }
    Row {
      spacing: 8
      Repeater {
        model: [3, 1, 0, 2]
        PowerTile {
          id: tile
          required property int modelData
          index: modelData
          menu: root.menu
          width: (buttons.width - 24) / 4
          height: 40
          come: 1
          NText {
            anchors.centerIn: parent
            text: tile.action.text
            color: tile.ink
          }
        }
      }
    }
  }
}
