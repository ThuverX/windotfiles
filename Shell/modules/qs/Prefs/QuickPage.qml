import QtQuick 6.10
import waku.services as S
import qs.Widgets
import qs.Data

Page {
  Heading {
    text: "Quick settings"
  }
  Option {
    text: "Buttons"
    sub: "In the panel behind the network and sound icons. Filled is shown"
  }
  Chips {
    key: "quickHidden"
    model: [
      { text: "Network", icon: "wifi-4", name: "network" },
      { text: "Bluetooth", icon: "bluetooth", name: "bluetooth" },
      { text: "Do not disturb", icon: "dnd", name: "dnd" },
      { text: "Dark mode", icon: "dark-mode", name: "dark" },
      { text: "Microphone", icon: "mic", name: "mic" },
      { text: "Accessibility", icon: "accessibility", name: "access" }
    ].concat(!Power.available ? [] : [
      { text: "Power mode", icon: "speed", name: "power" },
      { text: "Airplane mode", icon: "airplane", name: "airplane" }
    ])
  }
  Switch {
    text: "Song"
    sub: "The player at the top"
    key: "quickSong"
  }
  Heading {
    text: "Notifications"
  }
  Option {
    text: "Do not disturb"
    sub: "Windows keeps new messages quiet"
    NToggle {
      checked: S.ControlCenter.dndActive
      onToggled: S.ControlCenter.toggleDnd()
    }
  }
  Switch {
    text: "Show what messages say"
    sub: "Off: only which app it was. The pop-ups themselves are Windows'"
    key: "noteText"
  }
  Option {
    text: S.Notifications.count === 1 ? "1 notification" : S.Notifications.count + " notifications"
    sub: "In the panel behind the clock"
    NButton {
      enabled: S.Notifications.count > 0
      text: "Clear all"
      onClicked: S.Notifications.clear()
    }
  }
}
