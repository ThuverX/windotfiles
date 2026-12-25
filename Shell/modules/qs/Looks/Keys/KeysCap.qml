import QtQuick 6.10
import qs.Commons
import qs.Widgets

// One of Keys' keys: it goes down in its well, and can have a lamp, an icon and a word.
Item {
  id: root
  property color cap: "#3b3935"
  property color ink: "#f1ede4"
  property string icon: ""
  property string text: ""
  property string tip: text
  property bool lamp: false
  property bool lit: false
  property color lampColor: "#7bd88f"
  property alias hovering: plate.hovering
  property alias sorter: plate.sorter
  property alias place: plate.place
  z: plate.held ? 1 : 0
  transform: NShift {
    sorter: root.sorter
    place: root.place
  }
  default property alias face: top.data
  signal hint(string text)               // for the display
  signal clicked(var mouse)
  signal rightClicked(var mouse)
  Rectangle {
    anchors.fill: parent
    anchors.margins: -1
    anchors.topMargin: 2
    anchors.bottomMargin: -2
    radius: 7
    color: "#12110f"
  }
  NPlate {
    id: plate
    width: parent.width
    height: parent.height
    y: pressed ? 2 : 0
    radius: 6
    colorIdle: root.cap
    colorHover: Qt.lighter(root.cap, 1.16)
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
      color: "#30ffffff"
    }
    Item {
      id: top
      anchors.fill: parent
    }
    Rectangle {
      visible: root.lamp
      x: parent.width - 13
      y: 7
      width: 6
      height: 6
      radius: 3
      color: root.lit ? root.lampColor : "#1c1b19"
    }
    NIcon {
      x: root.text === "" ? (parent.width - width) / 2 : 12
      height: parent.height
      icon: root.icon
      awake: plate.hovering
      color: root.ink
    }
    NText {
      x: root.icon === "" ? (parent.width - width) / 2 : 38
      height: parent.height
      text: root.text
      pointSize: Style.fontSizeS
      font.weight: 700
      color: root.ink
    }
  }
}
