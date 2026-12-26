import QtQuick
import QtQuick.Layouts

Item {
  id: outer
  required property var screenSettings
  required property var barwidth

  property var adjWidth: barwidth * screenSettings.wvwidth

  property var frac: Memory.frac
  property var rfrac: Memory.rfrac
  property var bfrac: Memory.bfrac
  property var barcolor: Memory.barcolor

  width: adjWidth

  // swap (underneath)
  Rectangle {
    anchors.bottom: parent.bottom
    height: 1 * parent.height / 4
    width: ((outer.adjWidth - 1) * bfrac) + 1
    color: barcolor
  }

  // normal memory
  Rectangle {
    height: parent.height
    width: ((outer.adjWidth - 1) * frac) + 1
    color: barcolor
  }

  // zswap
  Rectangle {
    height: parent.height
    width: ((outer.adjWidth - 1) * rfrac) + 1
    color: "#999"
  }

  // swap (black layer)
  Rectangle {
    anchors.bottom: parent.bottom
    height: 1 * parent.height / 4
    width: ((outer.adjWidth - 1) * (bfrac < frac ? bfrac : frac)) + 1
    color: "#000"
  }
}
