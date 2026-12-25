import QtQuick 6.10
import qs.Commons
import qs.Data
import qs.Start

// Axis: Deck with a cross inside. The words above the apps are groups that slide past one spot, and
// typing turns the whole menu into a cross: see CrossSearch.
DeckBase {
  id: root
  room: 14
  query: field.text
  onQueryChanged: cross.reset()
  onReset: {
    field.reset();
    apps.reset();
  }
  // StartBase's `move` goes through all results; here they are divided into kinds.
  function move(step: int): void {
    cross.pick(cross.row + step);
  }

  readonly property var shortNames: ({ "Developer Tools": "code", Creativity: "create", Entertainment: "play", Productivity: "work", "Utilities & Tools": "tools" })
  readonly property var groups: [{ text: "pinned", apps: Pins.apps, pins: true }, { text: "all" }].concat(
    Apps.categories.map(c => ({ text: (shortNames[c.label] ?? c.label).toLowerCase(), apps: c.apps })))

  // 0 is the deck, 1 is the cross; the two slide past each other
  property real deep: searching ? 1 : 0
  readonly property int slip: 70
  Behavior on deep {
    enabled: root.shown
    NumberAnimation {
      duration: Style.ms(220)
      easing.type: Easing.BezierSpline
      easing.bezierCurve: Style.decelerate
    }
  }

  // A little of Cross's evening light
  Rectangle {
    anchors.fill: parent
    radius: Style.overlay
    gradient: Gradient {
      GradientStop {
        position: 0.3
        color: Color.backing("#00182448")
      }
      GradientStop {
        position: 1
        color: Color.backing("#50223a86")
      }
    }
  }
  CrossSearch {
    id: cross
    start: root
    visible: root.deep > 0
    enabled: root.searching
    x: (1 - root.deep) * root.slip
    width: parent.width
    height: parent.height - 64
    opacity: root.deep
  }

  StartField {
    id: field
    start: root
    x: 14
    y: 14
    width: root.leftWidth - 28
    placeholder: "type to search"
    onArrow: (dx, dy) => apps.walk(dx, dy)
    onEnter: apps.openChosen()
    onTab: step => root.searching ? cross.nextAction(step) : apps.nextPage(step)
    sideways: step => cross.across(step)
    accept: () => cross.go()
  }
  DeckAccount {
    start: root
    x: 14
    y: parent.height - 56
    width: root.leftWidth - 28
  }

  Item {
    visible: root.deep < 1
    enabled: !root.searching
    x: -root.deep * root.slip
    width: parent.width
    height: parent.height
    opacity: 1 - root.deep
    DeckApps {
      id: apps
      start: root
      groups: root.groups
      slides: true
      y: 66
      width: root.leftWidth
      height: parent.height - y - 64
    }
    Column {
      x: root.leftWidth + 4
      y: 20
      spacing: root.gutter
      DeckMusic {
        start: root
      }
      DeckSwitches {
        start: root
      }
      DeckLevels {
        start: root
      }
      DeckFolders {
        start: root
      }
      DeckRecent {
        start: root
        room: root.panelHeight - 20 - parent.y - y
        topPadding: 4
      }
    }
  }
}
