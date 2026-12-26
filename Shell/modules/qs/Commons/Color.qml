pragma Singleton
import QtQuick 6.10
import Quickshell.Io
import waku.services as S

// Colours: the Windows 11 design tokens, the glass of the look in use, and the accent.
QtObject {
  id: root
  readonly property bool dark: Look.now.night || (Settings.theme === "system" ? S.ControlCenter.darkMode : Settings.theme === "dark")

  readonly property color text: dark ? "#ffffff" : "#e4000000"
  readonly property color textSecondary: dark ? "#c5ffffff" : "#9e000000"
  readonly property color textTertiary: dark ? "#87ffffff" : "#72000000"
  readonly property color textDisabled: dark ? "#5dffffff" : "#5c000000"

  // Subtle: nothing until you point at it (taskbar, Start tiles, menu rows)
  readonly property color subtleHover: dark ? "#0fffffff" : "#0a000000"
  readonly property color subtlePressed: dark ? "#0affffff" : "#06000000"
  // Taskbar plates are a step stronger than list rows
  readonly property color plateHover: dark ? "#14ffffff" : "#80ffffff"
  readonly property color platePressed: dark ? "#0cffffff" : "#4dffffff"
  readonly property color plateActive: dark ? "#17ffffff" : "#a6ffffff"
  readonly property color plateStroke: !Look.bar.strokes ? "transparent" : dark ? "#12ffffff" : "#0f000000"

  readonly property color control: dark ? "#0fffffff" : "#b3ffffff"
  readonly property color controlHover: dark ? "#15ffffff" : "#80f9f9f9"
  readonly property color controlPressed: dark ? "#08ffffff" : "#4df9f9f9"
  readonly property color controlStroke: !Look.now.strokes ? "transparent" : dark ? "#12ffffff" : "#0f000000"
  readonly property color strongStroke: dark ? "#8bffffff" : "#72000000"
  readonly property color knob: dark ? "#454545" : "#ffffff"
  readonly property color input: dark ? "#4d000000" : "#b3ffffff"

  readonly property color card: dark ? "#0dffffff" : "#b3ffffff"
  readonly property color cardStroke: !Look.now.strokes ? "transparent" : dark ? "#19000000" : "#0f000000"
  readonly property color layer: dark ? "#09ffffff" : "#40ffffff"
  readonly property color divider: dark ? "#15ffffff" : "#0f000000"
  readonly property color scrollThumb: dark ? "#8bffffff" : "#72000000"
  readonly property color listening: "#ff9f43"  // an app uses the microphone
  readonly property color watching: "#4cd97b"   // or the camera
  readonly property color attention: "#e81123"  // an app that wants you, and closing
  readonly property color danger: "#f0474f"     // under what ends your session
  // Red words
  readonly property color error: dark ? "#ff99a4" : "#c42b1c"

  // A look draws with a little white over its dark glass. On light glass that becomes a little black.
  function over(shade: color): color {
    return dark ? shade : Qt.rgba(0, 0, 0, shade.a * 0.62);
  }

  // Green on black, for what looks like a display
  readonly property color lcd: "#c8f08a"
  readonly property color lcdDim: "#8fae62"

  // What acrylic is tinted with
  readonly property color taskbarGlass: backing(Look.bar.glass)
  readonly property color flyoutGlass: backing(Look.now.sheet)
  readonly property color menuGlass: backing(Look.now.menu)

  // ---- the colour behind things
  // How it follows from the accent: `turn` is how far to go round the colour wheel.
  readonly property var harmonies: [
    { key: "same", text: "Match accent", turn: 0 },
    { key: "analogous", text: "Analogous", turn: 30 },
    { key: "square", text: "Square", turn: 90 },
    { key: "triadic", text: "Triadic", turn: 120 },
    { key: "split", text: "Split complementary", turn: 150 },
    { key: "complementary", text: "Complementary", turn: 180 },
    { key: "neutral", text: "Neutral" },
    { key: "look", text: "Style default" }
  ]
  // A look draws its glass and glows in colours that suit its own accent. This gives such a colour the
  // hue that goes with the accent in use, as light as it was drawn. `how` is one of the harmonies. Looks are drawn
  // dark; in light mode what is darkest becomes lightest.
  function backing(drawn: color, how: var): color {
    const wish = how || Settings.backing;
    if (wish === "look" || (wish === "same" && chosen === "look"))
      return dark ? drawn : Qt.hsla(Math.max(0, drawn.hslHue), drawn.hslSaturation * 0.6, bright(drawn), drawn.a);
    const harmony = harmonies.find(h => h.key === wish) ?? harmonies[0];
    const grey = harmony.turn === undefined || accent.hslSaturation < 0.08;
    const hue = (Math.max(0, accent.hslHue) + (harmony.turn ?? 0) / 360) % 1;
    const strength = Math.min(1, Math.max(0.32, drawn.hslSaturation) * 2 * Settings.backingPower);
    return Qt.hsla(hue, grey ? 0 : strength, dark ? drawn.hslLightness : bright(drawn), drawn.a);
  }
  function bright(drawn: color): real {
    return 1 - 0.36 * drawn.hslLightness;
  }

  // Windows keeps seven shades of the accent; dark mode uses the second lightest, light mode the
  // one just below the accent itself.
  property color accentLight: "#4cc2ff"
  property color accentDark: "#005fb8"
  // Your own choice from the settings panel goes over the look's
  readonly property string chosen: Settings.accent
  readonly property bool own: chosen !== "look" && chosen !== "windows"
  readonly property bool drawn: chosen === "look" && Look.now.accent.a > 0
  readonly property color picked: !own ? "#000000" : chosen === "wallpaper" ? Settings.wallAccent : chosen
  readonly property color accent: own ? visibly(picked) : drawn ? visibly(Look.now.accent) : visibly(dark ? accentLight : accentDark)
  readonly property color accentText: drawn && dark ? Look.now.accentInk : luminance(accent) > 0.2 ? (own ? "#101014" : "#000000") : luminance(accent) > 0.18 ? "#000000" : "#ffffff"
  // How bright a colour is to the eye, from 0 to 1. Around 0.18 black and white are as easy to read on it.
  function luminance(shade: color): real {
    const part = value => value <= 0.04 ? value / 12.92 : Math.pow((value + 0.055) / 1.055, 2.4);
    return 0.2126 * part(shade.r) + 0.7152 * part(shade.g) + 0.0722 * part(shade.b);
  }
  // Windows and a wallpaper can come up with an accent that is as dark as what it is drawn on
  function visibly(shade: color): color {
    let seen = shade;
    const colorful = dark ? 1 : 0.8;
    for (let light = shade.hslLightness; dark ? luminance(seen) < 0.16 && light < 1 : luminance(seen) > 0.15 && light > 0; light += dark ? 0.03 : -0.03)
      seen = Qt.hsla(Math.max(0, shade.hslHue), shade.hslSaturation * colorful, light, 1);
    return seen;
  }

  // For programs outside the shell, such as an Oh My Posh prompt: %LOCALAPPDATA%\waku\win11_colors.json
  readonly property string shared: JSON.stringify({ accent: String(accent), ink: String(accentText), plate: String(backing("#262a38")) }, null, 2) + "\n"
  onSharedChanged: _sharing.restart()
  Component.onCompleted: _sharing.restart()
  property Timer _sharing: Timer {
    interval: 500                        // while you pick a colour it goes past many
    onTriggered: root._sharedFile.setText(root.shared)
  }
  property FileView _sharedFile: FileView {
    path: Settings.localFolder + "/win11_colors.json"
    printErrors: false
    preload: false
  }

  property Process _palette: Process {
    running: true
    command: ["reg", "query", "HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Explorer\\Accent", "/v", "AccentPalette"]
    stdout: StdioCollector {
      onStreamFinished: {
        const hex = /REG_BINARY\s+([0-9A-Fa-f]{64})/.exec(text);
        if (!hex)
          return;
        root.accentLight = "#" + hex[1].substr(8, 6);
        root.accentDark = "#" + hex[1].substr(32, 6);
      }
    }
  }
}
