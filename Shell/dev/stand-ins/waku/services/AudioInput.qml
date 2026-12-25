pragma Singleton
import QtQuick

QtObject {
  id: r
  property bool available: true
  property int volume: 64
  property bool muted: false
  property var devices: [
    {
      id: "a",
      name: "Microphone (USB)"
    },
    {
      id: "b",
      name: "Webcam"
    }
  ]
  property string defaultDevice: "a"
  function setDefaultDevice(i) {
    defaultDevice = i;
    return true;
  }
}
