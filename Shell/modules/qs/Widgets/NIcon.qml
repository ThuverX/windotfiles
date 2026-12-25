import QtQuick 6.10
import qs.Commons

Text {
  id: root
  property string icon: ""
  property real pointSize: Style.fontSizeL
  // Turning `awake` on plays the icon's own move once: bells swing, folders lift. A gear turns, and turns back
  // when `awake` goes off.
  property bool awake: false
  readonly property string move: ({
      settings: "turn", refresh: "turn", restart: "turn", "dark-mode": "turn", brightness: "turn",
      bell: "swing", pin: "swing", unpin: "swing", search: "swing", trash: "swing", lock: "swing", run: "swing",
      "chevron-up": "up", "sort-top": "up", "folder-open": "up", folder: "up", user: "up", desktop: "up",
      "chevron-down": "down", download: "down",
      "chevron-right": "right", "media-next": "right", signout: "right", "new-window": "right",
      "chevron-left": "left", back: "left", "media-prev": "left"
    })[icon] ?? "pop"
  onAwakeChanged: {
    if (move === "turn") {
      spin.to = awake && Style.lively ? 90 : 0;
      spin.restart();
    } else if (awake && Style.lively && icon !== "") {
      act.restart();
    }
  }
  NumberAnimation {
    id: spin
    target: turn
    property: "angle"
    duration: Style.ms(420)
    easing.type: Easing.OutCubic
  }

  visible: icon !== ""
  text: icon === "" ? "" : (Icons.get(icon) ?? Icons.get(Icons.defaultIcon))
  textFormat: Text.PlainText
  font.family: Icons.fontFamily
  font.pointSize: Math.max(1, pointSize)
  color: Color.text
  verticalAlignment: Text.AlignVCenter
  transform: [
    Rotation {
      id: turn
      origin.x: root.width / 2
      origin.y: root.move === "swing" ? 2 : root.height / 2
    },
    Scale {
      id: grow
      origin.x: root.width / 2
      origin.y: root.height / 2
      yScale: xScale
    },
    Translate {
      id: shift
    }
  ]
  ParallelAnimation {
    id: act
    readonly property int go: ({ up: -1, left: -1, down: 1, right: 1 })[root.move] ?? 0
    readonly property bool sideways: root.move === "left" || root.move === "right"
    SequentialAnimation {
      NumberAnimation { target: turn; property: "angle"; to: root.move === "swing" ? 16 : 0; duration: 90; easing.type: Easing.OutCubic }
      NumberAnimation { target: turn; property: "angle"; to: root.move === "swing" ? -11 : 0; duration: 130; easing.type: Easing.InOutSine }
      NumberAnimation { target: turn; property: "angle"; to: 0; duration: 170; easing.type: Easing.OutSine }
    }
    SequentialAnimation {
      NumberAnimation { target: grow; property: "xScale"; to: root.move === "pop" ? 0.82 : 1; duration: 80; easing.type: Easing.OutCubic }
      NumberAnimation { target: grow; property: "xScale"; to: root.move === "pop" ? 1.1 : 1; duration: 130; easing.type: Easing.OutCubic }
      NumberAnimation { target: grow; property: "xScale"; to: 1; duration: 140; easing.type: Easing.InOutSine }
    }
    SequentialAnimation {
      NumberAnimation { target: shift; property: act.sideways ? "x" : "y"; to: act.go * 4; duration: 110; easing.type: Easing.OutCubic }
      NumberAnimation { target: shift; property: act.sideways ? "x" : "y"; to: 0; duration: 220; easing.type: Easing.OutCubic }
    }
  }
  horizontalAlignment: Text.AlignHCenter
}
