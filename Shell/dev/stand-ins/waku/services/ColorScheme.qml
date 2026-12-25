pragma Singleton
import QtQuick

// Gives every picture a colour by its name, where waku looks at the picture itself
QtObject {
  id: root
  signal fromImageFinished(string path, var scheme)
  signal fromImageFailed(string path, string error)
  function fromImage(path, variant, dark) {
    const hue = Array.from(path).reduce((sum, letter) => sum + letter.charCodeAt(0), 0) % 360 / 360;
    Qt.callLater(() => fromImageFinished(path, { valid: true, colors: { primary: Qt.hsla(hue, 0.8, 0.76, 1) } }));
  }
}
