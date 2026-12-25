pragma Singleton
import QtQuick 6.10
import Quickshell
import Quickshell.Io
import qs.Commons

// The files Windows lists as recent, for "Recommended". Read from the Recent folder by
// tools\recent.ps1; nothing is written.
QtObject {
  id: root
  property var found: []
  readonly property var files: Settings.recommended ? found : []
  property double readAt: 0

  function refresh(): void {
    if (reader.running || Date.now() - readAt < 20000)
      return;
    readAt = Date.now();
    reader.running = true;
  }
  // Once a panel has come in: starting PowerShell takes just the moment that its animation needs.
  function refreshSoon(): void {
    soon.restart();
  }
  property Timer soon: Timer {
    interval: 900
    onTriggered: root.refresh()
  }
  // The files Windows would open with this program
  function openedWith(exe: var): var {
    const name = String(exe ?? "").toLowerCase();
    return name === "" ? [] : files.filter(f => f.app === name);
  }
  // Today's files, with their place in the day from 0 to 1
  readonly property var today: files.filter(f => new Date(f.time * 1000).toDateString() === new Date().toDateString()).map(f => {
    const d = new Date(f.time * 1000);
    return { name: f.name, path: f.path, at: (d.getHours() * 60 + d.getMinutes()) / 1440 };
  })
  Component.onCompleted: soon.start()
  function icon(name: string): string {
    const ext = name.split(".").pop().toLowerCase();
    if (["png", "jpg", "jpeg", "gif", "webp", "bmp", "psd", "svg", "tga", "dds"].includes(ext))
      return "picture";
    if (["mp4", "mkv", "mov", "avi", "webm"].includes(ext))
      return "video";
    if (["mp3", "wav", "flac", "ogg", "m4a"].includes(ext))
      return "music";
    return "document";
  }
  function ago(epoch: real): string {
    const minutes = Math.floor((Date.now() / 1000 - epoch) / 60);
    if (minutes < 1)
      return "Just now";
    if (minutes < 60)
      return minutes + "m ago";
    if (minutes < 1440)
      return Math.floor(minutes / 60) + "h ago";
    if (minutes < 2880)
      return "Yesterday";
    return new Date(epoch * 1000).toLocaleDateString(Qt.locale(), "d MMM");
  }

  property Process reader: Process {
    command: ["powershell.exe", "-NoProfile", "-NonInteractive", "-ExecutionPolicy", "Bypass", "-File", Quickshell.shellPath("tools/recent.ps1")]
    stdout: StdioCollector {
      onStreamFinished: {
        try {
          root.found = text.trim() === "" ? [] : JSON.parse(text);
        } catch (e) {
          console.warn("win11: could not read recent files:", e);
        }
      }
    }
  }
}
