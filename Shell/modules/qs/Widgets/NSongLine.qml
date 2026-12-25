import QtQuick 6.10
import QtQuick.Window 6.10
import waku.services as S
import qs.Commons

// Where the song is. In the expressive setting the played part is a wave that lies down when
// you pause.
// Click or drag to go somewhere else.
Item {
  id: root
  property bool times: false             // minutes and seconds under it
  property color color: "#ffffff"
  property real position: 0              // moves evenly, while waku only tells once a second
  readonly property real length: Math.max(1, S.Media.duration)
  readonly property bool busy: grab.containsMouse || grab.pressed
  readonly property real pointed: Math.max(0, Math.min(1, (grab.mouseX - 6) / Math.max(1, width - 12))) * length
  readonly property real shown: grab.pressed ? pointed : position
  visible: S.Media.duration > 0
  // Inside a window that is closed, everything still counts as visible.
  readonly property bool seen: visible && Window.window !== null && Window.window.visible
  implicitHeight: times ? 38 : 16

  function follow(): void {
    run.stop();
    position = S.Media.position;
    if (seen && S.Media.playing && Style.speed > 0) {
      run.to = Math.min(S.Media.duration, position + 1.2);
      run.start();
    }
  }
  onSeenChanged: follow()
  Component.onCompleted: follow()
  Connections {
    target: S.Media
    function onPositionChanged(): void {
      root.follow();
    }
    function onPlayingChanged(): void {
      root.follow();
    }
  }
  // A little longer than a second, so it does not stand still when waku is late.
  NumberAnimation {
    id: run
    target: root
    property: "position"
    duration: 1200
  }

  ShaderEffect {
    id: line
    width: parent.width
    height: 16
    property vector2d size: Qt.vector2d(width, height)
    property real value: Math.min(1, root.shown / root.length)
    property real wave: Style.expressive && S.Media.playing && !grab.pressed ? 1 : 0
    property real knob: root.busy ? 1 : 0
    property real phase: 0
    property color ink: root.color
    fragmentShader: "../../../assets/shaders/song.frag.qsb"
    Behavior on wave {
      NumberAnimation {
        duration: Style.ms(450)
        easing.type: Easing.OutCubic
      }
    }
    Behavior on knob {
      NumberAnimation {
        duration: Style.ms(160)
        easing.type: Easing.OutCubic
      }
    }
    NumberAnimation on phase {
      running: root.seen && S.Media.playing && Style.expressive
      loops: Animation.Infinite
      from: 0
      to: 2 * Math.PI
      duration: 2600
    }
  }
  NText {
    visible: root.times
    y: 20
    text: Format.duration(root.shown)
    pointSize: Style.fontSizeS
    color: "#c8ffffff"
  }
  NText {
    visible: root.times
    anchors.right: parent.right
    y: 20
    text: "-" + Format.duration(Math.max(0, root.length - root.shown))
    pointSize: Style.fontSizeS
    color: "#c8ffffff"
  }
  // Where a click would take you
  Rectangle {
    visible: root.times && opacity > 0
    opacity: root.busy ? 1 : 0
    x: Math.max(0, Math.min(root.width - width, grab.mouseX - width / 2))
    y: -height - 2
    width: there.implicitWidth + 16
    height: 24
    radius: Style.control
    color: "#e0101010"
    Behavior on opacity {
      NumberAnimation {
        duration: Style.ms(120)
      }
    }
    NText {
      id: there
      anchors.centerIn: parent
      text: Format.duration(root.pointed)
      pointSize: Style.fontSizeS
      color: "#ffffff"
    }
  }
  MouseArea {
    id: grab
    width: parent.width
    height: 18
    hoverEnabled: true
    preventStealing: true
    onReleased: {
      S.Media.seek(root.pointed);
      root.position = root.pointed;
    }
  }
}
