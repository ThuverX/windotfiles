import QtQuick 6.10
import QtQuick.Window 6.10
import waku
import qs.Commons
import qs.Flyouts

// Finds out what keeps panels from moving smoothly on this PC. It opens and closes Start by itself, each
// time with something else left out, and writes down how often it moved and was drawn.
// tools/frame-test.ps1 uses it, through wakuc.
QtObject {
  id: root
  property Flyout start: null
  property string result: ""             // JSON, once it is done
  readonly property var ways: [
    { name: "as it is", trying: {} },
    { name: "without the phone panel", trying: { phone: false } },
    { name: "taskbar on one screen", trying: { allMonitors: false } },
    { name: "short rise", trying: { rise: "short" } },
    { name: "standing still", trying: { rise: "still" } },
    { name: "still, no phone, one taskbar", trying: { rise: "still", phone: false, allMonitors: false } },
    { name: "without animated content", trying: { motion: "normal" } }
  ]
  readonly property int openings: 3
  property int turn: -1                  // which step it is at; every opening is two, and a pause goes before
  property int drawn: 0
  property var gaps: []                  // milliseconds between one move and the next
  property double _last: 0
  property var _found: []

  function run(): void {
    if (turn >= 0)
      return;
    result = "";
    _found = [];
    turn = 0;
    steps.start();
  }
  function next(): void {
    const each = 2 * openings + 1;
    const way = Math.floor(turn / each), step = turn % each;
    if (step === 0) {
      if (way > 0)
        note(ways[way - 1]);
      if (way >= ways.length) {
        steps.stop();
        Settings.trying = ({});
        turn = -1;
        result = JSON.stringify(_found);
        return;
      }
      Settings.trying = ways[way].trying;
      gaps = [];
      drawn = 0;
    } else if (step % 2 === 1) {
      _last = 0;
      Panels.flip("start", ScreenList.primary);
    } else {
      Panels.closeAll();
    }
    turn++;
  }
  function note(way: var): void {
    const total = Math.max(1, gaps.reduce((sum, gap) => sum + gap, 0));
    _found.push({ way: way.name, moves: Math.round(gaps.length * 1000 / total), pictures: Math.round(drawn * 1000 / total), longest: gaps.reduce((most, gap) => Math.max(most, gap), 0) });
  }

  property Timer _steps: Timer {
    id: steps
    interval: 600
    repeat: true
    onTriggered: root.next()
  }
  readonly property bool _watching: turn >= 0 && start !== null
  property Connections _slide: Connections {
    target: root._watching ? root.start : null
    function onSlideChanged(): void {
      if (!root.start.visible)
        return;
      const now = Date.now();
      if (root._last > 0)
        root.gaps.push(now - root._last);
      root._last = now;
    }
  }
  property Connections _window: Connections {
    target: root._watching ? root.start.contentItem.Window.window : null
    function onFrameSwapped(): void {
      if (root.start.visible && root.start.slide > 0 && root.start.slide < 1)
        root.drawn++;
    }
  }
}
