import QtQuick 6.10
import qs.Commons
import qs.Data

// The right-click menus of the taskbar and the Start button.
QtObject {
  id: root
  property var screen: null

  function taskbar(): var {
    return [
      { text: "Change look", icon: "palette", action: () => Panels.toggle("looks", root.screen) },
      { text: "Change wallpaper", icon: "picture", action: () => Walls.show(root.screen) },
      { separator: true },
      { text: "Task Manager", icon: "task-manager", action: () => Starter.open("taskmgr.exe") },
      { text: "Taskbar settings", icon: "settings", action: () => {
        Panels.page = "taskbar";
        Panels.toggle("settings", root.screen);
      } }
    ];
  }
  // The Win+X menu
  function start(): var {
    const go = target => () => Starter.open(target);
    return [
      { text: "Installed apps", action: go("ms-settings:appsfeatures") },
      { text: "Power Options", action: go("ms-settings:powersleep") },
      { text: "Event Viewer", action: go("eventvwr.msc") },
      { text: "System", action: go("ms-settings:about") },
      { text: "Device Manager", action: go("devmgmt.msc") },
      { text: "Network Connections", action: go("ms-settings:network") },
      { text: "Disk Management", action: go("diskmgmt.msc") },
      { text: "Computer Management", action: go("compmgmt.msc") },
      { text: "Terminal", action: go("wt.exe") },
      { separator: true },
      { text: "Task Manager", action: go("taskmgr.exe") },
      { text: "Settings", action: go("ms-settings:") },
      { text: "File Explorer", action: () => Controls.openFolder("%USERPROFILE%") },
      { text: "Search", action: () => Panels.toggle("start", root.screen) },
      { text: "Run", action: () => Controls.runDialog() }
    ];
  }
}
