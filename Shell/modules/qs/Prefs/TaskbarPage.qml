pragma ComponentBehavior: Bound
import QtQuick 6.10
import qs.Commons
import qs.Widgets
import qs.Data
import qs.Taskbar

Page {
  Heading {
    text: "Taskbar"
  }
  Option {
    text: "Items"
    sub: Look.bar.hug ? "This one is always centred" : "Remembered for each taskbar. Start moves along"
    enabled: !Look.bar.hug
    NSegments {
      model: [{ text: "Left", value: false }, { text: "Centre", value: true }]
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
    text: "Gap under panels"
    sub: Look.bar.key === "windows" || Style.inset > 0 ? "This taskbar always has one" : "Off: Start and the other panels stand on the taskbar"
    enabled: !Look.bar.key === "windows" && Style.inset === 0
    key: "panelGap"
  }
  Switch {
    text: "Song"
    sub: Look.bar.music ? "What is playing, next to the tray" : "Not on this taskbar"
    enabled: Look.bar.music
    key: "song"
  }
  Switch {
    text: "Keyboard language"
    sub: Helper.language === "" ? "Shows once Windows has more than one" : "Now " + Helper.languageName
    key: "language"
  }
  Switch {
    text: "Show desktop in the corner"
    sub: "A click at the very end of the bar"
    key: "corner"
  }
  Heading {
    text: "Start button"
  }
  Option {
    text: "Follow the look"
    sub: "Each look of Start brings an icon of its own"
    NToggle {
      checked: Settings.startMark === "look"
      onToggled: on => Settings.set("startMark", on ? "look" : Look.mark)
    }
  }
  Grid {
    x: -6
    columns: 8
    bottomPadding: 8
    Repeater {
      model: Look.marks
      NPlate {
        id: card
        required property var modelData
        width: 92
        height: 84
        radius: 8
        active: Look.mark === modelData.key
        onClicked: Settings.set("startMark", modelData.key)
        StartMark {
          anchors.horizontalCenter: parent.horizontalCenter
          y: 30 - height / 2
          mark: card.modelData.key
          hot: card.hovering
        }
        NText {
          y: 56
          width: parent.width
          text: card.modelData.text
          pointSize: Style.fontSizeS
          horizontalAlignment: Text.AlignHCenter
          color: card.active ? Color.text : Color.textSecondary
        }
      }
    }
  }
  Heading {
    text: "Apps"
  }
  Switch {
    text: "Window previews"
    sub: "When you point at an open app"
    key: "previews"
  }
  Switch {
    text: "Pings"
    sub: "A number on an app with something new, a dot when it asks for attention"
    key: "pings"
  }
  Option {
    text: "Middle-click on an app"
    NSegments {
      model: [{ text: "Opens another", value: false }, { text: "Closes it", value: true }]
      value: Settings.middleCloses
      onPicked: value => Settings.set("middleCloses", value)
    }
  }
  Heading {
    text: "More than one screen"
  }
  Switch {
    text: "Taskbar on every screen"
    sub: "Off: only on your main screen"
    key: "allMonitors"
  }
  Switch {
    text: "Only the apps of that screen"
    sub: "Off: every bar shows every open app"
    key: "ownApps"
  }
}
