import QtQuick 6.10
import waku.services as S
import qs.Commons
import qs.Widgets
import qs.Data

// The player over the song on the taskbar, in the style you chose (qs/Players). Space pauses, Left and
// Right skip five seconds, Up, Down and the wheel set the volume, and Page Up and Page Down
// change the song.
Flyout {
  id: root
  key: "music"
  lags: false
  panelWidth: style.item ? style.item.implicitWidth : 380
  panelHeight: style.item ? style.item.implicitHeight : 128
  anchors.left: true
  margins.left: Math.round(Math.max(12, Math.min(Panels.musicAt - panelWidth / 2, (screen ? screen.width : 1920) - panelWidth - 12)))
  readonly property bool gone: !Player.here
  onGoneChanged: if (gone && Panels.open === key)
    Panels.closeAll()
  onOpening: keyboard.forceActiveFocus()

  Loader {
    id: style
    readonly property string file: "../Players/" + Player.style.file
    anchors.fill: parent
    active: Player.here
    onFileChanged: setSource(file, { panel: root })
    Component.onCompleted: setSource(file, { panel: root })
  }
  // Says the volume while the wheel or the keys change it.
  Rectangle {
    id: volume
    function show(delta: int): void {
      Controls.nudgeVolume(delta);
      waiting.restart();
    }
    anchors.horizontalCenter: parent.horizontalCenter
    y: 10
    width: said.implicitWidth + 28
    height: 32
    radius: 16
    color: "#d0101010"
    opacity: waiting.running ? 1 : 0
    visible: opacity > 0
    Behavior on opacity {
      NumberAnimation {
        duration: Style.ms(140)
      }
    }
    Timer {
      id: waiting
      interval: 900
    }
    NText {
      id: said
      anchors.centerIn: parent
      text: S.AudioOutput.muted ? "Muted" : "Volume " + S.AudioOutput.volume + "%"
      pointSize: Style.fontSizeS
      color: "#ffffff"
    }
  }
  WheelHandler {
    acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
    onWheel: event => volume.show(event.angleDelta.y)
  }
  Item {
    id: keyboard
    focus: true
    Keys.onPressed: event => {
      const run = ({
          [Qt.Key_Space]: () => S.Media.playPause(),
          [Qt.Key_Left]: () => Player.skip(-5),
          [Qt.Key_Right]: () => Player.skip(5),
          [Qt.Key_Up]: () => volume.show(1),
          [Qt.Key_Down]: () => volume.show(-1),
          [Qt.Key_PageUp]: () => Player.previous(),
          [Qt.Key_PageDown]: () => Player.next()
        })[event.key];
      if (!run)
        return;
      run();
      event.accepted = true;
    }
  }
}
