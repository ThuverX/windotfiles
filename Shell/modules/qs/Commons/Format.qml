pragma Singleton
import QtQuick 6.10

// How times and weeks are written, by Windows' language settings and your own choices.
QtObject {
  readonly property bool twelveHours: Settings.hours === "12"
    || (Settings.hours === "windows" && /a/i.test(Qt.locale().timeFormat(Locale.ShortFormat)))
  readonly property int firstDayOfWeek: Settings.weekStart < 0 ? Qt.locale().firstDayOfWeek % 7 : Settings.weekStart

  function time(date: date, seconds: bool): string {
    if (Settings.hours === "windows" && !seconds)
      return date.toLocaleTimeString(Qt.locale(), Locale.ShortFormat);
    return date.toLocaleTimeString(Qt.locale(), (twelveHours ? "h:mm" : "HH:mm") + (seconds ? ":ss" : "") + (twelveHours ? " AP" : ""));
  }
  // 3:51
  function duration(seconds: real): string {
    const s = Math.max(0, Math.floor(seconds));
    return Math.floor(s / 60) + ":" + String(s % 60).padStart(2, "0");
  }
  // The ISO week a Thursday is in; every week belongs to the year of its Thursday.
  function weekOfThursday(date: date): int {
    const first = new Date(date.getFullYear(), 0, 1);
    return 1 + Math.floor(Math.round((date - first) / 86400000) / 7);
  }
}
