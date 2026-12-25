import Quickshell
import Quickshell.Io

// Windows' own dialog for choosing a folder, or a picture. `ask()` opens it; `chosen` tells what it became.
Process {
  id: root
  property bool picture: false
  signal chosen(string path)
  function ask(): void {
    running = true;
  }
  command: ["powershell.exe", "-NoProfile", "-STA", "-WindowStyle", "Hidden", "-ExecutionPolicy", "Bypass", "-File", Quickshell.shellPath("tools/choose-folder.ps1")].concat(picture ? ["-Picture"] : [])
  stdout: StdioCollector {
    onStreamFinished: if (text.trim() !== "")
      root.chosen(text.trim())
  }
}
