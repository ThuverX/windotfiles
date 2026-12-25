import QtQuick 6.10
import waku
import qs.Commons
import qs.Data
import qs.Widgets

// A message of the shell, above the end of the taskbar. It takes no focus and goes by itself, unless you point at it.
PanelWindow {
  id: root
  property var notice: null              // the one you see; it stays while the window goes
  readonly property bool wanted: Notices.now !== null && Panels.open === ""
  onWantedChanged: update()
  property Connections _notices: Connections {
    target: Notices
    function onNowChanged(): void {
      root.update();
    }
  }
  function update(): void {
    if (wanted) {
      notice = Notices.now;
      screen = ScreenList.primary;
      going.restart();
    }
    visible = wanted;
  }
  property Timer _going: Timer {
    id: going
    interval: 9000
    onTriggered: if (over.hovered || !root.visible)
      restart();
    else if (root.notice)
      Notices.drop(root.notice.id)
  }

  property real slide: visible ? 1 : 0
  Behavior on slide {
    NumberAnimation {
      duration: root.visible ? Style.enter : Style.leave
      easing.type: Easing.BezierSpline
      easing.bezierCurve: root.visible ? Style.decelerate : Style.accelerate
    }
  }
  name: "win-notice"
  visible: false
  anchors.right: true
  anchors.bottom: true
  margins.right: Math.round(12 - (1 - slide) * (implicitWidth + 24))
  margins.bottom: Style.above + 12
  implicitWidth: 360
  implicitHeight: 84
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
      id: over
    }
    NPlate {
      anchors.fill: parent
      radius: Style.overlay
      onClicked: {
        const action = root.notice?.action;
        Notices.drop(root.notice.id);
        if (action)
          action();
      }
      NIcon {
        x: 18
        height: parent.height
        icon: root.notice?.icon ?? ""
        pointSize: 18
        color: root.notice?.urgent ? Color.attention : Color.accent
      }
      NText {
        x: 60
        y: 18
        width: parent.width - 100
        height: 24
        text: root.notice?.title ?? ""
        font.weight: Style.fontWeightSemiBold
      }
      NText {
        x: 60
        y: 42
        width: parent.width - 76
        height: 22
        text: root.notice?.text ?? ""
        pointSize: Style.fontSizeS
        color: Color.textSecondary
      }
    }
    NIconButton {
      anchors.right: parent.right
      anchors.rightMargin: 6
      y: 6
      baseSize: 28
      iconSize: 7.5
      icon: "close"
      onClicked: Notices.drop(root.notice.id)
    }
  }
}
