pragma ComponentBehavior: Bound
import QtQuick 6.10
import waku
import qs.Commons

// The strip under a floating bar. The bottom edge of the screen is the easiest place to hit, so a
// click there counts for the button above it.
PanelWindow {
  id: root
  property Item strip: null              // what the buttons are in
  property real offset: 0                // where that starts on the screen

  anchors.left: true
  anchors.right: true
  anchors.bottom: true
  implicitHeight: Math.max(1, Style.inset)
  exclusionMode: ExclusionMode.Ignore
  keyboardFocus: WlrKeyboardFocus.None
  color: "#01000000"                     // a window with nothing in it lets clicks through

  function pressAt(at: real): void {
    const x = Math.min(at, strip.width - 1);         // the very corner counts as the end of the bar
    function find(item: var): var {
      for (let i = item.children.length - 1; i >= 0; --i) {
        const child = item.children[i];
        if (!child.visible || child.width <= 0)
          continue;
        const left = child.mapToItem(root.strip, 0, 0).x;
        if (x < left || x >= left + child.width)
          continue;
        if (child.pressable === true)
          return child;
        const deeper = find(child);
        if (deeper)
          return deeper;
      }
      return null;
    }
    const hit = find(root.strip);
    if (hit)
      hit.press();
    else
      Panels.closeAll();
  }

  MouseArea {
    anchors.fill: parent
    onClicked: mouse => root.pressAt(mouse.x - root.offset)
  }
}
