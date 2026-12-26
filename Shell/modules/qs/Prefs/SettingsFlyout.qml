pragma ComponentBehavior: Bound
import QtQuick 6.10
import qs.Commons
import qs.Widgets
import qs.Data
import qs.Flyouts

// The settings of the shell. Everything changes at once and is saved; the panel stays open.
Flyout {
  id: root
  key: "settings"
  readonly property int side: 236
  panelWidth: 1020
  panelHeight: Math.min(720, (screen ? screen.height : 1080) - Style.above - 12)

  // A page is a file here and a line in this list.
  readonly property var pages: [
    { key: "look", file: "LookPage.qml", text: "Appearance", icon: "palette" },
    { key: "wallpaper", file: "WallpaperPage.qml", text: "Wallpaper", icon: "picture" },
    { key: "taskbar", file: "TaskbarPage.qml", text: "Taskbar", icon: "desktop" },
    { key: "start", file: "StartPage.qml", text: "Start and search", icon: "all-apps" },
    { key: "quick", file: "QuickPage.qml", text: "Quick settings", icon: "bell" },
    { key: "clock", file: "ClockPage.qml", text: "Date and time", icon: "calendar" },
    { key: "sound", file: "SoundPage.qml", text: "Sound", icon: "volume-3" },
    { key: "network", file: "NetworkPage.qml", text: "Network and Bluetooth", icon: "wifi-4" },
    { key: "power", file: "PowerPage.qml", text: "Power and display", icon: "power" },
    { key: "system", file: "SystemPage.qml", text: "System", icon: "task-manager" }
  ]

  Rectangle {
    width: root.side
    height: parent.height
    color: "#18000000"
  }
  Column {
    x: 10
    y: 14
    spacing: 2
    Repeater {
      model: root.pages
      NIconRow {
        required property var modelData
        width: root.side - 20
        height: 42
        icon: modelData.icon
        text: modelData.text
        active: Panels.page === modelData.key
        bold: active
        tint: active ? Color.accent : Color.text
        onClicked: Panels.page = modelData.key
      }
    }
  }
  NIconRow {
    x: 10
    y: parent.height - 54
    width: root.side - 20
    height: 42
    icon: "settings"
    text: "Windows Settings"
    onClicked: {
      Controls.settings("");
      Panels.closeAll();
    }
  }
  // Building a page takes a moment, so one is ready before you ask for it. Pages that keep measuring
  // something only exist while you see them.
  readonly property bool busy: ["sound", "network", "power", "system"].includes(Panels.page)
  property bool warm: false
  property Timer _warmUp: Timer {
    running: true
    interval: 5000
    onTriggered: root.warm = true
  }
  Loader {
    x: root.side
    width: parent.width - x
    height: parent.height
    active: root.visible || root.slide > 0 || (root.warm && !root.busy)
    asynchronous: !root.visible
    source: root.pages.find(page => page.key === Panels.page).file
  }
}
