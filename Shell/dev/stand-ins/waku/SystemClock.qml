import QtQuick

QtObject {
  enum Precision {
    None,
    Hours,
    Minutes,
    Seconds
  }
  property int precision
  property date date: new Date(2026, 11, 25, 14, 32)
}
