pragma Singleton
import QtQuick 6.10
import Quickshell
import Quickshell.Io
import qs.Commons

// tools/helper, the small program for what waku cannot do: the Windows key and the volume keys, who uses the
// microphone, showing the desktop, ending a program, starting again after a crash, and a taskbar without a border. start.ps1 builds it. Without it only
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
  signal volumePressed(int step)         // 1 up, -1 down, 0 mute
  signal brightnessPressed
  property var usesMic: []               // names of the apps that do now
  property var usesCamera: []

  // ---- the Windows key and the volume keys
  readonly property bool withKeys: Settings.winKey && !trial
  readonly property bool withLevels: Settings.levelPopup && !trial
  readonly property var wishes: ["attend"].concat(withKeys ? ["keys"] : [], withLevels ? ["levels"] : [])
  onWishesChanged: {
    attendant.running = false;
    usesMic = usesCamera = [];
    Qt.callLater(() => attendant.running = true);
  }
  // Should it stop by itself, it comes back, but not over and over when it cannot stay up
  property double _since: Date.now()
  property Timer _again: Timer {
    interval: 1500
    onTriggered: {
      root._since = Date.now();
      root.attendant.running = true;
    }
  }
  property Process attendant: Process {
    command: [root.program].concat(root.wishes)
    running: true
    onExited: {
      root.usesMic = root.usesCamera = [];
      if (Date.now() - root._since > 10000)
        root._again.restart();
    }
    stdout: SplitParser {
      onRead: line => {
        const words = line.trim().split(" ");
        if (words[0] === "start")
          root.startPressed();
        else if (words[0] === "app")
          root.appPressed(Number(words[1]));
        else if (words[0] === "volume")
          root.volumePressed(Number(words[1]));
        else if (words[0] === "brightness")
          root.brightnessPressed();
        else if (words[0] === "using") {
          const apps = words.slice(2).join(" ").split("|").filter(name => name !== "");
          if (words[1] === "microphone")
            root.usesMic = apps;
          else
            root.usesCamera = apps;
        } else if (words[0] === "waku")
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
