import QtQuick 6.10
import qs.Data
import qs.Start

// Console: Deck, with hardware wherever your hand does something. What you read stays flat; what you
// operate is a key or a fader; and search is the display across the top, which also tells you what
// you are pointing at.
DeckBase {
  id: root
  readonly property int under: 116       // where things start, below the display
  tallest: 760
  query: display.field.text
  onReset: {
    display.field.reset();
    apps.reset();
    hint = "";
  }

  ConsoleDisplay {
    id: display
    start: root
    x: 14
    y: 14
    width: parent.width - 28
    field.onArrow: (dx, dy) => apps.walk(dx, dy)
    field.onEnter: apps.openChosen()
    field.onTab: step => apps.nextPage(step)
  }

  Item {
    width: root.leftWidth
    height: parent.height
    DeckApps {
      id: apps
      visible: !root.searching
      start: root
      groups: [{ text: "pinned", apps: Pins.apps, pins: true }, { text: "all" }]
      y: root.under + 4
      width: parent.width
      height: parent.height - y - 64
    }
    Hits {
      visible: root.searching
      start: root
      x: 14
      y: root.under + 4
      width: parent.width - 28
    }
    DeckAccount {
      start: root
      keycaps: true
      x: 14
      y: parent.height - 56
      width: parent.width - 28
    }
  }

  Column {
    x: root.leftWidth + 4
    y: root.under
    spacing: root.gutter
    DeckMusic {
      start: root
      keycaps: true
    }
    ConsoleSwitches {
      start: root
    }
    ConsoleVolume {
      start: root
    }
    DeckFolders {
      start: root
    }
    DeckRecent {
      start: root
      room: root.panelHeight - 14 - parent.y - y
      topPadding: 2
    }
  }
}
