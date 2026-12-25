import QtQuick 6.10
import qs.Commons
import qs.Widgets

// An on/off setting by its name in the store
Option {
  id: root
  property string key: ""
  NToggle {
    checked: root.enabled && Settings[root.key]
    onToggled: on => Settings.set(root.key, on)
  }
}
