pragma Singleton
import QtQuick

QtObject {
  id: r
  component St: QtObject {
    property string name
    property real volume: 0.8
    property bool muted: false
    property bool active: true
  }
  property QtObject streams: QtObject {
    property var values: [a, b]
  }
  property St a: St {
    id: a
    name: "Spotify"
  }
  property St b: St {
    id: b
    name: "Firefox"
    volume: 0.5
    active: false
  }
}
