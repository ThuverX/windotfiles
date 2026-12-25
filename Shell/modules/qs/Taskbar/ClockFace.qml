pragma ComponentBehavior: Bound
import QtQuick 6.10
import waku
import waku.services as S
import qs.Commons
import qs.Widgets

// The clock, with one of the faces a look can have. The time is always the first thing you can read.
Item {
  id: root
  property LookSpec look: Look.clock
  property real room: 1000               // how high it may get; a small taskbar makes it smaller
  readonly property real fit: Math.min(1, room / Math.max(1, face.implicitHeight))
  property date now: clock.date
  readonly property string time: Format.time(now, Settings.seconds)
  readonly property string day: now.toLocaleDateString(Qt.locale(), "ddd d MMM")
  implicitWidth: face.implicitWidth * fit
  implicitHeight: face.implicitHeight * fit
  SystemClock {
    id: clock
    precision: Settings.seconds ? SystemClock.Seconds : SystemClock.Minutes
  }
  Loader {
    id: face
    scale: root.fit
    transformOrigin: Item.TopLeft
    sourceComponent: ({ windows: two, stack: stack, tall: tall, serif: serif, thin: thin, lcd: lcd, status: display, mono: mono })[root.look.clock] ?? two
  }
  // Rolls to the next minute in the expressive setting. Seconds would keep it rolling all day.
  component Time: NTextSlide {
    text: root.time
    rolling: true
    moves: Style.expressive && Settings.clockRolls && !Settings.seconds
  }
  Component {
    id: two
    Column {
      Time {
        anchors.right: parent.right
        height: 16
        pointSize: Style.fontSizeS
      }
      NText {
        anchors.right: parent.right
        height: 16
        text: root.now.toLocaleDateString(Qt.locale(), Locale.ShortFormat)
        pointSize: Style.fontSizeS
      }
    }
  }
  Component {
    id: stack
    Column {
      Time {
        anchors.right: parent.right
        height: 19
        pointSize: 11.25
        weight: root.look.strong
      }
      NText {
        anchors.right: parent.right
        height: 15
        text: root.day
        pointSize: Style.fontSizeXS
        color: Color.textSecondary
      }
    }
  }
  Component {
    id: tall
    Row {
      spacing: 9
      Time {
        anchors.verticalCenter: parent.verticalCenter
        family: root.look.num
        pointSize: 21
      }
      Column {
        anchors.verticalCenter: parent.verticalCenter
        NText {
          height: 14
          text: root.now.toLocaleDateString(Qt.locale(), "dddd")
          pointSize: Style.fontSizeXS
        }
        NText {
          height: 14
          text: root.now.toLocaleDateString(Qt.locale(), "d MMMM")
          pointSize: Style.fontSizeXS
          color: Color.textSecondary
        }
      }
    }
  }
  Component {
    id: serif
    Time {
      family: root.look.num
      pointSize: 21
      color: Color.accent
    }
  }
  Component {
    id: thin
    Row {
      spacing: 10
      NText {
        anchors.verticalCenter: parent.verticalCenter
        text: root.day
        pointSize: Style.fontSizeS
        color: Color.textSecondary
      }
      Time {
        anchors.verticalCenter: parent.verticalCenter
        pointSize: 13.5
      }
    }
  }
  Component {
    id: lcd
    Rectangle {
      implicitWidth: digits.implicitWidth + 20
      implicitHeight: 40
      radius: 5
      color: "#141a12"
      border.width: 1
      border.color: "#0c0d0a"
      Column {
        id: digits
        anchors.centerIn: parent
        Time {
          height: 20
          family: "Shell Mono"
          pointSize: 13
          color: Color.lcd
        }
        NText {
          anchors.right: parent.right
          height: 12
          text: root.day.toUpperCase()
          family: "Shell Mono"
          pointSize: 7
          color: Color.lcdDim
        }
      }
    }
  }
  // Console: the clock is a display. While the volume changes it shows that instead.
  Component {
    id: display
    Rectangle {
      id: panel
      readonly property int volume: S.AudioOutput.volume
      readonly property bool muted: S.AudioOutput.muted
      property bool primed: false
      implicitWidth: Math.max(92, face2.implicitWidth + 16)
      implicitHeight: 36
      radius: 5
      color: "#10160f"
      function say(): void {
        if (primed)
          hold.restart();
      }
      onVolumeChanged: say()
      onMutedChanged: say()
      Timer {
        running: true
        interval: 1500
        onTriggered: panel.primed = true
      }
      Timer {
        id: hold
        interval: 1400
      }
      Column {
        id: face2
        visible: !hold.running
        anchors.centerIn: parent
        Time {
          anchors.horizontalCenter: parent.horizontalCenter
          height: 19
          family: "Shell Mono"
          pointSize: 12.75
          color: Color.lcd
        }
        NText {
          anchors.horizontalCenter: parent.horizontalCenter
          height: 12
          text: root.day.toUpperCase()
          family: "Shell Mono"
          pointSize: 7.5
          color: Color.lcdDim
        }
      }
      Item {
        visible: hold.running
        anchors.fill: parent
        anchors.margins: 8
        NText {
          y: -4
          width: parent.width
          text: panel.muted ? "MUTED" : "VOL " + panel.volume
          family: "Shell Mono"
          pointSize: 10.5
          color: Color.lcd
        }
        NSegmentBar {
          anchors.bottom: parent.bottom
          count: 13
          blockHeight: 5
          value: panel.muted ? 0 : panel.volume / 100
        }
      }
    }
  }
  Component {
    id: mono
    NText {
      text: root.day + "  " + root.time
      family: "Shell Mono"
      pointSize: Style.fontSizeS
    }
  }
}
