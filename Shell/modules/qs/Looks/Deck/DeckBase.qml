import QtQuick 6.10
import qs.Commons
import qs.Start

// What Deck, Axis and Console share: the sizes, and where the menu stands. Apps are on the left, in
// `leftWidth`; the controls of the whole PC are on the right, on a grid of four `unit`s.
StartBase {
  readonly property int unit: 116
  readonly property int gutter: 8
  readonly property int leftWidth: 416
  readonly property int rightWidth: 4 * unit + 3 * gutter
  property int tallest: 720
  property string hint: ""               // what you point at, for a look that has a display
  panelWidth: leftWidth + rightWidth + 44
  panelHeight: Math.min(tallest, (screen ? screen.height : 1080) - Style.above - 12)
  anchors.left: !Look.centered
  margins.left: Look.centered ? 0 : 10
}
