import QtQuick
import waku

QtObject {
  readonly property var now: Desk.battery
  readonly property bool available: now !== null && now !== undefined
  readonly property int percent: now?.percent ?? 0
  readonly property bool charging: now?.charging ?? false
  readonly property bool plugged: now?.plugged ?? false
  readonly property int timeRemaining: now?.seconds ?? -1
  readonly property bool healthSupported: available
  readonly property double healthPercentage: 91.4
}
