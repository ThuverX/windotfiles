import QtQuick 6.10
import qs.Data

// Gets waku to show what Data/TaskPins.qml put in its file. waku reads that file only when it pins or
// unpins a window, so this has it pin one and take that back. With no window to do it with, the new
// pins stay in `waiting` and the taskbar draws them itself.
QtObject {
  id: root
  property bool on: true                 // one taskbar does this for all
  required property var source           // the TaskbarModel
  required property var rows             // a function that gives its rows
  property var waiting: []               // ids that are in the file and not in waku yet
  property string borrowed: ""           // the window that is pinned for a moment
  property int tries: 0

  function settle(): void {
    if (on)
      soon.restart();
  }
  function unpin(id: string): void {
    const row = rows().find(r => r.uniqueId === id && r.pinned);
    if (row)
      source.togglePin(row.index);
    else
      TaskPins.remove(id);
  }

  function look(): void {
    const list = rows();
    if (borrowed !== "") {
      const row = list.find(r => r.uniqueId === borrowed && r.pinned);
      if (row) {
        borrowed = "";
        source.togglePin(row.index);
      } else if (++tries > 20) {
        borrowed = "";
      }
      settle();
      return;
    }
    const free = list.filter(r => r.running && !r.pinned && r.uniqueId);
    waiting = TaskPins.order.filter(id => TaskPins.pins[id]?.entry && !list.some(r => r.uniqueId === id && r.pinned));
    if (waiting.length === 0 || free.length === 0)
      return;
    const own = free.find(r => waiting.includes(r.uniqueId));
    if (!own) {
      borrowed = free[0].uniqueId;
      tries = 0;
    }
    source.togglePin((own ?? free[0]).index);
    settle();
  }

  property Timer soon: Timer {
    interval: 120
    onTriggered: root.look()
  }
  property Connections pins: Connections {
    target: TaskPins
    function onChanged(): void {
      root.settle();
    }
    function onUnpinAsked(id: string): void {
      if (root.on)
        root.unpin(id);
    }
  }
  property Connections windows: Connections {
    target: root.source
    function onCountChanged(): void {
      root.settle();
    }
  }
}
