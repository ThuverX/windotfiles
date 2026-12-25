import QtQuick 6.10
import qs.Data
import qs.Start

// Deck: apps on the left, the controls of the whole PC on the right, set in type rather than boxes.
DeckBase {
  id: root
  query: field.text
  onReset: {
    field.reset();
    apps.reset();
  }

  Item {
    width: root.leftWidth
    height: parent.height
    StartField {
      id: field
      start: root
      x: 14
      y: 14
      width: parent.width - 28
      placeholder: "type to search"
      onArrow: (dx, dy) => apps.walk(dx, dy)
      onEnter: apps.openChosen()
      onTab: step => apps.nextPage(step)
    }
    DeckApps {
      id: apps
      visible: !root.searching
      start: root
      groups: [{ text: "pinned", apps: Pins.apps, pins: true }, { text: "all" }]
      y: 66
      width: parent.width
      height: parent.height - y - 64
    }
    Hits {
      visible: root.searching
      start: root
      x: 14
      y: 72
      width: parent.width - 28
    }
    DeckAccount {
      start: root
      x: 14
      y: parent.height - 56
      width: parent.width - 28
    }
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
