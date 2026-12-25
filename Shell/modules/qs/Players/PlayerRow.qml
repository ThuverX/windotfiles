import QtQuick 6.10

// A part of a player. Expressive: the parts come in one after another; `order` counts from the top.
Item {
  id: root
  required property PlayerStyle style
  property int order: 0
  readonly property real at: Math.max(0, Math.min(1, style.arrive * 1.6 - order * 0.2))
  opacity: at
  transform: Translate {
    y: 44 * (1 - root.at)
  }
}
