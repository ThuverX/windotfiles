pragma Singleton
import QtQuick 6.10

// Short messages of the shell itself, one at a time: { id, icon, title, text, urgent, action }. Flyouts/NoticeWindow
// shows them. Messages of apps are Windows' business.
QtObject {
  id: root
  property var waiting: []
  readonly property var now: waiting[0] ?? null

  function show(notice: var): void {
    waiting = waiting.filter(other => other.id !== notice.id).concat([notice]);
  }
  function drop(id: string): void {
    if (waiting.some(notice => notice.id === id))
      waiting = waiting.filter(notice => notice.id !== id);
  }
}
