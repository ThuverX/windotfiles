pragma Singleton
import QtQuick 6.10

// The looks, and the ones in use. A look is a list of numbers and names (see LookSpec) and a Start menu.
// Start, the panels and the widgets draw themselves by `Look.now`, the taskbar by `Look.bar`, the clock by
// `Look.clock`, the hidden icons and quick settings by `Look.tray`. Each can be another look.
// To add one: copy a LookSpec below, and give it a Start in Looks.
QtObject {
  id: root
  readonly property list<LookSpec> all: [
    LookSpec {
      key: "windows"
      trayAs: "windows"
      trayList: false
      label: "Windows"
      start: "Windows/StartWindows.qml"
      search: true
      taskView: true
      music: false
      strokes: true
      control: 4
      lively: false
      enter: 250
      leave: 167
      curve: [0.1, 0.9, 0.2, 1, 1, 1]
      gap: 12
    },
    LookSpec {
      key: "drift"
      label: "Drift"
      start: "Drift/StartDrift.qml"
      bar: 52
      inset: 8
      plate: 42
      cell: 48
      icon: 26
      mark: "drift"
      clock: "stack"
      text: "Shell Soft"
      head: "Shell Soft"
      num: "Shell Soft"
      strong: 700
      glass: "#1a1c22"
      sheet: "#1d2027"
      menu: "#272a33"
      glassTint: 0.66
      sheetTint: 0.74
      control: 8
      gap: 8
    },
    LookSpec {
      key: "deck"
      label: "Deck"
      start: "Deck/StartDeck.qml"
      bar: 44
      plate: 36
      cell: 42
      icon: 22
      centered: false
      mark: "deck"
      clock: "tall"
      head: "Shell Wide"
      num: "Shell Tall"
      strong: 400
      glass: "#0e0f12"
      sheet: "#0f1115"
      menu: "#1a1d23"
      glassTint: 0.86
      sheetTint: 0.84
      control: 6
      enter: 260
    },
    LookSpec {
      key: "axis"
      barAs: "deck"
      clockAs: "deck"
      label: "Axis"
      start: "Deck/StartAxis.qml"
      bar: 44
      plate: 36
      cell: 42
      icon: 22
      centered: false
      mark: "orbit"
      clock: "tall"
      head: "Shell Wide"
      num: "Shell Tall"
      strong: 400
      glass: "#0c0e15"
      sheet: "#0c0e15"
      menu: "#191d2a"
      glassTint: 0.86
      sheetTint: 0.84
      accent: "#9db9ff"
      accentInk: "#0a1024"
      control: 6
      enter: 260
    },
    LookSpec {
      key: "console"
      trayAs: "console"
      trayKeys: true
      keycaps: true
      label: "Console"
      start: "Deck/StartConsole.qml"
      bar: 48
      plate: 38
      cell: 44
      icon: 23
      centered: false
      startKey: true
      mark: "keys"
      clock: "status"
      head: "Shell Wide"
      num: "Shell Tall"
      strong: 400
      glass: "#0e0f12"
      sheet: "#0f1115"
      menu: "#1a1d23"
      glassTint: 0.88
      sheetTint: 0.88
      accent: "#ff6a2b"
      accentInk: "#1d0d05"
      control: 6
      enter: 240
    },
    LookSpec {
      key: "cover"
      night: true
      label: "Cover"
      start: "Cover/StartCover.qml"
      bar: 56
      inset: 8
      hug: true
      plate: 44
      cell: 50
      icon: 28
      mark: "cover"
      clock: "serif"
      text: "Shell Soft"
      head: "Shell Serif"
      num: "Shell Serif"
      strong: 700
      glass: "#141114"
      sheet: "#151215"
      menu: "#231f23"
      glassTint: 0.62
      sheetTint: 0.70
      accent: "#f2e3d3"
      accentInk: "#1a1416"
      control: 8
      enter: 340
    },
    LookSpec {
      key: "stream"
      clockAs: "drift"
      label: "Stream"
      start: "Stream/StartStream.qml"
      bar: 50
      plate: 38
      cell: 44
      icon: 24
      mark: "stream"
      dayLine: true
      text: "Shell Plain"
      head: "Shell Plain"
      num: "Shell Plain"
      strong: 700
      glass: "#11151c"
      sheet: "#131820"
      menu: "#1e2530"
      glassTint: 0.80
      sheetTint: 0.82
      accent: "#ffb454"
      accentInk: "#231500"
    },
    LookSpec {
      key: "cross"
      barAs: "deck"
      label: "Cross"
      start: "Cross/StartCross.qml"
      bar: 46
      plate: 38
      cell: 44
      icon: 24
      mark: "cross"
      clock: "thin"
      text: "Shell Plain"
      head: "Shell Plain"
      num: "Shell Plain"
      strong: 700
      glass: "#0a0d18"
      sheet: "#0a0d18"
      menu: "#1a2036"
      glassTint: 0.66
      sheetTint: 0.70
      accent: "#ffffff"
      accentInk: "#0a0d18"
      enter: 280
    },
    LookSpec {
      key: "keys"
      label: "Keys"
      start: "Keys/StartKeys.qml"
      bar: 58
      apps: "key"
      icon: 24
      plate: 42
      cell: 50
      mark: "keys"
      clock: "lcd"
      text: "Shell Plain"
      head: "Shell Plain"
      num: "Shell Mono"
      strong: 700
      glass: "#232220"
      sheet: "#262523"
      menu: "#33312e"
      glassTint: 0.97
      sheetTint: 0.97
      accent: "#ff6a2b"
      accentInk: "#1d0d05"
      control: 5
      enter: 220
    },
    LookSpec {
      key: "index"
      label: "Index"
      start: "Index/StartIndex.qml"
      bar: 36
      apps: "tab"
      plate: 28
      cell: 34
      icon: 16
      centered: false
      mark: "index"
      clock: "mono"
      text: "Shell Plain"
      head: "Shell Serif"
      num: "Shell Mono"
      strong: 700
      glass: "#131313"
      sheet: "#141414"
      menu: "#222222"
      glassTint: 0.88
      sheetTint: 0.90
      accent: "#e8e4da"
      accentInk: "#141414"
      control: 4
      enter: 200
    }
  ]

  readonly property string key: now.key
  readonly property bool windows: now.key === "windows"
  readonly property LookSpec now: named(Settings.look)
  // Until you choose these, they are those of the look of Start.
  readonly property LookSpec bar: barOf(named(Settings.barLook || key))
  readonly property LookSpec clock: clockOf(named(Settings.clockLook || key))
  readonly property LookSpec tray: trayOf(named(Settings.trayLook || key))
  function named(wanted: string): LookSpec {
    return all.find(look => look.key === wanted) ?? all[0];
  }
  function barOf(look: LookSpec): LookSpec {
    return look.barAs ? named(look.barAs) : look;
  }
  function clockOf(look: LookSpec): LookSpec {
    return look.clockAs ? named(look.clockAs) : look;
  }
  function trayOf(look: LookSpec): LookSpec {
    return named(look.trayAs);
  }
  // The ones that differ from each other
  readonly property var bars: Array.from(all).filter(look => barOf(look) === look)
  readonly property var clocks: Array.from(all).filter(look => clockOf(look) === look)
  readonly property var trays: Array.from(all).filter(look => trayOf(look) === look)

  // Where the taskbar's items sit: what you chose for this taskbar, or else how it was drawn.
  readonly property bool centered: bar.hug || (Settings.centered[bar.key] ?? Settings.centered[key] ?? (Settings.barLook === "" ? now : bar).centered)

  // The signs the Start button can have; Taskbar/StartMark.qml draws them.
  readonly property var marks: [
    { key: "kade", text: "Kade" },
    { key: "logo", text: "Windows" },
    { key: "panes", text: "Panes" },
    { key: "drift", text: "Dots" },
    { key: "deck", text: "Tiles" },
    { key: "grid", text: "Grid" },
    { key: "orbit", text: "Orbit" },
    { key: "moon", text: "Moon" },
    { key: "spark", text: "Spark" },
    { key: "diamond", text: "Diamond" },
    { key: "bars", text: "Bars" },
    { key: "stream", text: "Lines" },
    { key: "arrow", text: "Arrow" },
    { key: "cover", text: "Asterisk" },
    { key: "keys", text: "Disc" },
    { key: "cross", text: "Cross" },
    { key: "index", text: "Word" }
  ]
  readonly property string mark: marks.some(m => m.key === Settings.startMark) ? Settings.startMark : now.mark

  // All four at once
  function set(next: string): void {
    const look = all.find(look => look.key === next);
    if (!look)
      return;
    Settings.change({
      look: next,
      barLook: barOf(look).key,
      clockLook: clockOf(look).key,
      trayLook: trayOf(look).key,
      centered: alignedAs([barOf(look).key, next], Settings.centered[next] ?? look.centered)
    });
  }
  function isWhole(look: LookSpec): bool {
    return now === look && bar === barOf(look) && clock === clockOf(look) && tray === trayOf(look);
  }
  // One of them: "look" (Start), "barLook", "clockLook" or "trayLook". The others stay as they are.
  function choose(part: string, next: string): void {
    const wanted = {}, kept = { barLook: bar.key, clockLook: clock.key, trayLook: tray.key };
    for (const other in kept)
      if (Settings[other] === "")
        wanted[other] = kept[other];
    if (part === "look" && Settings.centered[bar.key] === undefined)
      wanted.centered = alignedAs(isWhole(now) ? [bar.key, key] : [bar.key], centered);
    wanted[part] = next;
    Settings.change(wanted);
  }
  function align(centre: bool): void {
    Settings.set("centered", alignedAs(isWhole(now) ? [bar.key, key] : [bar.key], centre));
  }
  // Settings.centered with this for some of the looks
  function alignedAs(looks: var, centre: bool): var {
    const next = Object.assign({}, Settings.centered);
    looks.forEach(look => next[look] = centre);
    return next;
  }

  // The typefaces that do not come with Windows
  property list<FontLoader> fonts: [
    FontLoader { source: "../../../assets/fonts/ShellWide.ttf" },
    FontLoader { source: "../../../assets/fonts/ShellTall.ttf" },
    FontLoader { source: "../../../assets/fonts/ShellMono.ttf" },
    FontLoader { source: "../../../assets/fonts/ShellSerif.ttf" },
    FontLoader { source: "../../../assets/fonts/ShellPlain.ttf" },
    FontLoader { source: "../../../assets/fonts/ShellPlain-Bold.ttf" },
    FontLoader { source: "../../../assets/fonts/ShellSoft.ttf" },
    FontLoader { source: "../../../assets/fonts/ShellSoft-Bold.ttf" }
  ]
}
