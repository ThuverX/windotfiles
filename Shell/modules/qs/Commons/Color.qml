pragma Singleton
import QtQuick 6.10
import Quickshell.Io
import waku.services as S

// Colours: the Windows 11 design tokens, the glass of the look in use, and the accent.
QtObject {
  id: root
  readonly property bool dark: Settings.theme === "system" ? S.ControlCenter.darkMode : Settings.theme === "dark"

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
  readonly property color attention: "#e81123"  // an app that wants you, and closing
  readonly property color error: dark ? "#ff99a4" : "#c42b1c"

  // Green on black, for what looks like a display
  readonly property color lcd: "#c8f08a"
  readonly property color lcdDim: "#8fae62"

  // What acrylic is tinted with
  readonly property color taskbarGlass: dark ? backing(Look.bar.glass) : "#eeeeee"
  readonly property color flyoutGlass: dark ? backing(Look.now.sheet) : "#f3f3f3"
  readonly property color menuGlass: dark ? backing(Look.now.menu) : "#f9f9f9"

  // ---- the colour behind things
  // How it follows from the accent: `turn` is how far to go round the colour wheel.
  readonly property var harmonies: [
    { key: "same", text: "Same as accent", turn: 0 },
    { key: "analogous", text: "Analogous", turn: 30 },
    { key: "square", text: "Square", turn: 90 },
    { key: "triadic", text: "Triadic", turn: 120 },
    { key: "split", text: "Split complementary", turn: 150 },
    { key: "complementary", text: "Complementary", turn: 180 },
    { key: "neutral", text: "Grey" },
    { key: "look", text: "As the look drew it" }
  ]
  // A look draws its glass and glows in colours that suit its own accent. This gives such a colour the
  // hue that goes with the accent in use, as light as it was drawn. `how` is one of the harmonies.
  function backing(drawn: color, how: var): color {
    const wish = how || Settings.backing;
    if (wish === "look" || (wish === "same" && chosen === "look"))
      return drawn;
    const harmony = harmonies.find(h => h.key === wish) ?? harmonies[0];
    const grey = harmony.turn === undefined || accent.hslSaturation < 0.08;
    const hue = (Math.max(0, accent.hslHue) + (harmony.turn ?? 0) / 360) % 1;
    const strength = Math.min(1, Math.max(0.32, drawn.hslSaturation) * 2 * Settings.backingPower);
    return Qt.hsla(hue, grey ? 0 : strength, drawn.hslLightness, drawn.a);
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
  readonly property color accent: own ? picked : drawn ? Look.now.accent : dark ? accentLight : accentDark
  readonly property color accentText: own ? (picked.r * 0.3 + picked.g * 0.59 + picked.b * 0.11 > 0.45 ? "#101014" : "#ffffff") : drawn ? Look.now.accentInk : dark ? "#000000" : "#ffffff"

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
