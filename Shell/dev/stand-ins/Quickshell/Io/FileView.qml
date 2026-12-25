import QtQuick
import waku

// A file that only exists in Desk.files, by its name; the shell's own in the folder of waku start with "waku/".
QtObject {
  id: root
  property string path: ""
  property bool printErrors: true
  property bool watchChanges: false
  property bool blockLoading: false
  property bool blockWrites: false
  property bool preload: true
  readonly property string name: (/waku\/win11_[^\/]*$/.exec(path) ?? /[^\/\\]*$/.exec(path))[0]
  signal loaded
  signal loadFailed
  signal fileChanged
  function text() {
    return Desk.files[name] ?? "";
  }
  function setText(text) {
    Desk.files[name] = text;
  }
  function reload() {
    text() === "" ? loadFailed() : loaded();
  }
  property Connections desk: Connections {
    target: root.watchChanges ? Desk : null
    function onFilesChanged() {
      root.fileChanged();
    }
  }
  Component.onCompleted: Qt.callLater(() => text() === "" ? loadFailed() : loaded())
}
