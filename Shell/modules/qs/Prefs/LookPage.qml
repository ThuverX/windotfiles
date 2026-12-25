pragma ComponentBehavior: Bound
import QtQuick 6.10
import qs.Commons
import qs.Widgets
import qs.Flyouts
import qs.Taskbar

Page {
  id: root
  // One of the four things that have a look, as pictures to choose from
  component Looks: Grid {
    id: looks
    required property string part        // for Look.choose
    required property var options
    required property var used
    property string pictures: ""         // their folder in assets; without one they are clocks, which draw themselves
    property real ratio: 9 / 16
    x: -6
    bottomPadding: 8
    Repeater {
      model: looks.options
      PictureCard {
        id: card
        required property var modelData
        width: 740 / looks.columns
        margin: 6
        ratio: looks.ratio
        picture: looks.pictures === "" ? "" : looks.pictures + "/" + modelData.key
        text: modelData.label
        mine: modelData === looks.used
        onClicked: Look.choose(looks.part, modelData.key)
        drawing: Rectangle {
          visible: looks.pictures === ""
          anchors.fill: parent
          color: Color.backing(card.modelData.glass)
          ClockFace {
            anchors.centerIn: parent
            visible: parent.visible
            look: card.modelData
          }
        }
      }
    }
  }

  Heading {
    text: "Start"
  }
  Looks {
    columns: 4
    part: "look"
    options: Array.from(Look.all)
    used: Look.now
    pictures: "starts"
  }
  Heading {
    text: "Taskbar"
  }
  Looks {
    columns: 2
    part: "barLook"
    options: Look.bars
    used: Look.bar
    pictures: "bars"
    ratio: 84 / 640
  }
  Heading {
    text: "Clock"
  }
  Looks {
    columns: 4
    part: "clockLook"
    options: Look.clocks
    used: Look.clock
    ratio: 0.34
  }
  Heading {
    text: "Tray"
  }
  Looks {
    columns: 3
    part: "trayLook"
    options: Look.trays
    used: Look.tray
    pictures: "trays"
  }
  Heading {
    text: "Colours and text"
  }
  Option {
    text: "Accent colour"
    sub: Settings.accent === "look" ? "The one that Start's look has" : Settings.accent === "windows" ? "The one from Windows" : Settings.accent === "wallpaper" ? "Follows your wallpaper" : "Your own, in every look"
    Row {
      spacing: 10
      NSegments {
        model: [{ text: "Look", value: "look" }, { text: "Windows", value: "windows" }, { text: "Wallpaper", value: "wallpaper" }]
        value: Settings.accent
        onPicked: value => Settings.set("accent", value)
      }
      Repeater {
        model: ["#9db9ff", "#5fd0c5", "#8fd68a", "#ffc857", "#ff8a5c", "#ff7a9c", "#c79bff"]
        NPlate {
          id: dab
          required property string modelData
          readonly property bool here: Settings.accent === modelData
          width: 34
          height: 34
          radius: 17
          colorIdle: modelData
          colorHover: Qt.lighter(modelData, 1.12)
          colorPressed: Qt.darker(modelData, 1.1)
          onClicked: Settings.set("accent", modelData)
          NIcon {
            anchors.centerIn: parent
            icon: dab.here ? "check" : ""
            pointSize: Style.fontSizeM
            color: "#101014"
          }
        }
      }
    }
  }
  Option {
    text: "Background colour"
    sub: "The glass and the glow behind everything, and how that goes with the accent"
  }
  Grid {
    x: -6
    columns: 4
    bottomPadding: 8
    Repeater {
      model: Color.harmonies
      NPlate {
        id: harmony
        required property var modelData
        readonly property bool here: Settings.backing === modelData.key
        width: 182
        height: 76
        radius: 8
        active: here
        onClicked: Settings.set("backing", modelData.key)
        // The two colours as they would stand together
        Rectangle {
          x: 6
          y: 6
          width: parent.width - 12
          height: 38
          radius: 6
          gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: Color.backing("#101420", harmony.modelData.key) }
            GradientStop { position: 1; color: Color.backing("#2b4594", harmony.modelData.key) }
          }
          Rectangle {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            width: 34
            height: 10
            radius: 5
            color: Color.accent
          }
        }
        NText {
          x: 8
          y: 48
          width: parent.width - 34
          height: 22
          text: harmony.modelData.text
          pointSize: Style.fontSizeS
          font.weight: harmony.here ? 700 : 400
        }
        NIcon {
          anchors.right: parent.right
          anchors.rightMargin: 10
          y: 48
          height: 22
          icon: harmony.here ? "check" : ""
          pointSize: Style.fontSizeS
          color: Color.accent
        }
      }
    }
  }
  Level {
    enabled: Settings.backing !== "look" && Settings.backing !== "neutral"
    text: "Strength"
    sub: "Of the background colour"
    value: Settings.backingPower * 100
    onMoved: value => Settings.set("backingPower", Math.round(value) / 100)
  }
  Level {
    text: "See-through"
    sub: "How much of the blur behind it you see"
    value: Settings.seeThrough * 100
    reading: Math.abs(value - 50) < 1 ? "Look" : Math.round(value) + "%"
    onMoved: value => Settings.set("seeThrough", Math.abs(value - 50) < 3 ? 0.5 : Math.round(value) / 100)
  }
  Choice {
    text: "Text size"
    key: "textScale"
    model: [{ text: "Small", value: 0.92 }, { text: "Normal", value: 1 }, { text: "Large", value: 1.1 }]
  }
  Heading {
    text: "Movement"
  }
  Choice {
    text: "Animations"
    sub: ({ off: "Everything is just there", expressive: "Everything shows where it came from" })[Settings.motion] ?? "Short, and only where they help"
    key: "motion"
    model: [{ text: "Off", value: "off" }, { text: "Normal", value: "normal" }, { text: "Expressive", value: "expressive" }]
  }
  Choice {
    enabled: Settings.motion !== "off"
    text: "Speed"
    key: "speed"
    model: [{ text: "Slow", value: 0.6 }, { text: "Normal", value: 1 }, { text: "Fast", value: 1.6 }]
  }
}
