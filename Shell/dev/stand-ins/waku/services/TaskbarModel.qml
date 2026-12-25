import QtQuick
import waku

ListModel {
  id: r
  property var service
  property var window
  property bool grouping
  property bool showOnlyVisible
  property bool monitorExclusive
  dynamicRoles: true
  Component.onCompleted: {
    const a = [[27, 1, 0], [7, 3, 0], [0, 1, 1], [4, 1, 0], [5, 1, 0], [2, 0, 0], [3, 0, 0]];
    for (const [i, n, act] of a) {
      const base = {
        title: ({
                  0: "Photoshop",
                  7: "Firefox",
                  27: "File Explorer",
                  4: "Discord",
                  5: "Spotify",
                  2: "Blender",
                  3: "Obsidian"
                })[i],
        tooltip: "",
        iconUrl: Qt.resolvedUrl("../../../pictures/" + i + ".png"),
        pinned: true,
        running: n > 0,
        active: act === 1,
        minimized: false,
        flashing: false,
        uniqueId: "u" + i,
        exe: ({ 0: "Photoshop.exe", 7: "firefox.exe", 27: "explorer.exe", 4: "Discord.exe", 5: "Spotify.exe" })[i] ?? "",
        hwnd: i,
        progressState: "none",
        progress: 0
      };
      if (grouping || n < 2)
        append(Object.assign({
                               key: "g" + i,
                               windowCount: n
                             }, base));
      else
        for (let k = 0; k < n; k++)
          append(Object.assign({
                                 key: "w" + i + k,
                                 windowCount: 1
                               }, base));
    }
    Desk.tasks = Desk.tasks.concat([r]);
  }
  // An app that does not run takes a moment to get a window
  function activate(i) {
    Desk.log((get(i).running ? "activate " : "start ") + get(i).title);
    if (!get(i).running) {
      const title = get(i).title;
      Desk.later(500, () => Desk.focusTask(title));
      return;
    }
    Desk.focusTask(get(i).title);
  }
  function launch(i) {
    Desk.log("TLAUNCH" + " " + i);
  }
  // As waku does it: reads the file, changes it, writes it back
  function togglePin(i) {
    const id = get(i).uniqueId, on = !get(i).pinned;
    const file = JSON.parse(Desk.files["taskbar_pinned.json"] || '{"pinned_apps":{},"pinned_order":[]}');
    for (const other of file.pinned_order) {
      let known = false;
      for (let k = 0; k < count; ++k)
        known = known || get(k).uniqueId === other;
      if (!known)
        append({ key: "p" + other, windowCount: 0, title: file.pinned_apps[other].title, tooltip: "", iconUrl: "", pinned: true, running: false, active: false, minimized: false,
                 flashing: false, uniqueId: other, exe: "", hwnd: 0, progressState: "none", progress: 0 });
    }
    file.pinned_order = file.pinned_order.filter(other => other !== id);
    delete file.pinned_apps[id];
    if (on) {
      file.pinned_order.push(id);
      file.pinned_apps[id] = { title: get(i).title };
    }
    Desk.files["taskbar_pinned.json"] = JSON.stringify(file);
    setProperty(i, "pinned", on);
    if (!on && !get(i).running)
      remove(i);
    Desk.filesChanged();
  }
  function middleClick(i) {
  }
  function closeAll(i) {
    Desk.log("CLOSEALL" + " " + i);
  }
  function closeWindow(i) {
    remove(i);
    if (!grouping)
      for (const m of Desk.tasks)
        if (m.grouping)
          for (let k = 0; k < m.count; ++k)
            if (m.get(k).title === "Firefox")
              m.setProperty(k, "windowCount", m.get(k).windowCount - 1);
  }
}
