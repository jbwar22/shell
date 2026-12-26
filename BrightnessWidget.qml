import Quickshell
import QtQuick


Item {
  id: root
  property ScreenSettingsData screenSettings: ScreenSettings.get(QsWindow.window?.screen)

  property var set: Brightness.set
  property bool ready: Brightness.ready

  property var dim: false

  implicitHeight: root.screenSettings.barHeight
  implicitWidth: twrap.implicitWidth

  MouseArea {
    acceptedButtons: Qt.LeftButton
    anchors.fill: parent
    cursorShape: Qt.PointingHandCursor
    hoverEnabled: true
    onClicked: (e) => {
      if (dim) {
        dim = false
        set(0, 80)
        set(1, 100)
        set(2, 70)
      } else {
        dim = true
        set(0, 1)
        set(1, 1)
        set(2, 1)
      }
    }
  }

  Item {
    id: twrap
    implicitHeight: text.implicitHeight
    implicitWidth: text.implicitWidth

    y: parent.height - height - root.screenSettings.baseline

    Text {
      id: text
      text: {
        if (ready) {
          return "B" + (dim ? "D" : "B")
        } else {
          return "BX"
        }
      }

      color: "#FFFFFF"
      font {
        pixelSize: root.screenSettings.fontSize
        family: "Noto Sans Mono"
      }
    }
  }
}
