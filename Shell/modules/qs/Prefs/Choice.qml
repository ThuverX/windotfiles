import QtQuick 6.10
import qs.Commons
import qs.Widgets

// A setting with a few values, by its name in the store
Option {
  id: root
  property string key: ""
  property var model: []
  NSegments {
    model: root.model
    value: Settings[root.key]
    onPicked: value => Settings.set(root.key, value)
  }
}
