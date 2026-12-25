pragma Singleton
import QtQuick 6.10

// Which panel is open, and on which screen: Start, a flyout or the settings. One at a time, as on
// Windows. A panel is a Flyout with a `key`; it opens when `open` becomes that key.
QtObject {
  id: root
  property string open: ""               // a key, or "" for none
  property var screen: null
  property string page: "look"           // of the settings panel
  property var trayPins: null            // the taskbar's pinned and hidden tray icons
  property real rightEdge: 0             // how far the end of the taskbar is from the screen edge
  property real musicAt: 960
  property string _lastClosed: ""
  property double _closedAt: 0

  // Another panel instead of this one, on the same screen.
  function swap(name: string): void {
    open = name;
  }

  // Sent once a flyout is on the screen, so the taskbar can put itself back on top of it.
  signal raiseTaskbar
  // The taskbar's shared right-click menu: x is the centre, in the screen's coordinates.
  signal menuRequested(var screen, real x, var model)

  // A press on the taskbar first closes a focused flyout; the click that follows must not reopen it.
  // That goes for one click; the next one opens it again, however fast.
  function toggle(name: string, on: var): void {
    const closedByPress = _lastClosed === name && Date.now() - _closedAt < 300;
    _lastClosed = "";
    if (!closedByPress || open !== "")
      flip(name, on);
  }
  // The same for a key, which takes no focus away
  function flip(name: string, on: var): void {
    if (open === name && screen === on) {
      open = "";
      return;
    }
    screen = on;
    open = name;
  }
  // A panel went away. If nobody here asked for that, it lost the focus or you pressed Escape.
  function dismissed(name: string): void {
    if (open !== name)
      return;
    _lastClosed = name;
    _closedAt = Date.now();
    open = "";
  }
  function closeAll(): void {
    open = "";
  }
}
