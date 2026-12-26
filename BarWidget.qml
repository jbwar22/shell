import Quickshell
import QtQuick
import QtQuick.Layouts

Item {
  id: outer
  readonly property ScreenSettingsData screenSettings: ScreenSettings.get(QsWindow.window?.screen)

  required property var frac
  required property var barwidth
  property var barcolor: "#FFFFFF"

  property var adjWidth: barwidth * screenSettings.wvwidth

  implicitWidth: adjWidth

  Rectangle {
    height: parent.height
    width: ((outer.adjWidth - 1) * frac) + 1
    color: barcolor
  }
}
