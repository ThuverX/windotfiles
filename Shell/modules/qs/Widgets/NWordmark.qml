import QtQuick 6.10
import QtQuick.Shapes
import qs.Commons

// The name of the shell, as in assets/brand/kade.svg. Set the height, the width follows.
Item {
  id: root
  implicitHeight: 28
  implicitWidth: height * 542.5 / 187.5
  Shape {
    width: 542.5
    height: 187.5
    scale: root.height / height
    transformOrigin: Item.TopLeft
    preferredRendererType: Shape.CurveRenderer
    ShapePath {
      strokeWidth: -1
      fillColor: Color.text
      fillRule: ShapePath.WindingFill
      PathSvg { path: "M0 0H32V186H0ZM30 130L80 62H121.6L30 169.04ZM48 112L72.96 88.96L125 186H85.96ZM131.5 124A63.5 63.5 0 1 1 258.5 124A63.5 63.5 0 1 1 131.5 124ZM164 124A31 31 0 1 0 226 124A31 31 0 1 0 164 124ZM227 62H259V186H227ZM273.5 124A63.5 63.5 0 1 1 400.5 124A63.5 63.5 0 1 1 273.5 124ZM306 124A31 31 0 1 0 368 124A31 31 0 1 0 306 124ZM369 0H401V186H369ZM417.06 138A63.5 63.5 0 1 1 540.94 138Z" }
    }
    ShapePath {
      strokeWidth: -1
      fillColor: Color.accent
      PathSvg { path: "M420.21 148H510.67L527.57 164.9A63.5 63.5 0 0 1 420.21 148Z" }
    }
  }
}
