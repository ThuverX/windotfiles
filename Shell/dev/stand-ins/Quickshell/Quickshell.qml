pragma Singleton
import QtQuick
import waku

QtObject {
  property string clipboardText: ""
  function env(name) {
    return ({
              LOCALAPPDATA: "C:/Users/You/AppData/Local",
              SystemRoot: "C:/Windows",
              USERPROFILE: "C:/Users/You",
              COMPUTERNAME: "DESK"
            })[name] ?? "";
  }
  function execDetached(command) {
    Desk.log("run " + command.join(" "));
  }
  // Apps in the stand-in are called "app:<number>"; their pictures have that number.
  function iconPath(icon, check) {
    return icon.startsWith("app:") ? Qt.resolvedUrl("../../pictures/" + icon.slice(4) + ".png") : "";
  }
  function shellPath(path) {
    return path;
  }
}
