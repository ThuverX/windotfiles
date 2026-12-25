pragma ComponentBehavior: Bound
import QtQuick 6.10
import qs.Commons

// Pick a look from pictures. It changes at once and stays open, so you can try a few.
Flyout {
  id: root
  readonly property int cardWidth: 220
  key: "looks"
  panelWidth: 5 * cardWidth + 24
  panelHeight: grid.height + 24
  Grid {
    id: grid
    x: 12
    y: 12
    columns: 5
    Repeater {
      model: Look.all
      LookCard {
        required property var modelData
        width: root.cardWidth
        look: modelData
      }
    }
  }
}
