pragma ComponentBehavior: Bound
import QtQuick 6.10
import waku
import qs.Commons
import qs.Data
import qs.Widgets

// Everything that is still open, side by side: go to it, close it, or leave with the buttons under it.
Item {
  id: root
  required property var menu
  readonly property int gap: 20
  readonly property int count: Math.max(1, menu.windows)
  // As many next to each other as makes them largest
  readonly property int columns: {
    let best = 1, size = 0;
    for (let n = 1; n <= count; n++) {
      const wide = Math.min((room.width + gap) / n - gap, ((room.height + gap) / Math.ceil(count / n) - gap - 40) * 1.6);
      if (wide > size) {
        size = wide;
        best = n;
      }
    }
    return best;
  }
  readonly property int rows: Math.ceil(count / columns)
  readonly property int cardHeight: Math.min(440, (room.height + gap) / rows - gap, ((room.width + gap) / columns - gap) / 1.6 + 40)
  readonly property int cardWidth: (cardHeight - 40) * 1.6

  NText {
    x: room.x
    y: 44
    height: 50
    text: root.menu.windows > 0 ? root.menu.stillOpen : "Nothing is open any more"
    family: Look.now.head
    font.weight: Look.now.strong
    pointSize: 22
    color: root.menu.danger && root.menu.windows > 0 ? Color.error : Color.text
    opacity: root.menu.up
    Behavior on color {
      ColorAnimation {
        duration: Style.animationFast
      }
    }
  }
  Item {
    id: room
    x: 72
    y: 116
    width: parent.width - 144
    height: buttons.y - y - 36
    // They step back when what you are about to do closes them
    readonly property bool back: root.menu.danger
    property real away: back ? 1 : 0
    Behavior on away {
      NumberAnimation {
        duration: Style.animationNormal
        easing.type: Easing.OutCubic
      }
    }
    scale: 0.92 + 0.08 * root.menu.up - 0.05 * away
    opacity: root.menu.up * (1 - 0.55 * away)
    Flow {
      anchors.centerIn: parent
      width: root.columns * (root.cardWidth + root.gap) - root.gap
      spacing: root.gap
      Repeater {
        model: root.menu.tasks
        NPlate {
          id: card
          required property var model
          visible: model.running
          width: root.cardWidth
          height: root.cardHeight
          radius: 12
          colorIdle: Color.control
          colorHover: Color.controlHover
          acceptedButtons: Qt.LeftButton | Qt.MiddleButton
          onClicked: {
            if (!model.active)
              root.menu.tasks.activate(model.index);
            root.menu.visible = false;
          }
          onMiddleClicked: root.menu.tasks.closeWindow(model.index)
          Image {
            x: 12
            y: 10
            width: 20
            height: 20
            source: card.model.iconUrl
            cache: false
            mipmap: true
          }
          NText {
            x: 42
            width: parent.width - 88
            height: 40
            text: card.model.title
          }
          WindowThumbnail {
            id: picture
            x: 8
            y: 40
            width: parent.width - 16
            height: parent.height - 48
            hwnd: card.model.hwnd
            active: root.menu.visible && card.visible
          }
          // Windows keeps no picture of some minimized windows
          Image {
            visible: !picture.available
            anchors.centerIn: picture
            width: 64
            height: 64
            source: card.model.iconUrl
            cache: false
            mipmap: true
          }
          NIconButton {
            parent: card
            z: 2
            x: parent.width - width - 4
            y: 4
            baseSize: 32
            iconSize: 7.5
            icon: "close"
            visible: card.hovering || hovering
            onClicked: root.menu.tasks.closeWindow(card.model.index)
          }
        }
      }
    }
  }
  Row {
    id: buttons
    anchors.horizontalCenter: parent.horizontalCenter
    y: parent.height - 108 + 60 * (1 - root.menu.up)
    spacing: 10
    Repeater {
      model: Session.actions.length
      PowerTile {
        id: tile
        menu: root.menu
        width: label.implicitWidth + 72
        height: 52
        radius: 26
        NIcon {
          x: 22
          height: parent.height
          icon: tile.action.icon
          awake: tile.chosen
          pointSize: 13
          color: tile.ink
        }
        NText {
          id: label
          x: 50
          height: parent.height
          text: tile.action.text
          pointSize: Style.fontSizeL
          font.weight: Style.fontWeightSemiBold
          color: tile.ink
        }
      }
    }
  }
}
