pragma Singleton
import QtQuick
import waku

QtObject {
  id: r
  property bool available: true
  property var icons: null
  function setFilter(a, b) {
  }
  function click(i, b) {
    Desk.log("TRAY" + " " + i, b);
  }
  function doubleClick(i) {
  }
}
