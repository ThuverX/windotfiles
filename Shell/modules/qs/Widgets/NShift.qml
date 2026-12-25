import QtQuick 6.10
import qs.Commons

// Moves an item along with an NSorter: `transform: NShift { sorter: …; place: … }`
Translate {
  id: root
  property NSorter sorter: null
  property int place: -1
  readonly property point at: sorter ? sorter.shift(place) : Qt.point(0, 0)
  readonly property bool glides: sorter !== null && sorter.moves && sorter.from !== place
  x: at.x
  y: at.y
  Behavior on x {
    enabled: root.glides
    NumberAnimation {
      duration: Style.ms(180)
      easing.type: Easing.OutCubic
    }
  }
  Behavior on y {
    enabled: root.glides
    NumberAnimation {
      duration: Style.ms(180)
      easing.type: Easing.OutCubic
    }
  }
}
