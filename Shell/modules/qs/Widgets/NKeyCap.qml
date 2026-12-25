import QtQuick 6.10
import qs.Commons

// A key that really goes down, with an optional lamp. `tip` is what a display can say about it.
Item {
  id: root
  property color cap: "#2d3037"
  property color ink: "#f3f1ec"
  property string icon: ""
  property real iconSize: Style.fontSizeL
  property string tip: ""
  property bool lamp: false
  property bool lit: false
  property color lampColor: "#7bd88f"
  readonly property alias hovering: plate.hovering
  default property alias face: top.data
  signal clicked(var mouse)
  signal rightClicked(var mouse)
  signal hint(string text)
  onTipChanged: if (plate.hovering)
    hint(tip)

  // The well it sits in
  Rectangle {
    x: -1
    y: 2
    width: parent.width + 2
    height: parent.height + 1
    radius: Style.control + 1
    color: "#050608"
  }
  NPlate {
    id: plate
    width: parent.width
    height: parent.height
    y: pressed ? 2 : 0
    colorIdle: root.cap
    colorHover: Qt.lighter(root.cap, 1.18)
    colorPressed: Qt.darker(root.cap, 1.1)
    onClicked: mouse => root.clicked(mouse)
    onRightClicked: mouse => root.rightClicked(mouse)
    onHoveringChanged: root.hint(hovering ? root.tip : "")
    Behavior on y {
      NumberAnimation {
        duration: Style.ms(50)
      }
    }
    Rectangle {
      x: 5
      width: parent.width - 10
      height: 1
      color: "#2cffffff"
    }
    Item {
      id: top
      anchors.fill: parent
    }
    Rectangle {
      visible: root.lamp
      x: parent.width - 17
      y: 10
      width: 7
      height: 7
      radius: 3.5
      color: root.lit ? root.lampColor : "#14161a"
      Behavior on color {
        ColorAnimation {
          duration: Style.ms(120)
        }
      }
    }
    NIcon {
      anchors.centerIn: parent
      icon: root.icon
      pointSize: root.iconSize
      awake: plate.hovering
      color: root.ink
    }
  }
}
