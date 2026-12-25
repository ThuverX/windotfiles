pragma Singleton
import QtQuick

QtObject {
  id: r
  property bool available: true
  property bool radioOn: true
  property int connectedCount: 0
  property var connectedNames: []
  property bool scanning: false
  property string error: ""
  property var devices: [
    {
      id: "1",
      name: "Buds",
      connected: false,
      paired: true,
      canConnect: true,
      batteryPercent: 80,
      connecting: false,
      disconnecting: false
    },
    {
      id: "2",
      name: "Mouse",
      connected: true,
      paired: true,
      canConnect: false,
      batteryPercent: -1,
      connecting: false,
      disconnecting: false
    }
  ]
  function connectDevice(i) {
    devices = devices.map(d => Object.assign({}, d, {
                                               connected: d.connected || d.id === i
                                             }));
  }
  function disconnectDevice(i) {
    devices = devices.map(d => Object.assign({}, d, {
                                               connected: d.connected && d.id !== i
                                             }));
  }
  function scan() {
  }
  function pairDevice(i) {
  }
  function setRadio(b) {
    radioOn = b;
  }
}
