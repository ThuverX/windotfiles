pragma Singleton
import QtQuick

QtObject {
  id: r
  property string kind: "wifi"
  property string ssid: "Home"
  property int signalPercent: 90
  property bool wifiAvailable: true
  property bool wifiEnabled: true
  property bool wifiSwitching: false
  property bool scanning: false
  signal wifiConnectionFailed(string ssid, string reason)
  signal wifiConnectionSucceeded(string ssid)
  property var networks: [
    {
      ssid: "Home",
      signal: 90,
      secured: true,
      connected: true,
      known: true,
      hidden: false,
      enterprise: false,
      owe: false
    },
    {
      ssid: "Neighbours",
      signal: 60,
      secured: true,
      connected: false,
      known: false,
      hidden: false,
      enterprise: false,
      owe: false
    },
    {
      ssid: "Phone",
      signal: 40,
      secured: true,
      connected: false,
      known: true,
      hidden: false,
      enterprise: false,
      owe: false
    }
  ]
  property var vpnConnections: [
    {
      name: "Work",
      connected: false
    }
  ]
  function connectVpn(n) {
    vpnConnections = [
          {
            name: n,
            connected: true
          }
        ];
  }
  function disconnectVpn(n) {
    vpnConnections = [
          {
            name: n,
            connected: false
          }
        ];
  }
  function refresh() {
  }
  function connectTo(s, p) {
    if (p === "wrong") {
      Qt.callLater(() => wifiConnectionFailed(s, "invalidCredential"));
      return true;
    }
    networks = networks.map(n => Object.assign({}, n, {
                                                 connected: n.ssid === s,
                                                 known: n.known || n.ssid === s
                                               }));
    Qt.callLater(() => wifiConnectionSucceeded(s));
    return true;
  }
  function disconnectWifi(s) {
    networks = networks.map(n => Object.assign({}, n, {
                                                 connected: false
                                               }));
    return true;
  }
  function setWifiEnabled(b) {
    wifiEnabled = b;
    return true;
  }
}
