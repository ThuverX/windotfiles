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
    sub: "Highlighted buttons are shown in the quick settings panel"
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
    text: "Media controls"
    sub: "Shown at the top of the quick settings panel"
    key: "quickSong"
  }
  Heading {
    text: "Notifications"
  }
  Option {
    text: "Do not disturb"
    sub: "Turns off notification pop-ups"
    NToggle {
      checked: S.ControlCenter.dndActive
      onToggled: S.ControlCenter.toggleDnd()
    }
  }
  Switch {
    text: "Show notification content"
    sub: "When off, only the app name is shown. Does not affect Windows pop-ups"
    key: "noteText"
  }
  Option {
    text: S.Notifications.count === 1 ? "1 notification" : S.Notifications.count + " notifications"
    sub: "Shown in the calendar panel"
    NButton {
      enabled: S.Notifications.count > 0
      text: "Clear all"
      onClicked: S.Notifications.clear()
    }
  }
}
