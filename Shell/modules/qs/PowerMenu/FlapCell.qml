pragma ComponentBehavior: Bound
import QtQuick 6.10
import qs.Commons
import qs.Widgets

// One letter of a station board: two halves, of which the upper one falls over the lower at every step.
Item {
  id: root
  property string wanted: " "
  property color ink: "#f2efe6"
  property int wait: 0                   // steps before it begins
  property string now: " "
  property string old: " "
  property int steps: 0
  property real fall: 1
  readonly property bool busy: steps > 0 || now !== wanted
  readonly property string letters: "ABCDEFGHIKLMNOPRSTUVWY0123456789"
  onWantedChanged: {
    if (Style.speed <= 0) {
      old = now = wanted;
      return;
    }
    steps = wait + 2 + Math.floor(Math.random() * 4);
  }
  function step(): void {
    if (!busy)
      return;
    steps--;
    if (steps > 5)
      return;
    old = now;
    now = steps > 0 ? letters[Math.floor(Math.random() * letters.length)] : wanted;
    if (now !== old)
      falling.restart();
  }
  NumberAnimation {
    id: falling
    target: root
    property: "fall"
    from: 0
    to: 1
    duration: Style.ms(64)
  }
  component Half: Item {
    id: half
    property bool upper: true
    property string letter: " "
    y: upper ? 0 : root.height / 2 + 0.5
    width: root.width
    height: root.height / 2 - 0.5
    clip: true
    Rectangle {
      y: half.upper ? 0 : -root.height / 2
      width: root.width
      height: root.height
      radius: 4
      color: half.upper ? "#26272c" : "#1e1f24"
    }
    NText {
      y: half.upper ? 0 : -root.height / 2 - 0.5
      width: root.width
      height: root.height
      horizontalAlignment: Text.AlignHCenter
      text: half.letter
      family: "Shell Mono"
      pointSize: root.height * 0.47
      color: root.ink
    }
  }
  Half {
    letter: root.now
  }
  Half {
    upper: false
    letter: root.fall < 1 ? root.old : root.now
  }
  Half {
    visible: root.fall < 0.5
    letter: root.old
    transform: Scale {
      origin.y: root.height / 2
      yScale: 1 - 2 * root.fall
    }
  }
  Half {
    visible: root.fall >= 0.5 && root.fall < 1
    upper: false
    letter: root.now
    transform: Scale {
      yScale: 2 * root.fall - 1
    }
  }
}
