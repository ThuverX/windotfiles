pragma Singleton
import QtQuick

QtObject {
  id: root
  readonly property string folder: String(Qt.resolvedUrl("../../../pictures/walls/")).replace("file://", "")
  property bool available: true
  property bool setLockScreen: false
  property string imagePath: ""
  property string current: folder + "Blue_dunes.jpg"
  property var files: []
  function configure(path, hotkey, hotkeyScreen, seconds) {
    imagePath = path;
  }
  function refresh() {
    files = ["Blue_dunes", "Evening_ridge", "Northern_lights", "Paper_waves", "Under_the_leaves"].map(name => {
      const path = folder + name + ".jpg";
      return {
        path: path,
        name: name + ".jpg",
        current: path === current
      };
    });
  }
  function setWallpaper(path) {
    current = path;
    refresh();
  }
  function random() {
    setWallpaper(files[Math.floor(Math.random() * files.length)].path);
  }
}
