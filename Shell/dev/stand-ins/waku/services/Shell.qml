pragma Singleton
import QtQuick
import waku

QtObject {
  function open(target) {
    Desk.log("open " + target);
  }
}
