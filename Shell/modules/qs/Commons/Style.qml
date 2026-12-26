pragma Singleton
import QtQuick 6.10
import Quickshell

// Sizes, corners and motion: what the look in use asks for, with your own settings on top.
// Text sizes are points: 9 pt is 12 px, 10.5 pt is 14 px.
QtObject {
  id: root

  // ---- text
  readonly property string font: Look.now.text
  readonly property real fontSizeXS: 8.25
  readonly property real fontSizeS: 9        // caption, 12 px
  readonly property real fontSizeM: 10.5     // body, 14 px
  readonly property real fontSizeL: 12       // icon, 16 px
  readonly property real fontSizeXL: 15      // subtitle, 20 px
  readonly property real fontSizeXXL: 21     // title, 28 px
  readonly property int fontWeightRegular: 400
  readonly property int fontWeightSemiBold: 600

  // ---- corners: `control` for what you press, `overlay` for cards; Windows rounds the windows itself
  readonly property int control: Look.now.control
  readonly property int overlay: 8

  // ---- motion
  readonly property real speed: Settings.motion === "off" ? 0 : Settings.speed
  readonly property bool expressive: Settings.motion === "expressive" && speed > 0 && !Settings.calm
  readonly property bool lively: speed > 0 && !Settings.calm && (Look.now.lively || expressive)    // icons and tiles move too
  readonly property int animationFast: ms(83)
  readonly property int animationNormal: ms(167)
  readonly property int animationSlow: ms(250)
  readonly property int enter: ms(Look.now.enter)
  readonly property int leave: ms(Look.now.leave)
  readonly property var decelerate: Array.from(Look.now.curve)
  readonly property var accelerate: [0.7, 0, 1, 0.5, 1, 1]
  // Every duration in the shell goes through this, so the speed setting reaches all of them.
  function ms(n: int): int {
    return speed <= 0 ? 0 : Math.round(n / speed);
  }

  // ---- taskbar; the size setting makes the look's own numbers a step smaller or larger
  // On trial Windows' own taskbar stays, and windows stop at that one, 48 high. One more covers the seam.
  readonly property int taskbar: Math.max(Look.bar.bar + step(-4, 8), Quickshell.env("WIN11_TRIAL") === "1" && inset === 0 ? 49 : 0)
  readonly property int taskbarButton: Look.bar.plate + step(-4, 6)
  readonly property int taskbarCell: Look.bar.cell + step(-4, 8)
  readonly property int taskbarIcon: Look.bar.icon + step(-4, 6)
  readonly property int inset: Look.bar.inset
  // Panels stand on the taskbar, unless you want room there. A floating bar needs it, and Windows has it.
  readonly property int gap: Look.bar.key === "windows" || inset > 0 ? Look.bar.gap : Settings.panelGap ? 10 : 0
  readonly property int above: taskbar + inset + gap         // where panels sit
  readonly property int taskbarSpace: taskbar + 2 * inset     // what windows keep clear of
  function step(compact: int, large: int): int {
    return Settings.size < 0 ? compact : Settings.size > 0 ? large : 0;
  }

  // How much tint goes over the blur: as the look drew it at 0.5, solid at 0, clearest at 1.
  // Light glass needs a little more, or what is dark behind it makes it grey.
  function tint(drawn: real): real {
    const g = Settings.seeThrough, solid = Color.dark ? drawn : drawn + (1 - drawn) * 0.4;
    return g <= 0.5 ? 1 - (1 - solid) * g * 2 : solid * (1 - (g - 0.5) * 1.3);
  }
}
