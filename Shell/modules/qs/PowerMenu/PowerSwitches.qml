pragma ComponentBehavior: Bound
import QtQuick 6.10
import qs.Commons
import qs.Data
import qs.Widgets

// A panel with a switch for each. What ends your session is under a red cover, which lifts when you point at it.
Item {
  id: root
  required property var menu
  Item {
    id: panel
    readonly property int part: Math.min(210, (root.width - 120) / 5)
    width: part * 5 + 40
    height: 380
    anchors.horizontalCenter: parent.horizontalCenter
    y: (parent.height - height) / 2 + 60 * (1 - root.menu.up)
    opacity: root.menu.up
    Rectangle {
      anchors.fill: parent
      radius: 18
      gradient: Gradient {
        GradientStop { position: 0; color: "#2b2d33" }
        GradientStop { position: 1; color: "#1b1c21" }
      }
    }
    Repeater {
      model: 4
      Rectangle {                        // screws
        required property int index
        x: index % 2 ? panel.width - 24 : 12
        y: index > 1 ? panel.height - 24 : 12
        width: 12
        height: 12
        radius: 6
        color: "#15161a"
        Rectangle {
          anchors.centerIn: parent
          width: 8
          height: 2
          rotation: 35 + 50 * parent.index
          color: "#5a5d66"
        }
      }
    }
    MouseArea {
      anchors.fill: parent
    }
    Row {
      x: 20
      Repeater {
        model: Session.actions.length
        PowerTile {
          id: tile
          menu: root.menu
          readonly property bool ends: action.ends === true
          readonly property bool thrown: root.menu.doing === index
          width: panel.part
          height: panel.height
          colorIdle: "transparent"
          colorPressed: "transparent"
          Rectangle {                    // the lamp
            anchors.horizontalCenter: parent.horizontalCenter
            y: 28
            width: 12
            height: 12
            radius: 6
            color: tile.chosen ? tile.tone : "#3a3c44"
            Behavior on color {
              ColorAnimation {
                duration: Style.animationNormal
              }
            }
            Rectangle {
              anchors.centerIn: parent
              width: 34
              height: 34
              radius: 17
              color: Qt.alpha(tile.tone, 0.22)
              opacity: tile.chosen ? 1 : 0
            }
          }
          Item {
            id: bay
            anchors.horizontalCenter: parent.horizontalCenter
            y: 66
            width: 128
            height: 212
            NRounded {                   // black and yellow under a cover, plain without
              anchors.fill: parent
              radius: 10
              Rectangle {
                anchors.fill: parent
                color: tile.ends ? "#e9b824" : "#121317"
              }
              Repeater {
                model: tile.ends ? 12 : 0
                Rectangle {
                  required property int index
                  x: -120 + index * 40
                  y: -40
                  width: 20
                  height: 320
                  rotation: 35
                  color: "#17181c"
                }
              }
            }
            Rectangle {                  // the plate the switch is on
              anchors.fill: parent
              anchors.margins: tile.ends ? 14 : 5
              radius: 7
              gradient: Gradient {
                GradientStop { position: 0; color: "#3d4048" }
                GradientStop { position: 1; color: "#2a2c32" }
              }
            }
            Rectangle {                  // the slot
              anchors.centerIn: parent
              width: 22
              height: 116
              radius: 11
              color: "#0b0c0f"
            }
            Item {                       // the lever: up is on
              id: lever
              property real down: tile.thrown ? 1 : 0
              Behavior on down {
                NumberAnimation {
                  duration: Style.ms(190)
                  easing.type: Easing.InQuad
                }
              }
              anchors.horizontalCenter: parent.horizontalCenter
              y: parent.height / 2
              Rectangle {
                x: -8
                y: Math.min(0, -46 * (1 - 2 * lever.down))
                width: 16
                height: Math.abs(46 * (1 - 2 * lever.down))
                color: "#8b8f99"
              }
              Rectangle {
                x: -23
                y: -46 * (1 - 2 * lever.down) - 17
                width: 46
                height: 34
                radius: 9
                gradient: Gradient {
                  GradientStop { position: 0; color: tile.ends ? "#ff6a62" : "#f4f5f7" }
                  GradientStop { position: 1; color: tile.ends ? "#b3231f" : "#a9adb6" }
                }
              }
            }
            Item {                       // the cover, on a hinge along its top
              id: cover
              visible: tile.ends
              property real open: tile.chosen ? 1 : 0
              Behavior on open {
                NumberAnimation {
                  duration: Style.ms(tile.chosen ? 380 : 260)
                  easing.type: tile.chosen ? Easing.OutCubic : Easing.InQuad
                }
              }
              x: 8
              y: 8
              width: parent.width - 16
              height: parent.height - 16
              transform: Rotation {
                origin.x: cover.width / 2
                origin.y: 0
                axis { x: 1; y: 0; z: 0 }
                angle: 122 * cover.open
              }
              Rectangle {
                anchors.fill: parent
                radius: 9
                color: Qt.rgba(0.85 - 0.25 * cover.open, 0.13, 0.12, 0.9)
                border.width: 2
                border.color: "#ff7b70"
              }
              Rectangle {                // light on the plastic
                x: 12
                y: 12
                width: 12
                height: parent.height - 24
                radius: 6
                color: "#38ffffff"
              }
              NIcon {
                anchors.centerIn: parent
                visible: cover.open < 0.6
                icon: "warning"
                pointSize: 30
                color: "#ffffff"
              }
            }
          }
          NText {
            y: 300
            width: parent.width
            height: 30
            horizontalAlignment: Text.AlignHCenter
            text: tile.action.text
            family: Look.now.head
            font.weight: Look.now.strong
            pointSize: 13
            color: tile.chosen ? "#ffffff" : "#c3c6ce"
          }
        }
      }
    }
  }
  PowerWarning {
    menu: root.menu
    anchors.horizontalCenter: parent.horizontalCenter
    y: panel.y + panel.height + 28
  }
  Rectangle {
    anchors.fill: parent
    anchors.margins: -root.menu.bleed
    color: "#000000"
    opacity: Math.max(0, root.menu.end * 2 - 1)
  }
}
