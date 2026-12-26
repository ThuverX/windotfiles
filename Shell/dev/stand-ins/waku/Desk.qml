pragma Singleton
import QtQuick

// What the stand-ins share: the screen they draw on, the windows that are open, the files that were
// saved, and what the shell asked Windows to do (`done`).
QtObject {
  id: root
  // ---- the screen
  property bool plain: false             // no blur or shadows: they are slow without a graphics card
  property Item scene: null              // panels are drawn in here
  property Item under: null              // and blur what is in here
  property int top: 10                   // the highest z in use
  property var windows: []               // every PanelWindow

  // ---- example windows and the taskbar buttons that go with them
  property var tasks: []                 // every TaskbarModel
  property string front: "Photoshop"
  property bool desktopShown: false

  // ---- pretend files and answers
  // The card is made up: Microsoft does not say what is in the real one.
  property var files: ({ "StartMenuCompanion.json": JSON.stringify({"type": "AdaptiveCard", "version": "1.1", "speak": "Pixel 9 - Connected to your PC", "body": [{"type": "Column", "selectAction": {"type": "Action.OpenUrl", "url": "ms-phone:remoting"}, "items": [{"type": "ImageSet", "images": [{"type": "Image", "url": "data:image/png;base64,/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAYEBQYFBAYGBQYHBwYIChAKCgkJChQODwwQFxQYGBcUFhYaHSUfGhsjHBYWICwgIyYnKSopGR8tMC0oMCUoKSj/2wBDAQcHBwoIChMKChMoGhYaKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCj/wAARCAB8AD4DASIAAhEBAxEB/8QAHwAAAQUBAQEBAQEAAAAAAAAAAAECAwQFBgcICQoL/8QAtRAAAgEDAwIEAwUFBAQAAAF9AQIDAAQRBRIhMUEGE1FhByJxFDKBkaEII0KxwRVS0fAkM2JyggkKFhcYGRolJicoKSo0NTY3ODk6Q0RFRkdISUpTVFVWV1hZWmNkZWZnaGlqc3R1dnd4eXqDhIWGh4iJipKTlJWWl5iZmqKjpKWmp6ipqrKztLW2t7i5usLDxMXGx8jJytLT1NXW19jZ2uHi4+Tl5ufo6erx8vP09fb3+Pn6/8QAHwEAAwEBAQEBAQEBAQAAAAAAAAECAwQFBgcICQoL/8QAtREAAgECBAQDBAcFBAQAAQJ3AAECAxEEBSExBhJBUQdhcRMiMoEIFEKRobHBCSMzUvAVYnLRChYkNOEl8RcYGRomJygpKjU2Nzg5OkNERUZHSElKU1RVVldYWVpjZGVmZ2hpanN0dXZ3eHl6goOEhYaHiImKkpOUlZaXmJmaoqOkpaanqKmqsrO0tba3uLm6wsPExcbHyMnK0tPU1dbX2Nna4uPk5ebn6Onq8vP09fb3+Pn6/9oADAMBAAIRAxEAPwD5h20Yp+KMV02MrjMUYp+DUscJYjPSmo3C5FHGXNalnaZ7VJZ2mSvFdBYWJIPFbRgo6swq1lBFS2svu8VbWx4PFb9pYcp8tXE0/g/L3pOokeVUxqTPMPsxx0ppteeldIbL5elNNl8x4rXlR6Xt0c+tr04q7bWeSeDWpHZdOK0bWyyx4oskRUxKSKthY5KcV02n2ICsSKfp9iAEJFaErrDG4Fc9SpfRHh4rFuT5YjlCRFOBnFCXAwfrWVc3mHXntVNb3rz3rCzZxqjKSuyc2PyDjvSGx+c8dq6DMWwcd6XbEXP0rb2rNPrkjn47HheO9aVtZBSxI4xV3MaquB3qGe5A8zBxxUuo2RPETnoglkWJEArD1C9wJOaW/vcAc1yup3/3gDRGJ0YbDObuyzeX+GGTVD+0Rz81Y80rSNkk1EB71pyntwwsUtT1UXfyjnvUgu/mPPauVF+McHvUgvuT83alyHjvCM6N7v5F571Qu7373PWsiS/GBzWZeX5OQD1pqBrSwbbLGpX/AGB5rAldpGJNPkYucmmYrRRsetSpqmtCPFGKkxRinY1uTb2H8RpRK/rRtoC1diLIQyOeppnNSbaNuaLAR4oxUm2jbRYdyPFGKk20baLBcl20bal20baZFyLbRtqXbRtoC5Fto21Lto20Bci20bal20EAdaAuZ4mf++fzpfOk/vVl0oYjoT+dcnOdHs0aguJf75o+0S/3/wBKzRK4/iNOE7jrg0/aC9maIuZf736Uv2qX/Z/KqC3A/iX8qlWRG6MKpT8yXDyLRupD6flTTO/qPyqKindisjPooorA6AooooAKKKKAFDEdCRRvb+8fzpKKAP/Z"}, {"type": "Image", "url": "data:image/png;base64,iVBOR"}]}]}, {"type": "ColumnSet", "columns": [{"type": "Column", "items": [{"type": "TextBlock", "text": "Pixel 9"}, {"type": "TextBlock", "text": "Connected"}]}, {"type": "Column", "items": [{"type": "Image", "url": "ms-appx:///battery.png", "altText": "Battery 78% remaining"}, {"type": "TextBlock", "text": "78%"}]}]}, {"type": "ColumnSet", "columns": [{"type": "Column", "selectAction": {"type": "Action.OpenUrl", "url": "ms-phone:messages?ref=StartMenu", "title": "Messages"}, "items": [{"type": "Image", "url": "ms-appx:///icon.png"}, {"type": "TextBlock", "text": "Messages"}]}, {"type": "Column", "selectAction": {"type": "Action.OpenUrl", "url": "ms-phone:calls?ref=StartMenu", "title": "Calls"}, "items": [{"type": "Image", "url": "ms-appx:///icon.png"}, {"type": "TextBlock", "text": "Calls"}]}, {"type": "Column", "selectAction": {"type": "Action.OpenUrl", "url": "ms-phone:photos?ref=StartMenu", "title": "Photos"}, "items": [{"type": "Image", "url": "ms-appx:///icon.png"}, {"type": "TextBlock", "text": "Photos"}]}, {"type": "Column", "selectAction": {"type": "Action.OpenUrl", "url": "ms-phone:send?ref=StartMenu", "title": "Send files"}, "items": [{"type": "TextBlock", "text": "Send files"}]}]}, {"type": "TextBlock", "text": "Recent"}, {"type": "Container", "selectAction": {"type": "Action.OpenUrl", "url": "ms-phone:messages?thread=4"}, "items": [{"type": "TextBlock", "text": "Mila"}, {"type": "TextBlock", "text": "Train is ten minutes late, save me a seat"}, {"type": "TextBlock", "text": "14:21"}]}, {"type": "Container", "selectAction": {"type": "Action.OpenUrl", "url": "ms-phone:calls?id=2"}, "items": [{"type": "TextBlock", "text": "Missed call"}, {"type": "TextBlock", "text": "Bike shop"}, {"type": "TextBlock", "text": "11:02"}]}, {"type": "Container", "selectAction": {"type": "Action.OpenUrl", "url": "ms-phone:messages?thread=9"}, "items": [{"type": "TextBlock", "text": "Jonas"}, {"type": "TextBlock", "text": "Did you see the new build? The lighting is so much better"}, {"type": "TextBlock", "text": "Yesterday"}]}, {"type": "Container", "isVisible": false, "selectAction": {"type": "Action.OpenUrl", "url": "ms-phone:phonescreen?ref=StartMenu", "title": "Open phone screen"}, "items": [{"type": "TextBlock", "text": "Open phone screen"}]}, {"type": "Container", "isVisible": false, "selectAction": {"type": "Action.OpenUrl", "url": "ms-phone:hidden"}, "items": [{"type": "TextBlock", "text": "Hidden"}, {"type": "TextBlock", "text": "x"}]}]}) })
  property var battery: null             // { percent, charging, plugged, seconds } on a laptop
  property var indexed: ["Taxes 2025.pdf", "Taxes 2024.pdf", "tax letter.docx", "notes.md"]       // what the index of Windows knows
  property var done: []
  property var engine: ({
      exe: "C:/Steam/wallpaper64.exe",
      running: true,
      now: [],
      playlists: ["Evenings", "Rain"],
      items: ["Neon Harbour", "Quiet Garden", "Rainy Station", "Golden Tide", "Paper Clouds", "Lost Arcade"].map((name, i) => {
        const folder = String(Qt.resolvedUrl("../../pictures/moving/" + (i + 1))).replace("file://", "");
        return { path: folder + "/project.json", name: name, type: "scene", preview: folder + (i < 2 ? "/preview.gif" : "/preview.jpg") };
      })
    })

  function log(line) {
    done = done.concat([line]);
  }
  property Component timer: Component {
    Timer {}
  }
  function later(ms, run) {
    const t = timer.createObject(root, { interval: ms, running: true });
    t.triggered.connect(() => {
      run();
      t.destroy();
    });
  }
  property var helper: null              // what the helper prints goes to this
  property var helping: null             // the helper itself
  property var recent: null              // the recent files, if not the usual ones
  function recentFiles() {
    if (recent)
      return recent;
    const now = Math.floor(Date.now() / 1000);
    const names = ["notes.md", "texture_atlas.png", "taskbar reference.psd", "Room tone.wav", "waku.log", "CV.docx"];
    return names.map((name, i) => ({ name: name, app: /psd|png/.test(name) ? "photoshop.exe" : "", path: "C:/Files/" + name, time: now - [400, 3000, 9000, 20000, 90000, 200000][i] }));
  }

  function focusTask(title) {
    desktopShown = false;
    front = front === title ? "" : title;
    sync();
  }
  function sync() {
    for (const model of tasks) {
      for (let i = 0; i < model.count; ++i) {
        const active = model.get(i).title === front && !desktopShown;
        model.setProperty(i, "active", active);
        if (active)
          model.setProperty(i, "running", true);
      }
    }
  }
  // A press on the desktop takes the focus away from a panel.
  function press(x, y) {
    for (const window of windows)
      if (window.visible && window.dismissOnBlur && window.keyboardFocus === WlrKeyboardFocus.OnDemand && !window.hit(x, y))
        window.visible = false;
  }
  function pressEscape() {
    for (const window of windows)
      if (window.visible && window.dismissOnEscape && window.keyboardFocus === WlrKeyboardFocus.OnDemand)
        window.visible = false;
  }
}
