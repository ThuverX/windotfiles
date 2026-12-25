pragma Singleton
import QtQuick 6.10
import Quickshell
import Quickshell.Io
import qs.Commons

// Finds files by name in the index of Windows, through tools/find-files.ps1. That stays for a minute after the last
// question, because PowerShell takes long to start.
QtObject {
  id: root
  property var found: ({ words: "", list: [] })       // the last answer: [{ name, path, folder }]
  property string _wanted: ""

  function ask(text: string): void {
    const words = text.trim();
    _wait.stop();
    _wanted = Settings.findFiles && words.length > 2 ? words : "";
    if (_wanted === "") {
      found = { words: "", list: [] };
      return;
    }
    finder.running = true;
    _idle.restart();
    _wait.restart();
  }
  // What is known for these words
  function named(text: string): var {
    return Settings.findFiles && found.words !== "" && found.words === text.trim() ? found.list : [];
  }
  property Timer _wait: Timer {
    interval: 160
    onTriggered: if (root._wanted !== "")
      finder.write(root._wanted.replace(/[\r\n]+/g, " ") + "\n")
  }
  property Timer _idle: Timer {
    interval: 60000
    onTriggered: finder.running = false
  }
  property Process _finder: Process {
    id: finder
    command: ["powershell.exe", "-NoProfile", "-NonInteractive", "-ExecutionPolicy", "Bypass", "-File", Quickshell.shellPath("tools/find-files.ps1")]
    stdinEnabled: true
    stdout: SplitParser {
      onRead: line => {
        try {
          const said = JSON.parse(line);
          if (said.words === root._wanted)
            root.found = said;
        } catch (e) {
          console.warn("win11: could not read what the index found:", line.slice(0, 200));
        }
      }
    }
  }
}
