import QtQuick 6.10
import qs.Commons
import qs.Widgets

// A taskbar button: a plate in a cell, an icon that sinks when pressed, and the running line under
// it. In the Keys look the plate is a key cap that goes down and lights a lamp.
Item {
  id: root
  property bool active: false
  property bool running: false
  property bool stacked: false           // more than one window behind it
  property bool attention: false
  property int cell: Style.taskbarCell
  property color cap: "#3b3935"          // Keys: the colour of the cap
  property bool keycap: Look.bar.apps === "key"
  property bool wide: false              // the plate fills the cell, for a word instead of an icon
  readonly property int side: Math.min(Style.taskbarButton, cell - 2)
  readonly property bool pressable: true
  property alias plate: surface
  property alias sorter: surface.sorter
  property alias place: surface.place
  z: surface.held ? 1 : 0
  transform: NShift {
    sorter: root.sorter
    place: root.place
  }
  default property alias content: face.data
  signal clicked
  signal rightClicked
  signal middleClicked
  signal entered
  signal exited
  function press(): void {
    clicked();
  }
  // Expressive: the icon jumps when you use it, and shakes when its app wants something.
  property real lift: 0
  property real shake: 0
  onAttentionChanged: if (attention && Style.expressive)
    shaking.restart()
  SequentialAnimation {
    id: jumping
    NumberAnimation {
      target: root
      property: "lift"
      to: 1
      duration: Style.ms(150)
      easing.type: Easing.OutCubic
    }
    NumberAnimation {
      target: root
      property: "lift"
      to: 0
      duration: Style.ms(190)
      easing.type: Easing.InCubic
    }
  }
  SequentialAnimation {
    id: shaking
    loops: 3
    NumberAnimation { target: root; property: "shake"; to: 9; duration: Style.ms(70); easing.type: Easing.OutSine }
    NumberAnimation { target: root; property: "shake"; to: -9; duration: Style.ms(130); easing.type: Easing.InOutSine }
    NumberAnimation { target: root; property: "shake"; to: 0; duration: Style.ms(70); easing.type: Easing.InSine }
  }
  width: cell
  height: Style.taskbar

  // The edge of a second plate, for a group
  Rectangle {
    visible: root.stacked && !root.keycap && (root.active || surface.hovering)
    x: surface.x
    y: surface.y
    width: root.side
    height: root.side
    radius: Style.control
    color: root.active ? Color.plateHover : "transparent"
    border.width: 1
    border.color: Color.plateStroke
  }
  // Keys: the well the cap sits in
  Rectangle {
    visible: root.keycap
    x: surface.x - 1
    y: surface.y + 1
    width: root.side + 2
    height: root.side + 2
    radius: Style.control + 1
    color: "#12110f"
  }
  NPlate {
    id: surface
    x: root.wide ? 3 : (root.width - root.side) / 2
    y: (root.height - root.side) / 2 + (root.keycap ? (pressed ? 1 : root.active ? 0 : -2) : 0)
    width: root.wide ? root.cell - 6 : root.stacked && !root.keycap ? root.side - 3 : root.side
    height: root.side
    active: root.active || root.attention
    colorIdle: root.keycap ? root.cap : "transparent"
    colorHover: root.keycap ? Qt.lighter(root.cap, 1.18) : Color.plateHover
    colorPressed: root.keycap ? Qt.darker(root.cap, 1.12) : Color.platePressed
    colorActive: root.attention ? Qt.alpha(Color.attention, 0.35) : root.keycap ? Qt.lighter(root.cap, 1.1) : hovering ? Qt.alpha(Color.plateActive, Color.plateActive.a * 1.35) : Color.plateActive
    stroke: root.active || hovering ? Color.plateStroke : "transparent"
    onClicked: {
      if (Style.expressive && !root.keycap)
        jumping.restart();
      root.clicked();
    }
    onRightClicked: root.rightClicked()
    onMiddleClicked: root.middleClicked()
    onEntered: root.entered()
    onExited: root.exited()
    Behavior on y {
      enabled: root.keycap
      NumberAnimation {
        duration: Style.ms(70)
      }
    }
    // Light along the top edge of a cap
    Rectangle {
      visible: root.keycap
      x: 4
      width: parent.width - 8
      height: 1
      color: "#30ffffff"
    }

    Item {
      id: face
      anchors.fill: parent
      scale: surface.pressed && !root.keycap ? 0.8 : Style.lively && surface.hovering && !root.keycap ? 1.07 : 1
      rotation: root.shake
      transform: Translate {
        y: -9 * root.lift + rest
        property real rest: Style.lively && !root.keycap && surface.hovering && !surface.pressed ? -1.5 : 0
        Behavior on rest {
          NumberAnimation {
            duration: Style.ms(160)
            easing.type: Easing.OutCubic
          }
        }
      }
      Behavior on scale {
        NumberAnimation {
          duration: surface.pressed ? 90 : 220
          easing.type: Easing.OutCubic
        }
      }
    }
    Rectangle {
      visible: root.running && !root.keycap
      anchors.horizontalCenter: parent.horizontalCenter
      anchors.bottom: parent.bottom
      anchors.bottomMargin: Look.bar.key === "windows" ? 0 : -((root.height - root.side) / 2 - 1)
      width: root.active ? (Look.bar.key === "windows" ? 16 : 20) : 6
      height: 3
      radius: 1.5
      color: root.attention ? Color.attention : root.active ? Color.accent : Color.strongStroke
      Behavior on width {
        NumberAnimation {
          duration: Style.enter
          easing.type: Easing.BezierSpline
          easing.bezierCurve: Style.decelerate
        }
      }
    }
  }
  // Keys: the lamp above the cap
  Rectangle {
    visible: root.keycap && root.running
    anchors.horizontalCenter: parent.horizontalCenter
    y: 1
    width: root.active ? 14 : 5
    height: 3
    radius: 1.5
    color: root.attention ? "#ff3b30" : root.active ? Color.accent : "#8a857b"
    Behavior on width {
      NumberAnimation {
        duration: Style.ms(160)
        easing.type: Easing.OutCubic
      }
    }
  }
}
