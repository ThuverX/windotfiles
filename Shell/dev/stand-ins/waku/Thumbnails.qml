pragma Singleton
import QtQuick

QtObject {
  function url(p, w) {
    return "file://" + p;
  }
}
