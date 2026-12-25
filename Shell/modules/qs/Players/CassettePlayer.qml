pragma ComponentBehavior: Bound
import QtQuick 6.10
import waku.services as S
import qs.Commons
import qs.Widgets
import qs.Data

// A tape. It winds from the left reel to the right one as the song goes, and each reel turns at the
// speed its size asks for. Another song is another tape.
PlayerStyle {
  id: root
  implicitWidth: 440
  implicitHeight: S.Media.duration > 0 ? 432 : 392

  readonly property string song: S.Media.title + "\n" + S.Media.artist
  property string title: S.Media.title    // on the label; changes while no tape is in
  property string artist: S.Media.artist
  property real away: 0                  // 0 in place, 1 out to one side, -1 to the other
  onSongChanged: if (moving)
    swapping.restart()
  else
    write()
  function write(): void {
    title = S.Media.title;
    artist = S.Media.artist;
  }
  SequentialAnimation {
    id: swapping
    NumberAnimation {
      target: root
      property: "away"
      to: -Player.direction
      duration: Style.ms(210)
      easing.type: Easing.InQuad
    }
    ScriptAction {
      script: root.write()
    }
    NumberAnimation {
      target: root
      property: "away"
      from: Player.direction
      to: 0
      duration: Style.ms(420)
      easing.type: Easing.BezierSpline
      easing.bezierCurve: Style.decelerate
    }
  }
  PlayerMotor {
    id: motor
    style: root
    speed: 3400                          // of the tape; a reel turns by its share of that
  }

  readonly property int hub: 21
  readonly property int full: 55
  // The same length of tape makes a thinner ring on a fuller reel.
  function radius(share: real): real {
    return Math.sqrt(hub * hub + share * (full * full - hub * hub));
  }

  NCoverWash {
    anchors.fill: parent
    dim: 0.6
  }
  Item {
    clip: true
    width: parent.width
    height: 290
    Rectangle {
      id: tape
      x: 28 + root.away * root.width
      y: 28 - 40 * (1 - root.arrive)
      width: 384
      height: 244
      radius: 14
      rotation: root.away * 7
      color: "#232428"
      opacity: root.arrive
      Rectangle {
        x: 14
        width: parent.width - 28
        height: 1
        color: "#30ffffff"
      }
      Repeater {
        model: 4
        Rectangle {
          required property int index
          x: index % 2 ? tape.width - 20 : 10
          y: index > 1 ? tape.height - 20 : 10
          width: 10
          height: 10
          radius: 5
          color: "#101114"
          Rectangle {
            anchors.centerIn: parent
            width: 6
            height: 1.5
            rotation: 35 + parent.index * 40
            color: "#50535c"
          }
        }
      }
      // The label: paper, with a stripe of the cover
      NRounded {
        x: 28
        y: 20
        width: parent.width - 56
        height: 164
        radius: 7
        Rectangle {
          anchors.fill: parent
          color: "#e8e1d1"
        }
        Item {
          y: 62
          width: parent.width
          height: parent.height - y
          NCoverWash {
            anchors.fill: parent
            dim: 0.12
          }
        }
        NText {
          x: 14
          y: 8
          width: parent.width - 62
          height: 30
          text: root.title
          family: "Shell Serif"
          pointSize: 17
          color: "#1d1b18"
        }
        NText {
          x: 14
          y: 35
          width: parent.width - 62
          height: 20
          text: root.artist
          pointSize: Style.fontSizeS
          color: "#5d574c"
        }
        NText {
          anchors.right: parent.right
          anchors.rightMargin: 14
          y: 8
          text: "A"
          family: "Shell Wide"
          pointSize: 21
          color: "#1d1b18"
        }
      }
      NRounded {
        id: glass
        x: 74
        y: 92
        width: parent.width - 148
        height: 76
        radius: 20
        Rectangle {
          anchors.fill: parent
          color: "#121316"
        }
        component Reel: Item {
          id: reel
          property real share: 0
          readonly property real size: root.radius(share)
          property real angle: 0
          width: 0
          height: 0
          y: 38
          Connections {
            target: motor
            function onTurned(step: real): void {
              reel.angle = (reel.angle + step / reel.size) % 360;
            }
          }
          Rectangle {
            anchors.centerIn: parent
            width: reel.size * 2
            height: width
            radius: reel.size
            color: "#3a2a22"
            Rectangle {
              anchors.centerIn: parent
              width: parent.width - 8
              height: width
              radius: width / 2
              color: "#33241d"
            }
          }
          Rectangle {
            anchors.centerIn: parent
            width: root.hub * 2
            height: width
            radius: root.hub
            color: "#ece8df"
            rotation: reel.angle
            Rectangle {
              anchors.centerIn: parent
              width: 26
              height: 26
              radius: 13
              color: "#121316"
            }
            Repeater {
              model: 6
              Item {
                required property int index
                anchors.centerIn: parent
                rotation: index * 60
                Rectangle {
                  x: -2.5
                  y: -14
                  width: 5
                  height: 7
                  color: "#ece8df"
                }
              }
            }
          }
        }
        Reel {
          x: 48
          share: 1 - root.part
        }
        Reel {
          x: parent.width - 48
          share: root.part
        }
      }
      // The foot, with the holes for the machine
      Rectangle {
        x: 62
        y: parent.height - 42
        width: parent.width - 124
        height: 42
        radius: 4
        color: "#1b1c1f"
        Repeater {
          model: [34, 84, 170, 220]
          Rectangle {
            required property int modelData
            required property int index
            x: modelData - 5
            y: index % 3 ? 20 : 14
            width: 11
            height: 11
            radius: index % 3 ? 2 : 5.5
            color: "#0b0b0d"
          }
        }
      }
    }
  }
  PlayerRow {
    style: root
    x: 28
    y: 292
    width: parent.width - 56
    NSongLine {
      width: parent.width
      times: true
    }
  }
  PlayerRow {
    style: root
    y: root.implicitHeight - 82
    width: parent.width
    order: 1
    NSongKeys {
      anchors.horizontalCenter: parent.horizontalCenter
      keycaps: true
      play: 46
    }
  }
}
