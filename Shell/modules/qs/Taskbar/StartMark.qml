pragma ComponentBehavior: Bound
import QtQuick 6.10
import QtQuick.Shapes
import qs.Commons
import qs.Widgets

// What the Start button shows: a sign from Look.marks. Each has its own way of saying that Start is open.
Item {
  id: root
  property bool open: false
  property bool hot: false
  property string mark: Look.mark
  property bool keycap: false            // it stands on a key in the accent colour
  readonly property bool awake: open || hot
  readonly property color ink: keycap ? Color.accentText : Color.text
  readonly property color tint: keycap ? Color.accentText : Color.accent
  implicitWidth: loader.implicitWidth
  implicitHeight: loader.implicitHeight
  component Ease: NumberAnimation {
    duration: Style.ms(280)
    easing.type: Easing.BezierSpline
    easing.bezierCurve: Style.decelerate
  }

  Loader {
    id: loader
    anchors.centerIn: parent
    sourceComponent: ({
        kade: kadeMark, logo: logoMark, panes: panesMark, drift: driftMark, deck: deckMark, grid: gridMark, orbit: orbitMark, moon: moonMark, spark: sparkMark,
        diamond: diamondMark, bars: barsMark, stream: streamMark, arrow: arrowMark, cover: coverMark, keys: keysMark, cross: crossMark, index: indexMark
      })[root.mark] ?? logoMark
  }
  Component {
    id: logoMark
    StartLogo {}
  }
  // The e of the wordmark: the upper part floats on the waterline and bobs up
  Component {
    id: kadeMark
    Item {
      implicitWidth: 24
      implicitHeight: 24
      Shape {
        width: 24
        height: 24
        preferredRendererType: Shape.CurveRenderer
        y: root.open ? -2 : root.hot ? -1 : 0
        Behavior on y { Ease {} }
        ShapePath {
          strokeWidth: -1
          fillColor: root.ink
          PathSvg { path: "M1.24 14.3A11 11 0 1 1 22.76 14.3Z" }
        }
      }
      Shape {
        width: 24
        height: 24
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
          strokeWidth: -1
          fillColor: root.tint
          PathSvg { path: "M1.96 16.5H17.72L20.36 19.14A11 11 0 0 1 1.96 16.5Z" }
        }
      }
    }
  }
  // The Windows logo in one colour; the panes close up
  Component {
    id: panesMark
    Item {
      implicitWidth: 22
      implicitHeight: 22
      Repeater {
        model: 4
        Rectangle {
          required property int index
          readonly property real apart: root.awake ? 0 : 1
          x: index % 2 ? 11 + apart : 0 - apart + 1
          y: index > 1 ? 11 + apart : 0 - apart + 1
          width: 10
          height: 10
          radius: 1.5
          color: root.open ? root.tint : root.ink
          Behavior on x { Ease {} }
          Behavior on y { Ease {} }
        }
      }
    }
  }
  // Nine dots; the outer ones step back
  Component {
    id: gridMark
    Item {
      implicitWidth: 22
      implicitHeight: 22
      Repeater {
        model: 9
        Rectangle {
          required property int index
          readonly property bool middle: index === 4
          property real size: root.awake ? (middle ? 8 : 3.5) : 5
          x: 3 + (index % 3) * 8 - size / 2
          y: 3 + Math.floor(index / 3) * 8 - size / 2
          width: size
          height: size
          radius: size / 2
          color: middle ? root.tint : root.ink
          Behavior on size { Ease {} }
        }
      }
    }
  }
  // A planet with a moon that goes round it
  Component {
    id: orbitMark
    Item {
      implicitWidth: 24
      implicitHeight: 24
      Rectangle {
        anchors.centerIn: parent
        width: root.open ? 9 : 13
        height: width
        radius: width / 2
        color: root.ink
        Behavior on width { Ease {} }
      }
      Item {
        anchors.fill: parent
        rotation: root.open ? 225 : root.hot ? 90 : 0
        Behavior on rotation { Ease { duration: Style.ms(520) } }
        Rectangle {
          x: 17
          y: 0
          width: 6
          height: 6
          radius: 3
          color: root.tint
        }
      }
    }
  }
  // A moon that grows full
  Component {
    id: moonMark
    Item {
      id: moon
      implicitWidth: 22
      implicitHeight: 22
      property real phase: root.open ? 1 : root.hot ? 0.45 : 0
      readonly property real bulge: 1.333 * (-4.5 + 14.5 * phase)    // of the inner edge
      Behavior on phase { Ease { duration: Style.ms(420) } }
      Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
          strokeWidth: -1
          fillColor: root.open ? root.tint : root.ink
          startX: 11
          startY: 1
          PathArc { x: 11; y: 21; radiusX: 10; radiusY: 10; direction: PathArc.Counterclockwise }
          PathCubic {
            x: 11
            y: 1
            control1X: 11 + moon.bulge
            control1Y: 21
            control2X: 11 + moon.bulge
            control2Y: 1
          }
        }
      }
      rotation: -28
    }
  }
  // A star with four points that turns
  Component {
    id: sparkMark
    Item {
      implicitWidth: 24
      implicitHeight: 24
      rotation: root.open ? 90 : root.hot ? 45 : 0
      scale: root.hot && !root.open ? 1.08 : 1
      Behavior on rotation { Ease { duration: Style.ms(420) } }
      Behavior on scale { Ease {} }
      Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
          strokeWidth: -1
          fillColor: root.open ? root.tint : root.ink
          PathSvg { path: "M12 0 C13 8 16 11 24 12 C16 13 13 16 12 24 C11 16 8 13 0 12 C8 11 11 8 12 0 Z" }
        }
      }
    }
  }
  // Two halves that slide past each other
  Component {
    id: diamondMark
    Item {
      implicitWidth: 24
      implicitHeight: 24
      Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        y: root.awake ? -2.5 : 0
        Behavior on y { Ease {} }
        ShapePath {
          strokeWidth: -1
          fillColor: root.ink
          PathSvg { path: "M12 1 L23 11 L1 11 Z" }
        }
      }
      Shape {
        width: 24
        height: 24
        preferredRendererType: Shape.CurveRenderer
        y: root.awake ? 2.5 : 0
        Behavior on y { Ease {} }
        ShapePath {
          strokeWidth: -1
          fillColor: root.tint
          PathSvg { path: "M12 23 L1 13 L23 13 Z" }
        }
      }
    }
  }
  // Three columns that trade heights
  Component {
    id: barsMark
    Item {
      implicitWidth: 20
      implicitHeight: 20
      Repeater {
        model: 3
        Rectangle {
          required property int index
          readonly property var rest: [10, 20, 14]
          readonly property var lit: [20, 9, 17]
          x: index * 7.5
          y: 20 - height
          width: 5
          height: (root.awake ? lit : rest)[index]
          radius: 2
          color: index === 1 ? root.tint : root.ink
          Behavior on height { Ease {} }
        }
      }
    }
  }
  // Points up at what it opens, and down once that is there
  Component {
    id: arrowMark
    Item {
      implicitWidth: 22
      implicitHeight: 22
      rotation: root.open ? 180 : 0
      Behavior on rotation { Ease {} }
      Repeater {
        model: 2
        Rectangle {
          required property int index
          x: index ? 9 : -1
          y: 9 - (root.hot && !root.open ? 2 : 0)
          width: 14
          height: 4
          radius: 2
          rotation: index ? 45 : -45
          color: root.ink
          Behavior on y { Ease {} }
        }
      }
    }
  }
  // Four dots that part
  Component {
    id: driftMark
    Item {
      implicitWidth: 24
      implicitHeight: 24
      Repeater {
        model: 4
        Rectangle {
          required property int index
          readonly property real out: root.open ? 1 : root.hot ? 0.5 : 0
          x: index % 2 ? 13 + out * 2 : 1 - out * 2
          y: index > 1 ? 13 + out * 2 : 1 - out * 2
          width: 10
          height: 10
          radius: root.open ? 5 : 3.5
          color: index === 0 ? root.tint : Qt.alpha(root.tint, 0.9 - index * 0.17)
          Behavior on x { Ease {} }
          Behavior on y { Ease {} }
          Behavior on radius { Ease {} }
        }
      }
    }
  }
  // Tiles that change places
  Component {
    id: deckMark
    Item {
      implicitWidth: 22
      implicitHeight: 22
      readonly property bool swap: root.awake
      Rectangle {
        width: 22
        height: parent.swap ? 7 : 12
        color: root.tint
        radius: 2
        Behavior on height { Ease {} }
      }
      Rectangle {
        y: parent.swap ? 10 : 15
        width: parent.swap ? 13 : 7
        height: parent.swap ? 12 : 7
        color: root.ink
        radius: 2
        Behavior on y { Ease {} }
        Behavior on width { Ease {} }
        Behavior on height { Ease {} }
      }
      Rectangle {
        anchors.right: parent.right
        y: parent.swap ? 10 : 15
        width: parent.swap ? 6 : 12
        height: parent.swap ? 12 : 7
        color: Qt.alpha(root.ink, 0.5)
        radius: 2
        Behavior on y { Ease {} }
        Behavior on width { Ease {} }
        Behavior on height { Ease {} }
      }
    }
  }
  // An asterisk that turns as it opens
  Component {
    id: coverMark
    Item {
      implicitWidth: 24
      implicitHeight: 24
      rotation: root.open ? 60 : root.hot ? 30 : 0
      Behavior on rotation { Ease {} }
      Repeater {
        model: 3
        Rectangle {
          required property int index
          anchors.centerIn: parent
          width: 4.5
          height: 23
          radius: 2.25
          rotation: index * 60
          color: root.tint
        }
      }
    }
  }
  // Lines of a list, running out to different lengths
  Component {
    id: streamMark
    Item {
      implicitWidth: 22
      implicitHeight: 20
      Repeater {
        model: 3
        Rectangle {
          required property int index
          readonly property var rest: [22, 13, 17]
          readonly property var lit: [12, 22, 15]
          y: index * 8
          width: (root.awake ? lit : rest)[index]
          height: 4
          radius: 2
          color: index === 1 ? root.tint : root.ink
          Behavior on width { Ease {} }
        }
      }
    }
  }
  // A cross that turns into a close sign
  Component {
    id: crossMark
    Item {
      implicitWidth: 22
      implicitHeight: 22
      rotation: root.open ? 45 : root.hot ? 12 : 0
      Behavior on rotation { Ease {} }
      Rectangle {
        anchors.centerIn: parent
        width: 22
        height: 3
        radius: 1.5
        color: root.ink
      }
      Rectangle {
        anchors.centerIn: parent
        width: 3
        height: 22
        radius: 1.5
        color: root.ink
      }
    }
  }
  Component {
    id: keysMark
    Item {
      implicitWidth: 18
      implicitHeight: 18
      Rectangle {
        anchors.centerIn: parent
        width: root.open ? 8 : 16
        height: width
        radius: width / 2
        color: root.tint
        Behavior on width { Ease {} }
      }
    }
  }
  Component {
    id: indexMark
    NText {
      text: "Start"
      family: "Shell Serif"
      pointSize: 13.5
      color: root.awake ? root.ink : root.tint
    }
  }
}
