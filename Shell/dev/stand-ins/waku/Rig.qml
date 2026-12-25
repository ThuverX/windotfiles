pragma Singleton
import QtQuick

QtObject {
  property Item scene
  property Item under
  property int top: 10
  property var windows: []
  property var tasks: []
  property string front: "Photoshop"
  property bool desk: false
  property int notch: 0
  function focusTask(t) {
    desk = false;
    front = front === t ? "" : t;
    sync();
  }
  function sync() {
    for (const m of tasks)
      for (let i = 0; i < m.count; ++i) {
        const r = m.get(i), a = r.title === front && !desk;
        if (r.active !== a)
          m.setProperty(i, "active", a);
        if (a && !r.running)
          m.setProperty(i, "running", true);
        if (a && r.flashing)
          m.setProperty(i, "flashing", false);
      }
  }
  function flag(t, k, v) {
    for (const m of tasks)
      for (let i = 0; i < m.count; ++i)
        if (m.get(i).title === t)
          m.setProperty(i, k, v);
  }
  function press(x, y) {
    for (const w of windows)
      if (w.visible && w.dismissOnBlur && w.keyboardFocus === 2 && !w.hit(x, y) && y < 1032 && !windows.some(o => o
                                                                                                                  !== w && o.visible
                                                                                                                  && o.keyboardFocus
                                                                                                                  === 0 && o.hit(
                                                                                                                    x, y)))
        w.visible = false;
  }
  function doEscape() {
    for (const w of windows)
      if (w.visible && w.dismissOnEscape && w.keyboardFocus === 2)
        w.visible = false;
  }
}
