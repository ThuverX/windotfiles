import QtQuick 6.10

Rectangle {
  id: w
  property string app: ""
  property bool chrome: true
  color: "#1f1f1f"
  radius: chrome ? 8 : 0
  border.width: chrome ? 1 : 0
  border.color: "#40757575"
  clip: true
  readonly property color tone: ({
                                   "Photoshop": "#e07a3f",
                                   "Firefox": "#6a4be0",
                                   "File Explorer": "#4cd964",
                                   "Discord": "#4a9fe8",
                                   "Spotify": "#e8467c"
                                 })[app] ?? "#4cc2ff"
  readonly property real u: width / 100
  Text {
    visible: w.chrome
    x: 14
    y: 8
    text: w.app
    color: "#c5ffffff"
    font.family: "Segoe UI Variable Text"
    font.pixelSize: 12
  }
  Item {
    y: w.chrome ? 32 : 0
    width: parent.width
    height: parent.height - y
    Rectangle {
      width: 20 * w.u
      height: parent.height
      color: "#262626"
      Column {
        x: 2 * w.u
        y: 3 * w.u
        spacing: 2 * w.u
        Repeater {
          model: 7
          Rectangle {
            required property int index
            width: (index % 3 ? 11 : 15) * w.u
            height: 2 * w.u
            radius: height / 2
            color: index === 1 ? w.tone : "#4a4a4a"
          }
        }
      }
    }
    Rectangle {
      x: 23 * w.u
      y: 3 * w.u
      width: 74 * w.u
      height: 18 * w.u
      radius: w.u
      gradient: Gradient {
        orientation: Gradient.Horizontal
        GradientStop {
          position: 0
          color: w.tone
        }
        GradientStop {
          position: 1
          color: Qt.darker(w.tone, 2.4)
        }
      }
    }
    Grid {
      x: 23 * w.u
      y: 24 * w.u
      columns: 4
      spacing: 2 * w.u
      Repeater {
        model: 8
        Rectangle {
          width: 17 * w.u
          height: 12 * w.u
          radius: w.u
          color: "#2f2f2f"
        }
      }
    }
  }
}
