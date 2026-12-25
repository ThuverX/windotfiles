pragma ComponentBehavior: Bound
import QtQuick 6.10
import waku.services as S
import qs.Commons
import qs.Data
import qs.Flyouts
import qs.Widgets

Page {
  id: root
  component Devices: Column {
    id: list
    property var sound: null
    property string icon: ""
    width: parent ? parent.width : 0
    bottomPadding: 6
    Repeater {
      model: list.sound.devices
      Line {
        id: device
        required property var modelData
        icon: list.icon
        text: modelData.name
        on: modelData.id === list.sound.defaultDevice
        sub: on ? "In use" : ""
        does: on ? "" : "Use this one"
        onClicked: if (!on)
          list.sound.setDefaultDevice(modelData.id)
      }
    }
  }
  Heading {
    text: "Output"
  }
  Level {
    text: "Volume"
    sub: S.AudioOutput.muted ? "Muted" : ""
    value: S.AudioOutput.volume
    onMoved: value => S.AudioOutput.volume = Math.round(value)
  }
  Devices {
    sound: S.AudioOutput
    icon: "volume-3"
  }
  Heading {
    text: "Input"
  }
  Level {
    text: "Microphone"
    sub: S.AudioInput.muted ? "Muted" : ""
    value: S.AudioInput.volume
    onMoved: value => S.AudioInput.volume = Math.round(value)
  }
  Devices {
    sound: S.AudioInput
    icon: "mic"
  }
  Heading {
    visible: apps.count > 0
    text: "Apps"
  }
  Repeater {
    id: apps
    model: S.AudioStreams.streams.values
    Level {
      id: app
      required property var modelData
      text: modelData.name
      sub: modelData.muted ? "Muted" : modelData.active ? "Playing" : ""
      value: modelData.volume * 100
      onMoved: value => modelData.volume = Math.round(value) / 100
    }
  }
  Heading {
    text: "Music panel"
  }
  NText {
    bottomPadding: 8
    text: "What opens when you click the song on the taskbar"
    pointSize: Style.fontSizeS
    color: Color.textSecondary
  }
  Grid {
    x: -6
    columns: 4
    bottomPadding: 8
    Repeater {
      model: Player.styles
      PictureCard {
        required property var modelData
        width: 183
        margin: 6
        picture: "players/" + modelData.key
        text: modelData.text
        mine: modelData.key === Player.style.key
        onClicked: Settings.set("player", modelData.key)
      }
    }
  }
  Heading {
    text: "Scrolling"
  }
  Choice {
    text: "One step of the wheel"
    sub: "On the song, or the network and sound icons"
    key: "volumeStep"
    model: [{ text: "1%", value: 1 }, { text: "2%", value: 2 }, { text: "5%", value: 5 }, { text: "10%", value: 10 }]
  }
}
