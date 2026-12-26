pragma ComponentBehavior: Bound
import QtQuick 6.10
import waku.services as S
import qs.Commons
import qs.Widgets
import qs.Data
import qs.Start

// Keys: a control panel. Real keys that go down, faders for sound and light, switches with a lamp.
// One colour, one job: orange is Start and search, green is on, red is power. The display names what
// you point at, so the keys can stay small.
StartBase {
  id: root
  property int page: 0                   // 0 your pins, then all apps, 18 to a page
  property string hint: ""
  readonly property int perPage: 18
  readonly property var pool: page === 0 ? Pins.apps.slice(0, perPage) : Apps.all.slice((page - 1) * perPage, page * perPage)
  readonly property int pages: 1 + Math.ceil(Apps.all.length / perPage)
  panelWidth: 860
  panelHeight: 560
  room: perPage
  anchors.left: !Look.centered
  margins.left: Look.centered ? 0 : 12
  pinSpot: gridSpot(6, 98, 100)
  query: field.text
  onReset: {
    field.reset();
    page = 0;
    hint = "";
  }

  // ---- the display
  Rectangle {
    id: lcd
    x: 24
    y: 24
    width: 580
    height: 108
    radius: 8
    color: "#141a12"
    border.width: 2
    border.color: "#0c0d0a"
    readonly property color low: "#7f9b57"
    StartField {
      id: field
      start: root
      x: 18
      y: 8
      width: parent.width - 130
      height: 56
      icon: false
      family: "Shell Mono"
      pointSize: 20
      ink: Color.lcd
      placeholder: ""
      onArrow: (dx, dy) => root.walk(dx, dy, 6, root.pool)
      onEnter: root.openPin(root.pool)
    }
    NText {
      visible: !root.searching && field.text === ""
      x: 18
      y: 8
      width: parent.width - 130
      height: 56
      text: root.hint || "READY"
      family: "Shell Mono"
      pointSize: 20
      color: root.hint ? Color.lcd : lcd.low
      leftPadding: 14
    }
    NText {
      x: 18
      y: 70
      width: parent.width - 150
      text: root.searching ? (root.chosen ? "ENTER \u2192 " + root.chosen.name.toUpperCase() : "NOTHING FOUND") : Player.here ? "\u266a " + S.Media.title.toUpperCase() + " / " + S.Media.artist.toUpperCase() : "TYPE TO SEARCH"
      family: "Shell Mono"
      pointSize: 8.25
      color: lcd.low
    }
    S.Cpu {
      id: cpu
    }
    S.Memory {
      id: memory
    }
    Column {
      anchors.right: parent.right
      anchors.rightMargin: 18
      y: 20
      spacing: 12
      Repeater {
        model: [{ name: "CPU", value: cpu.percent }, { name: "MEM", value: memory.percent }]
        Item {
          id: bar
          required property var modelData
          width: 92
          height: 26
          NText {
            text: bar.modelData.name + " " + Math.round(bar.modelData.value)
            family: "Shell Mono"
            pointSize: 7.5
            color: lcd.low
          }
          NSegmentBar {
            y: 15
            blockWidth: 4.6
            blockHeight: 9
            off: "#243019"
            value: bar.modelData.value / 100
          }
        }
      }
    }
  }

  // ---- app keys: matches while you type, otherwise a page of apps
  Grid {
    x: 24
    y: 154
    columns: 6
    columnSpacing: 10
    rowSpacing: 12
    Repeater {
      model: root.searching ? root.own : root.pool
      KeysCap {
        onHint: text => root.hint = text
        id: app
        required property var modelData
        required property int index
        width: 88
        height: 88
        sorter: !root.searching && root.page === 0 ? root.sorter : null
        place: index
        cap: (root.searching ? index === root.current : index === root.pin) ? "#6b4a35" : "#3b3935"
        tip: modelData.name.toUpperCase()
        onClicked: root.launch(modelData)
        onRightClicked: mouse => root.appMenu(modelData, app, mouse)
        EntryIcon {
          anchors.horizontalCenter: parent.horizontalCenter
          y: 15
          size: 36
          entry: app.modelData
          glyphSize: 19
          color: "#f1ede4"
        }
        NText {
          x: 6
          y: 60
          width: parent.width - 12
          horizontalAlignment: Text.AlignHCenter
          text: app.modelData.name
          pointSize: 7.5
          color: "#d8d2c5"
        }
      }
    }
  }

  // The web under them, on wide keys because it is all words
  Grid {
    visible: root.searching
    x: 24
    y: 154 + Math.ceil(root.own.length / 6) * 100
    columns: 2
    columnSpacing: 10
    rowSpacing: 10
    Repeater {
      model: root.web.length
      KeysCap {
        id: site
        required property int index
        readonly property var entry: root.web[index] ?? null
        width: 284
        height: 23
        cap: root.current === root.own.length + index ? "#6b4a35" : "#2f312c"
        tip: entry ? entry.name.toUpperCase() : ""
        onHint: text => root.hint = text
        onClicked: root.launch(entry)
        EntryIcon {
          x: 8
          anchors.verticalCenter: parent.verticalCenter
          size: 16
          entry: site.entry
          glyphSize: 9
          color: "#f1ede4"
        }
        NText {
          x: 32
          width: parent.width - 40
          height: parent.height
          text: site.entry ? site.entry.name : ""
          pointSize: 8.25
          color: "#d8d2c5"
        }
      }
    }
  }

  // ---- bottom row: pages and folders
  Row {
    x: 24
    y: parent.height - 72
    spacing: 10
    KeysCap {
      onHint: text => root.hint = text
      width: 88
      height: 44
      icon: "chevron-left"
      tip: "PREVIOUS PAGE"
      onClicked: root.page = (root.page + root.pages - 1) % root.pages
    }
    Rectangle {
      width: 88
      height: 44
      radius: 5
      color: "#141a12"
      NText {
        anchors.centerIn: parent
        text: root.page === 0 ? "PINS" : "ALL " + root.page + "/" + (root.pages - 1)
        family: "Shell Mono"
        pointSize: 9
        color: Color.lcd
      }
    }
    KeysCap {
      onHint: text => root.hint = text
      width: 88
      height: 44
      icon: "chevron-right"
      tip: "NEXT PAGE"
      onClicked: root.page = (root.page + 1) % root.pages
    }
    Repeater {
      model: Folders.shown.slice(0, 3)
      KeysCap {
        onHint: text => root.hint = text
        id: folder
        required property var modelData
        width: 88
        height: 44
        cap: "#cfc8b9"
        ink: "#26241f"
        icon: modelData.icon
        tip: modelData.text.toUpperCase()
        onClicked: Folders.open(modelData)
      }
    }
  }

  // ---- right: faders, switches, power
  Row {
    x: 640
    y: 24
    spacing: 14
    KeysFader {
      onHint: text => root.hint = text
      height: 236
      name: "VOLUME"
      value: S.AudioOutput.volume / 100
      onMoved: value => S.AudioOutput.volume = Math.round(value * 100)
    }
    KeysFader {
      onHint: text => root.hint = text
      height: 236
      name: S.ControlCenter.brightnessAvailable ? "LIGHT" : "MIC"
      tint: "#e8c15a"
      value: (S.ControlCenter.brightnessAvailable ? S.ControlCenter.brightness : S.AudioInput.volume) / 100
      onMoved: value => {
        if (S.ControlCenter.brightnessAvailable)
          S.ControlCenter.setBrightness(Math.round(value * 100));
        else
          S.AudioInput.volume = Math.round(value * 100);
      }
    }
    Column {
      y: 2
      spacing: 10
      KeysCap {
        onHint: text => root.hint = text
        width: 58
        height: 52
        icon: "media-prev"
        tip: "PREVIOUS"
        enabled: S.Media.canPrevious
        onClicked: Player.previous()
      }
      KeysCap {
        onHint: text => root.hint = text
        width: 58
        height: 72
        cap: "#ddd7ca"
        ink: "#26241f"
        icon: S.Media.playing ? "media-pause" : "media-play"
        tip: S.Media.playing ? "PAUSE" : "PLAY"
        onClicked: S.Media.playPause()
      }
      KeysCap {
        onHint: text => root.hint = text
        width: 58
        height: 52
        icon: "media-next"
        tip: "NEXT"
        enabled: S.Media.canNext
        onClicked: Player.next()
      }
    }
  }
  Grid {
    x: 640
    y: 288
    columns: 2
    spacing: 12
    Repeater {
      model: Controls.toggles
      KeysCap {
        onHint: text => root.hint = text
        id: sw
        required property var modelData
        width: 92
        height: 66
        icon: ""
        lamp: true
        lit: modelData.on
        tip: modelData.text.toUpperCase() + (modelData.on ? " ON" : " OFF")
        onClicked: Controls.toggle(modelData.id)
        onRightClicked: mouse => root.switchMenu(modelData.id, sw, mouse)
        NIcon {
          x: 12
          y: 10
          icon: sw.modelData.icon
          pointSize: 13
          color: Color.dark ? Color.text : sw.ink
          awake: sw.hovering
        }
        NText {
          x: 12
          y: 41
          width: parent.width - 18
          text: ({ network: "NET", bluetooth: "BLUE", dnd: "QUIET", mic: "MIC" })[sw.modelData.id]
          family: "Shell Mono"
          pointSize: 7.5
          color: "#a49e92"
        }
      }
    }
  }
  Row {
    x: 640
    y: parent.height - 72
    spacing: 12
    KeysCap {
      onHint: text => root.hint = text
      width: 92
      height: 44
      icon: "settings"
      tip: "SETTINGS"
      onClicked: root.settings("")
    }
    KeysCap {
      onHint: text => root.hint = text
      id: power
      width: 92
      height: 44
      cap: "#b23a2e"
      ink: "#ffffff"
      icon: "power"
      tip: "POWER"
      onClicked: root.powerMenu(power)
    }
  }
}
