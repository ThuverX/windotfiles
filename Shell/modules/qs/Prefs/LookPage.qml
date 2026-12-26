pragma ComponentBehavior: Bound
import QtQuick 6.10
import qs.Commons
import qs.Widgets
import qs.Data
import qs.Taskbar

// How everything looks, a tab for each part.
Page {
  id: root
  property string tab: "general"
  onTabChanged: toTop()
  readonly property var parts: ({ general: general, start: start, taskbar: taskbar, clock: clock, tray: tray, player: player, power: power })
  header: Item {
    height: 66
    NSegments {
      y: 20
      model: [
        { text: "General", value: "general" },
        { text: "Start menu", value: "start" },
        { text: "Taskbar", value: "taskbar" },
        { text: "Clock", value: "clock" },
        { text: "Tray", value: "tray" },
        { text: "Media player", value: "player" },
        { text: "Shutdown", value: "power" }
      ]
      value: root.tab
      onPicked: value => root.tab = value
    }
  }
  Loader {
    width: parent.width
    sourceComponent: root.parts[root.tab]
  }

  Component {
    id: general
    GeneralLook {}
  }
  Component {
    id: start
    StartLook {}
  }
  Component {
    id: taskbar
    Styles {
      columns: 2
      options: Look.bars
      used: Look.bar.key
      pictures: "bars"
      ratio: 84 / 640
      onPicked: key => Look.choose("barLook", key)
    }
  }
  Component {
    id: clock
    Styles {
      options: Look.clocks
      used: Look.clock.key
      ratio: 0.34
      onPicked: key => Look.choose("clockLook", key)
      drawing: Rectangle {
        property var look: Look.clock
        color: Color.backing(look.glass)
        ClockFace {
          anchors.centerIn: parent
          look: parent.look
        }
      }
    }
  }
  Component {
    id: tray
    Styles {
      columns: 3
      options: Look.trays
      used: Look.tray.key
      pictures: "trays"
      onPicked: key => Look.choose("trayLook", key)
    }
  }
  Component {
    id: player
    Styles {
      options: Player.styles
      used: Player.style.key
      pictures: "players"
      onPicked: key => Settings.set("player", key)
    }
  }
  Component {
    id: power
    Styles {
      options: Session.styles
      used: Session.style.key
      pictures: "power"
      onPicked: key => Settings.set("powerMenu", key)
    }
  }
}
