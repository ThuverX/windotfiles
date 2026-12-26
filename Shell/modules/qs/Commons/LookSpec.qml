import QtQuick 6.10

// What a look can decide. The values here are the ones a look gets when it says nothing.
//
// You choose the look of Start, the taskbar, the clock and the tray apart from each other. Looks that draw
// one of the last three alike say so in `barAs`, `clockAs` and `trayAs`; then only one of them is offered.
QtObject {
  property string key: ""
  property string label: ""
  property string start: ""            // its Start menu, a file under qs/Looks
  property bool night: false           // dark in light mode too, because it is made of album art
  // ---- the taskbar
  property string barAs: ""            // the key of the look whose taskbar this is; "" for its own
  property int bar: 48                 // height
  property int inset: 0                // floats this far from the screen edges
  property bool hug: false             // only as wide as what is in it
  property bool centered: true
  property string apps: "icon"         // "icon", "tab" or "key"
  property int icon: 24
  property int plate: 40
  property int cell: 44
  property bool startKey: false         // the Start button is a key cap
  property bool search: false          // a search box next to Start
  property bool taskView: false
  property bool music: true            // what is playing, on the bar
  property bool dayLine: false
  property color glass: "#1c1c1c"
  property real glassTint: 0.80
  // ---- the clock
  property string clockAs: ""
  property string clock: "windows"     // one of the faces in Taskbar/ClockFace.qml
  // ---- the tray: the hidden icons, and quick settings
  property string trayAs: "drift"
  property bool trayList: true         // the hidden icons as a list with names
  property bool trayKeys: false        // the switches as key caps
  // ---- Start, and with it the other panels
  property string mark: "logo"         // what the Start button shows
  property bool keycaps: false         // buttons of the player as key caps
  // Type
  property string text: "Segoe UI Variable Text"
  property string head: "Segoe UI Variable Display"
  property string num: "Segoe UI Variable Text"
  property int strong: 600
  // Surfaces
  property color sheet: "#242424"
  property color menu: "#2c2c2c"
  property real sheetTint: 0.78
  property color accent: "transparent" // transparent: your Windows accent
  property color accentInk: "#000000"
  property bool strokes: false         // hairlines on buttons and cards
  property int control: 6
  // Motion
  property bool lively: true           // icons move in their own way
  property int enter: 300
  property int leave: 150
  // How things arrive. A steeper start is quicker, but then a panel is there after a few large jumps, and
  // that looks as if the frame rate is low.
  property list<real> curve: [0.22, 0.8, 0.28, 1, 1, 1]
  property int gap: 10                 // between a floating taskbar and what opens
}
