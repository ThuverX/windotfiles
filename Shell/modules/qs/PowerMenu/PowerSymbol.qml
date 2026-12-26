pragma ComponentBehavior: Bound
import QtQuick 6.10
import qs.Commons
import qs.Data
import qs.Widgets

// One large shape that flows into what you point at. When you choose, it closes to a line and is gone.
Item {
  id: root
  required property var menu
  readonly property int side: Math.min(height * 0.62, 680)
  readonly property int wanted: menu.current + 1
  onWantedChanged: {
    if (shape.at > 0.5) {
      shape.from = shape.to;
      shape.at = 0;
    }
    shape.to = wanted;
    flow.restart();
    if (wanted === 4)
      round.restart();
  }
  ShaderEffect {
    id: shape
    property real from: 0
    property real to: 0
    property real at: 1
    property real turn: 0
    property real pixel: 3.2 / width
    property color ink: root.menu.danger ? Color.error : Color.accent
    Behavior on ink {
      ColorAnimation {
        duration: Style.ms(300)
      }
    }
    width: root.side
    height: root.side
    x: (parent.width - width) / 2
    y: parent.height * 0.42 - height / 2
    opacity: root.menu.up
    transform: Scale {
      origin.x: shape.width / 2
      origin.y: shape.height / 2
      xScale: root.menu.end < 0.6 ? 0.7 + 0.3 * root.menu.up + 0.3 * root.menu.end : 0.88 * (1 - (root.menu.end - 0.6) / 0.4)
      yScale: (0.7 + 0.3 * root.menu.up) * Math.max(0.006, 1 - root.menu.end / 0.6)
    }
    fragmentShader: Qt.resolvedUrl("../../../assets/shaders/emblem.frag.qsb")
    NumberAnimation on at {
      id: flow
      running: false
      to: 1
      duration: Style.ms(460)
      easing.type: Easing.InOutCubic
    }
    NumberAnimation on turn {
      id: round
      running: false
      from: 0
      to: 2 * Math.PI
      duration: Style.ms(1100)
      easing.type: Easing.InOutCubic
    }
  }
  Row {
    id: words
    anchors.horizontalCenter: parent.horizontalCenter
    y: parent.height * 0.76
    opacity: 1 - root.menu.end
    Repeater {
      model: Session.actions.length
      PowerTile {
        id: tile
        menu: root.menu
        width: word.implicitWidth + 52
        height: 56
        colorIdle: "transparent"
        colorPressed: "transparent"
        NText {
          id: word
          anchors.centerIn: parent
          text: tile.action.text
          family: Look.now.head
          font.weight: Look.now.strong
          pointSize: 17
          color: !tile.chosen ? Color.text : tile.action.ends ? Color.error : Color.accent
          opacity: tile.chosen || root.menu.current < 0 ? 1 : 0.45
        }
      }
    }
  }
  PowerWarning {
    menu: root.menu
    anchors.horizontalCenter: parent.horizontalCenter
    y: words.y + 76
  }
}
