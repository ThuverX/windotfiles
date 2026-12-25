pragma Singleton
import QtQuick

QtObject {
  id: r
  property QtObject primary: QtObject {
    property string name: "DISPLAY1"
    property int x: 0
    property int y: 0
    property int width: 1920
    property int height: 1080
    property bool primary: true
  }
  property var screens: [r.primary]
  property Component another: Component {
    QtObject {
      property string name: "DISPLAY2"
      property int x: 1920
      property int y: 0
      property int width: 1280
      property int height: 800
      property bool primary: false
    }
  }
}
