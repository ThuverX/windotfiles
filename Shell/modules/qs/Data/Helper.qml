pragma Singleton
import QtQuick 6.10
import Quickshell
import Quickshell.Io
import qs.Commons

// tools/helper, the small program for what waku cannot do: the Windows key, showing the desktop,
// ending a program, starting again after a crash, and a taskbar without a border. start.ps1 builds it. Without it only
// those things are missing.
QtObject {
  id: root
  readonly property string program: Quickshell.env("LOCALAPPDATA") + "\\waku\\win11-helper.exe"
  readonly property bool trial: Quickshell.env("WIN11_TRIAL") === "1"
  property string waku: ""               // its version
  property string language: ""           // of the keyboard, "" when there is only one
  property string languageName: ""
  signal startPressed
  signal appPressed(int number)

  // ---- the Windows key
  readonly property bool withKeys: Settings.winKey && !trial
  onWithKeysChanged: {
    attendant.running = false;
    Qt.callLater(() => attendant.running = true);
  }
  property Process attendant: Process {
    command: [root.program, "attend"].concat(root.withKeys ? ["keys"] : [])
    running: true
    stdout: SplitParser {
      onRead: line => {
        const words = line.trim().split(" ");
        if (words[0] === "start")
          root.startPressed();
        else if (words[0] === "app")
          root.appPressed(Number(words[1]));
        else if (words[0] === "waku")
          root.waku = words[1] ?? "";
        else if (words[0] === "language") {
          root.language = words[1] ?? "";
          root.languageName = words.slice(2).join(" ");
        }
      }
    }
  }

  // The Windows key together with another: D, Tab, R or Space
  function press(key: string): void {
    Quickshell.execDetached([program, "press", key]);
  }
  function endTask(hwnd: var): void {
    Quickshell.execDetached([program, "end", String(hwnd)]);
  }

  // ---- starting with Windows, which Windows itself remembers
  property bool autostart: false
  function askAutostart(): void {
    run("status");
  }
  function setAutostart(on: bool): void {
    autostart = on;
    run(on ? "on" : "off");
  }
  function run(what: string): void {
    starter.running = false;
    starter.command = ["powershell.exe", "-NoProfile", "-NonInteractive", "-ExecutionPolicy", "Bypass", "-File", Quickshell.shellPath("start.ps1"), "-Autostart", what];
    starter.running = true;
  }
  property Process starter: Process {
    stdout: StdioCollector {
      onStreamFinished: root.autostart = text.trim().endsWith("on")
    }
  }
}
