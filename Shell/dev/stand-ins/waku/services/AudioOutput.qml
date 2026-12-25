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
      name: "Speakers (Realtek Audio)"
    },
    {
      id: "b",
      name: "Headphones (USB DAC)"
    },
    {
      id: "c",
      name: "Monitor (NVIDIA HD Audio)"
    }
  ]
  property string defaultDevice: "b"
  function setDefaultDevice(i) {
    defaultDevice = i;
    return true;
  }
}
