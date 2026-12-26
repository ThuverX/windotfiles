pragma ComponentBehavior: Bound
import QtQuick 6.10
import qs.Commons
import qs.Data
import qs.Widgets

// A sun over water. Each choice is another moment of the day; shutting down is the night.
Item {
  id: root
  required property var menu
  readonly property var day: ({ sun: 0.5, night: 0, moon: 0, high: "#2b4f86", low: "#f0b98a", disc: "#fff0cf" })
  readonly property var moments: ({
      lock: { sun: 0.78, night: 0, moon: 0, high: "#2467ad", low: "#a9d3ea", disc: "#fffbe8" },
      sleep: { sun: 0.72, night: 0.8, moon: 1, high: "#080d26", low: "#33406e", disc: "#e8ecff" },
      signOut: { sun: 0.2, night: 0.1, moon: 0, high: "#33285e", low: "#f08a4b", disc: "#ffd9a0" },
      restart: { sun: 0.09, night: 0.25, moon: 0, high: "#28305f", low: "#e9829a", disc: "#ffe3d2" },
      shutdown: { sun: -0.22, night: 1, moon: 0, high: "#04050d", low: "#7a1420", disc: "#ff5a3c" }
    })
  readonly property var moment: moments[Session.actions[menu.current]?.id] ?? day

  ShaderEffect {
    id: view
    anchors.fill: parent
    anchors.margins: -root.menu.bleed
    opacity: root.menu.up
    property real sun: root.moment.sun - 0.35 * (1 - root.menu.up)
    property real night: root.moment.night
    property real moon: root.moment.moon
    property real time: 0
    property real aspect: width / Math.max(1, height)
    property color high: root.moment.high
    property color low: root.moment.low
    property color disc: root.moment.disc
    fragmentShader: Qt.resolvedUrl("../../../assets/shaders/horizon.frag.qsb")
    component Slow: NumberAnimation {
      duration: Style.ms(900)
      easing.type: Easing.InOutCubic
    }
    component Tint: ColorAnimation {
      duration: Style.ms(900)
      easing.type: Easing.InOutQuad
    }
    Behavior on sun { Slow {} }
    Behavior on night { Slow {} }
    Behavior on moon { Slow {} }
    Behavior on high { Tint {} }
    Behavior on low { Tint {} }
    Behavior on disc { Tint {} }
    NumberAnimation on time {
      running: root.menu.visible && Style.speed > 0
      from: 0
      to: 600
      duration: 600000
      loops: Animation.Infinite
    }
  }
  Row {
    y: 0
    opacity: 1 - root.menu.end
    Repeater {
      model: Session.actions.length
      PowerTile {
        id: tile
        menu: root.menu
        width: root.width / 5
        height: root.height
        radius: 0
        colorIdle: "transparent"
        colorPressed: "transparent"
        NIcon {
          anchors.horizontalCenter: parent.horizontalCenter
          y: parent.height * 0.79
          height: 34
          icon: tile.action.ends && tile.chosen ? "warning" : tile.action.icon
          awake: tile.chosen
          pointSize: 17
          color: tile.action.ends && tile.chosen ? "#ff99a4" : "#ffffff"
          opacity: tile.chosen || root.menu.current < 0 ? 1 : 0.5
        }
        NText {
          y: parent.height * 0.79 + 42
          width: parent.width
          height: 34
          horizontalAlignment: Text.AlignHCenter
          text: tile.action.text
          family: Look.now.head
          font.weight: Look.now.strong
          pointSize: 16
          color: "#ffffff"
          opacity: tile.chosen || root.menu.current < 0 ? 1 : 0.5
        }
      }
    }
  }
  PowerWarning {
    menu: root.menu
    ink: "#ffffff"
    sign: "#ff99a4"
    anchors.horizontalCenter: parent.horizontalCenter
    y: parent.height * 0.93
  }
  // The light goes out
  Rectangle {
    anchors.fill: parent
    anchors.margins: -root.menu.bleed
    color: "#000000"
    opacity: root.menu.end
  }
}
