pragma ComponentBehavior: Bound
import QtQuick 6.10
import QtQuick.Controls.Basic as Q
import waku.services as S
import qs.Commons
import qs.Widgets
import qs.Data

Page {
  id: root
  property string asking: ""             // the network that wants a password
  property string busy: ""
  property string trouble: ""
  Component.onCompleted: S.Network.refresh()

  function choose(net: var): void {
    trouble = "";
    if (net.connected) {
      S.Network.disconnectWifi(net.ssid);
    } else if (net.enterprise && !net.known) {
      Controls.settings("network-wifi");
      Panels.closeAll();
    } else if (net.secured && !net.known && !net.owe) {
      asking = asking === net.ssid ? "" : net.ssid;
    } else {
      join(net.ssid, "");
    }
  }
  function join(ssid: string, password: string): void {
    const started = password === "" ? S.Network.connectTo(ssid) : S.Network.connectTo(ssid, password);
    busy = started ? ssid : "";
    asking = "";
    if (!started)
      trouble = "Windows is busy with another network. Try again in a moment.";
  }
  Connections {
    target: S.Network
    function onWifiConnectionFailed(ssid: string, reason: string): void {
      root.busy = "";
      root.trouble = reason === "invalidCredential" ? "That password is not right for " + ssid + "." : "Could not connect to " + ssid + ".";
    }
    function onWifiConnectionSucceeded(ssid: string): void {
      root.busy = "";
    }
  }

  Heading {
    text: S.Network.kind === "ethernet" ? "Ethernet (connected)" : "Wi-Fi"
  }
  Option {
    visible: S.Network.wifiAvailable
    text: "Wi-Fi"
    sub: S.Network.wifiSwitching ? "Switching\u2026" : S.Network.scanning ? "Looking for networks\u2026" : S.Network.wifiEnabled ? "On" : "Off"
    NToggle {
      checked: S.Network.wifiEnabled
      onToggled: on => S.Network.setWifiEnabled(on)
    }
  }
  NText {
    visible: root.trouble !== ""
    width: parent.width
    height: visible ? 32 : 0
    text: root.trouble
    pointSize: Style.fontSizeS
    color: Color.error
  }
  Repeater {
    model: S.Network.wifiEnabled ? Array.from(S.Network.networks).filter(n => !n.hidden).slice(0, 12) : []
    Column {
      id: net
      required property var modelData
      width: parent ? parent.width : 0
      Line {
        readonly property int bars: net.modelData.signal
        icon: bars > 75 ? "wifi-4" : bars > 50 ? "wifi-3" : bars > 25 ? "wifi-2" : "wifi-1"
        text: net.modelData.ssid
        on: net.modelData.connected
        sub: on ? "Connected" : root.busy === net.modelData.ssid ? "Connecting\u2026" : net.modelData.known ? "Saved" : net.modelData.secured ? "" : "Open"
        does: on ? "Disconnect" : "Connect"
        onClicked: root.choose(net.modelData)
      }
      Item {
        visible: root.asking === net.modelData.ssid
        width: parent.width
        height: 48
        Rectangle {
          x: 48
          width: 320
          height: 38
          radius: Style.control
          color: "#40000000"
          Q.TextField {
            id: secret
            anchors.fill: parent
            leftPadding: 12
            background: null
            echoMode: TextInput.Password
            placeholderText: "Password"
            placeholderTextColor: Color.textTertiary
            color: Color.text
            font.family: Look.now.text
            font.pointSize: Style.fontSizeM
            onVisibleChanged: {
              clear();
              if (visible)
                forceActiveFocus();
            }
            onAccepted: if (text !== "")
              root.join(net.modelData.ssid, text)
          }
        }
        NButton {
          x: 378
          height: 38
          accent: true
          text: "Connect"
          enabled: secret.text !== ""
          onClicked: root.join(net.modelData.ssid, secret.text)
        }
      }
    }
  }
  Heading {
    visible: vpns.count > 0
    text: "VPN"
  }
  Repeater {
    id: vpns
    model: S.Network.vpnConnections
    Line {
      required property var modelData
      icon: "shield"
      text: modelData.name
      on: modelData.connected
      sub: on ? "Connected" : ""
      does: on ? "Disconnect" : "Connect"
      onClicked: on ? S.Network.disconnectVpn(modelData.name) : S.Network.connectVpn(modelData.name)
    }
  }
  Heading {
    visible: S.Bluetooth.available
    text: "Bluetooth"
  }
  Option {
    visible: S.Bluetooth.available
    text: "Bluetooth"
    sub: S.Bluetooth.error !== "" ? S.Bluetooth.error : S.Bluetooth.scanning ? "Looking for devices\u2026" : S.Bluetooth.radioOn ? "On" : "Off"
    Row {
      spacing: 14
      NButton {
        enabled: S.Bluetooth.radioOn && !S.Bluetooth.scanning
        text: "Search for devices"
        onClicked: S.Bluetooth.scan()
      }
      NToggle {
        anchors.verticalCenter: parent.verticalCenter
        checked: S.Bluetooth.radioOn
        onToggled: on => S.Bluetooth.setRadio(on)
      }
    }
  }
  Repeater {
    model: S.Bluetooth.radioOn ? S.Bluetooth.devices : []
    Line {
      required property var modelData
      icon: "bluetooth"
      text: modelData.name
      on: modelData.connected
      sub: modelData.connecting ? "Connecting\u2026" : modelData.disconnecting ? "Disconnecting\u2026" : (on ? "Connected" : modelData.paired ? "Paired" : "New") + (modelData.batteryPercent >= 0 ? ", " + modelData.batteryPercent + "%" : "")
      does: !modelData.paired ? "Pair" : on ? "Disconnect" : modelData.canConnect ? "Connect" : ""
      onClicked: !modelData.paired ? S.Bluetooth.pairDevice(modelData.id) : on ? S.Bluetooth.disconnectDevice(modelData.id) : modelData.canConnect ? S.Bluetooth.connectDevice(modelData.id) : undefined
    }
  }
}
