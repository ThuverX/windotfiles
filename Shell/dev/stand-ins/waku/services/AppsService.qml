pragma Singleton
import QtQuick
import waku

QtObject {
  id: r
  property int count: 38
  property bool ready: true
  property var list: []
  property QtObject applications: QtObject {
    property var values: r.list
  }
  Component.onCompleted: {
    const n = ["Visual Studio Code", "Arke", "Photoshop", "Blender", "Discord", "Spotify", "Steam", "Firefox",
               "Windows Terminal", "After Effects", "Obsidian", "ShareX", "Task Manager", "Settings",
               "Minecraft Launcher", "Unity Hub", "Ghidra", "Dolphin", "WhatsApp", "Telegram", "VLC media player",
               "Calculator", "Notepad", "Git Bash", "7-Zip File Manager", "OBS Studio", "Python 3.13", "File Explorer",
               "Photos", "Paint", "Outlook", "Word", "Excel", "RenderDoc", "Snipping Tool", "Xbox", "Phone Link",
               "Audacity"];
    list = n.map((x, i) => ({
      id: "a" + i,
      name: x,
      icon: "app:" + i,
      noDisplay: false,
      executeNew: () => Desk.log("new " + x)
    }));
  }
  function byId(id) {
    return list.find(e => e.id === id) || null;
  }
  function heuristicLookup(n) {
    return list.find(e => e.name.toLowerCase().includes(String(n).toLowerCase())) || null;
  }
  function search(q, l) {
    const t = q.toLowerCase();
    return list.filter(e => e.name.toLowerCase().includes(t)).slice(0, l || 99);
  }
  function launch(id) {
    Desk.front = "";
    Desk.focusTask(byId(id).name);
    return true;
  }
  function launchAsAdmin(id) {
    Desk.log("ADMIN" + " " + id);
    return true;
  }
  function openLocation(id) {
    Desk.log("LOCATION" + " " + id);
    return true;
  }
}
