import QtQuick 6.10

Item {
  id: t
  property var hwnd
  property bool available: true
  property bool active
  ExampleWindow {
    chrome: false
    anchors.centerIn: parent
    width: parent.width
    height: Math.min(parent.height, width * 0.62)
    app: ({
            0: "Photoshop",
            7: "Firefox",
            27: "File Explorer",
            4: "Discord",
            5: "Spotify"
          })[t.hwnd] ?? ""
  }
}
