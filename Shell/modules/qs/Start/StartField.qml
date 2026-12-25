import QtQuick 6.10
import QtQuick.Controls.Basic
import qs.Commons
import qs.Widgets

// The search line of the new looks. It always has the cursor, so you can just type.
Item {
  id: root
  property var start: null
  property alias text: line.text
  property alias placeholder: line.placeholderText
  property alias input: line
  property string family: Look.now.text
  property real pointSize: Style.fontSizeL
  property bool icon: true
  property color ink: Color.text
  // A look can use the arrow keys for something else while nothing is typed.
  signal arrow(int dx, int dy)
  signal enter
  signal tab(int step)                   // Tab is 1, Shift+Tab is -1; with or without text
  // While something is typed: `sideways(step)` may use Left and Right (it says whether it did), and
  // `accept` may replace what Enter does.
  property var sideways: null
  property var accept: null
  implicitHeight: 44

  function reset(): void {
    text = "";
    line.forceActiveFocus();
  }
  NIcon {
    x: 14
    height: parent.height
    icon: root.icon ? "search" : ""
    pointSize: root.pointSize
    color: Color.textSecondary
  }
  TextField {
    id: line
    anchors.fill: parent
    leftPadding: root.icon ? 44 : 0
    rightPadding: 40
    topPadding: 0
    bottomPadding: 0
    verticalAlignment: TextInput.AlignVCenter
    background: null
    color: root.ink
    placeholderTextColor: Color.textTertiary
    selectionColor: Color.accent
    selectedTextColor: Color.accentText
    selectByMouse: true
    font.family: root.family
    font.pointSize: root.pointSize * Settings.textScale
    onAccepted: if (root.start.searching)
      root.accept ? root.accept() : root.start.launch(root.start.chosen);
    else
      root.enter()
    Keys.onPressed: event => {
      event.accepted = (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) && (event.modifiers & Qt.ControlModifier) !== 0;
      if (event.accepted)
        root.start.searchWeb();
    }
    Keys.onTabPressed: root.tab(1)
    Keys.onBacktabPressed: root.tab(-1)
    Keys.onDownPressed: root.start.searching ? root.start.move(1) : root.arrow(0, 1)
    Keys.onUpPressed: root.start.searching ? root.start.move(-1) : root.arrow(0, -1)
    Keys.onLeftPressed: event => {
      event.accepted = line.text === "";
      if (event.accepted)
        root.arrow(-1, 0);
      else if (root.sideways)
        event.accepted = root.sideways(-1);
    }
    Keys.onRightPressed: event => {
      event.accepted = line.text === "";
      if (event.accepted)
        root.arrow(1, 0);
      else if (root.sideways && line.cursorPosition === line.length)
        event.accepted = root.sideways(1);
    }
  }
  NIconButton {
    anchors.right: parent.right
    anchors.rightMargin: 8
    anchors.verticalCenter: parent.verticalCenter
    baseSize: 28
    iconSize: 7.5
    icon: "close"
    visible: line.text !== ""
    onClicked: line.clear()
  }
}
