import QtQuick 6.10
import Quickshell.Io
import "Merge.js" as Merge

// Values kept in a JSON file. The file may change under us, because it can be in your dotfiles: what comes in is
// taken over at once, and goes together with what you changed here in the meantime.
QtObject {
  id: root
  required property string path
  property string before: ""             // where the file was in an older version of the shell
  property var values: ({})
  property bool fresh: true              // there was no file yet
  readonly property alias waiting: later.running

  property var _base: ({})               // the values that are in the file
  property string _text: ""              // and the file itself

  // Reads the file at once. Call it before anything needs the values.
  function load(): void {
    take(file.text());
    if (fresh && before !== "" && old.text().trim() !== "") {
      take(old.text());
      later.restart();
    }
  }
  function put(next: var): void {
    later.restart();
    values = next;
  }
  function take(text: string): void {
    if (text.trim() === "" || text === _text)
      return;
    const read = Merge.read(text);
    if (!read) {
      console.warn("win11: " + path + " cannot be read, so it does not count. It is kept with .broken after its name.");
      broken.setText(text);
      return;
    }
    fresh = false;
    const next = later.running ? Merge.merge(_base, values, read.values) : read.values;
    _base = read.values;
    _text = text;
    if (!Merge.same(next, values))
      values = next;
    if (read.conflict)
      later.restart();                   // so that the file is whole again
  }
  function write(): void {
    later.stop();
    _base = values;
    _text = Merge.write(values);
    fresh = false;
    file.setText(_text);
  }

  // A slider changes a value many times a second; the disk only needs the last one.
  property Timer _later: Timer {
    id: later
    interval: 250
    onTriggered: root.write()
  }
  property FileView _file: FileView {
    id: file
    path: root.path
    printErrors: false
    watchChanges: true
    // Read before anything is drawn, so nothing starts in a look you left, and nothing can be saved over values
    // that were not read yet.
    blockLoading: true
    onFileChanged: reload()
    onLoaded: root.take(text())
  }
  property FileView _old: FileView {
    id: old
    path: root.before
    printErrors: false
    preload: false
    blockLoading: true
  }
  property FileView _broken: FileView {
    id: broken
    path: root.path + ".broken"
    printErrors: false
    preload: false
  }
  // The last change, when the shell stops right after it
  Component.onDestruction: if (later.running) {
    file.blockWrites = true;
    write();
  }
}
