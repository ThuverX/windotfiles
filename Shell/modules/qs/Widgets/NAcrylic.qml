import QtQuick 6.10
import qs.Commons

// The acrylic tint and grain. The blur itself is Windows': give the window `backdrop: Backdrop.Blur`
// and put this behind its content.
Item {
  id: root
  property color tint: Color.flyoutGlass
  property real tintOpacity: Look.now.sheetTint
  property real radius: 0

  Rectangle {
    anchors.fill: parent
    radius: root.radius
    color: Qt.alpha(root.tint, Style.tint(root.tintOpacity))
    Behavior on color {
      ColorAnimation {
        duration: Style.ms(350)
      }
    }
  }
  Image {
    anchors.fill: parent
    source: "../../../assets/noise.png"
    fillMode: Image.Tile
    opacity: Settings.noise
  }
}
