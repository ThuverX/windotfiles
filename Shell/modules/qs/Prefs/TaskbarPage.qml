pragma ComponentBehavior: Bound
import QtQuick 6.10
import qs.Commons
import qs.Widgets
import qs.Data

Page {
  Heading {
    text: "Layout"
  }
  Option {
    text: "Alignment"
    sub: Look.bar.hug ? "This taskbar style is always centered" : "Saved separately for each taskbar style. Also applies to the Start menu"
    enabled: !Look.bar.hug
    NSegments {
      model: [{ text: "Left", value: false }, { text: "Center", value: true }]
      value: Look.centered
      onPicked: value => Look.align(value)
    }
  }
  Choice {
    text: "Size"
    key: "size"
    model: [{ text: "Compact", value: -1 }, { text: "Normal", value: 0 }, { text: "Large", value: 1 }]
  }
  Switch {
    text: "Space between panels and taskbar"
    sub: Look.bar.key === "windows" || Style.inset > 0 ? "Always on for this taskbar style" : "When off, panels are attached to the taskbar"
    enabled: Look.bar.key !== "windows" && Style.inset === 0
    key: "panelGap"
  }
  Switch {
    text: "Media controls"
    sub: Look.bar.music ? "Shows what is playing next to the system tray" : "Not available with this taskbar style"
    enabled: Look.bar.music
    key: "song"
  }
  Switch {
    text: "Keyboard language"
    sub: Helper.language === "" ? "Shown when more than one language is installed" : "Current language: " + Helper.languageName
    key: "language"
  }
  Switch {
    text: "Microphone and camera indicator"
    sub: "Shows a dot next to the clock while an app uses them"
    key: "inUse"
  }
  Switch {
    text: "Show desktop button"
    sub: "Select the far end of the taskbar to show the desktop"
    key: "corner"
  }
  Heading {
    text: "Apps"
  }
  Switch {
    text: "Window previews"
    sub: "Shown when you point at an open app"
    key: "previews"
  }
  Switch {
    text: "Notification badges"
    sub: "Shows a number for new notifications, or a dot when an app needs attention"
    key: "pings"
  }
  Option {
    text: "Middle-click action"
    NSegments {
      model: [{ text: "Open new window", value: false }, { text: "Close window", value: true }]
      value: Settings.middleCloses
      onPicked: value => Settings.set("middleCloses", value)
    }
  }
  Heading {
    text: "Multiple displays"
  }
  Switch {
    text: "Show taskbar on all displays"
    sub: "When off, the taskbar is only shown on the main display"
    key: "allMonitors"
  }
  Switch {
    text: "Show only apps on the same display"
    sub: "When off, every taskbar shows all open apps"
    key: "ownApps"
  }
}
