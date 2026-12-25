pragma Singleton
import QtQuick
import waku

QtObject {
  id: r
  property int count: items.length
  property bool unread: true
  property var items: [
    {
      id: 1,
      app: "Discord",
      title: "New message",
      body: "are we still on for tonight?",
      time: "14:20"
    },
    {
      id: 2,
      app: "Windows Update",
      title: "Restart required",
      body: "Updates are ready to install",
      time: "13:05"
    }
  ]
  function clear() {
    items = [];
  }
  function dismiss(i) {
    items = items.filter(x => x.id !== i);
  }
  function activate(i) {
    Desk.log("NOTE" + " " + i);
  }
  function refresh() {
  }
}
