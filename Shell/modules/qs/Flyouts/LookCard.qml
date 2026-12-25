import qs.Commons

// A whole look to choose: Start, taskbar, clock and tray at once.
PictureCard {
  required property var look
  picture: "looks/" + look.key
  text: look.label
  mine: Look.isWhole(look)
  onClicked: Look.set(look.key)
}
