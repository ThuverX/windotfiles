import QtQuick
import waku

// Runs nothing: it gives the answer the shell's scripts would give.
QtObject {
  id: root
  property var command: []
  property bool running: false
  property QtObject stdout: null
  property bool stdinEnabled: false
  signal exited(int exitCode, int exitStatus)
  onRunningChanged: start()
  Component.onCompleted: start()
  // Only the search for files is told something
  function write(text) {
    const words = text.trim();
    Desk.log("index " + words);
    const list = Desk.indexed.filter(name => words.toLowerCase().split(" ").every(word => name.toLowerCase().includes(word)));
    Desk.later(300, () => stdout.read(JSON.stringify({ words: words, list: list.map(name => ({ name: name, path: "C:/Papers/" + name, folder: false })) })));
  }
  function start() {
    if (stdinEnabled)
      return;
    // The helper stays and talks when something happens
    if (running && command[1] === "attend") {
      Desk.helper = stdout;
      Desk.helping = root;
    } else if (running)
      Qt.callLater(finish);
  }
  function finish() {
    if (command[1] === "attend") {
      Desk.helper = stdout;
      return;
    }
    stdout.text = answer(command.join(" "));
    stdout.streamFinished();
    running = false;
  }
  function answer(line) {
    if (line.includes("AccentPalette"))
      return "    AccentPalette    REG_BINARY    99EBFF004CC2FF000091F8000078D4000067C000003E9200001A6800F7630C00\n";
    if (line.includes("engine.ps1")) {
      if (line.includes("-Open"))
        Desk.log("engine " + line.slice(line.indexOf("-Open")));
      return JSON.stringify(Desk.engine);
    }
    if (line.includes("-Autostart"))
      return line.endsWith("off") ? "off" : "on";
    if (line.includes("app-identity.ps1"))
      return JSON.stringify({ id: "path:C:/Apps/" + line.split(" ").pop() + ".exe", shortcut: "C:/Start/" + line.split(" ").pop() + ".lnk" });
    if (line.includes("folders.ps1"))
      return JSON.stringify({ folders: { Desktop: "D:/Desk", Downloads: "D:/Downloads", Documents: "C:/Users/You/Documents", Pictures: "D:/Pictures", Videos: "E:/Videos", Music: "C:/Users/You/Music" }, missing: ["E:/Videos"] });
    if (line.includes("recent.ps1"))
      return JSON.stringify(Desk.recentFiles());
    return "";
  }
}
