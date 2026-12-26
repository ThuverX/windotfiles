import QtQuick 6.10
import waku
import waku.services as S
import qs.Commons
import qs.Data
import qs.Widgets

// The volume or the brightness while you change it, above the middle of the taskbar. It takes no focus and goes by
// itself, unless you point at it. You can drag it or scroll on it.
PanelWindow {
  id: root
  property bool volume: true             // it stays what it was while the window goes
  readonly property bool wanted: Levels.now !== ""
  onWantedChanged: {
    if (wanted)
      screen = ScreenList.primary;
    visible = wanted;
  }
  property Connections _levels: Connections {
    target: Levels
    function onNowChanged(): void {
      if (Levels.now !== "")
        root.volume = Levels.volume;
    }
  }
  readonly property bool silent: volume && S.AudioOutput.muted

  property real slide: visible ? 1 : 0
  Behavior on slide {
    NumberAnimation {
      duration: root.visible ? Style.enter : Style.leave
      easing.type: Easing.BezierSpline
      easing.bezierCurve: root.visible ? Style.decelerate : Style.accelerate
    }
  }
  name: "win-level"
  visible: false
  // Comes up from behind the taskbar
  onBackingWindowVisibleChanged: if (backingWindowVisible)
    Qt.callLater(() => Panels.raiseTaskbar())
  anchors.bottom: true
  margins.bottom: Math.round((Style.above + 12 + implicitHeight) * slide - implicitHeight)
  implicitWidth: 300
  implicitHeight: 48
  exclusionMode: ExclusionMode.Ignore
  layer: WlrLayer.Overlay
  keyboardFocus: WlrKeyboardFocus.None
  hideDelay: Style.leave
  color: "transparent"
  backdrop: Backdrop.Blur

  Item {
    anchors.fill: parent
    NAcrylic {
      anchors.fill: parent
      tint: Color.menuGlass
    }
    HoverHandler {
      onHoveredChanged: Levels.held = hovered
    }
    WheelHandler {
      onWheel: event => Levels.set(Math.max(0, Math.min(100, Levels.value + (event.angleDelta.y > 0 ? 1 : -1) * Settings.volumeStep)))
    }
    NIconButton {
      x: 8
      y: 8
      baseSize: 32
      iconSize: 12
      icon: root.volume ? Controls.volumeIcon : "brightness"
      enabled: root.volume
      opacity: 1
      onClicked: S.AudioOutput.muted = !S.AudioOutput.muted
    }
    NSlider {
      x: 50
      y: 8
      width: parent.width - 108
      from: 0
      to: 100
      value: root.volume ? S.AudioOutput.volume : S.ControlCenter.brightness
      fillColor: root.silent ? Color.textTertiary : Color.accent
      onMoved: Levels.set(Math.round(value))
    }
    NText {
      x: parent.width - width - 16
      width: 34
      height: parent.height
      horizontalAlignment: Text.AlignRight
      text: root.volume ? S.AudioOutput.volume : S.ControlCenter.brightness
      family: Look.now.num
      color: root.silent ? Color.textTertiary : Color.text
    }
  }
}
