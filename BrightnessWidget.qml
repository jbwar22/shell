import Quickshell
import QtQuick


Item {
  id: root
  required property var set
  required property bool ready
  required property var screenSettings

  property var dim: false
  property var readyInner: true

  height: root.screenSettings.barHeight
  implicitWidth: twrap.implicitWidth

  MouseArea {
    acceptedButtons: Qt.LeftButton
    anchors.fill: parent
    cursorShape: Qt.PointingHandCursor
    hoverEnabled: true
    onClicked: (e) => {
      if (readyInner) {
        readyInner = false
        if (dim) {
          dim = false
          set(0, 80, () => {
            set(1, 100, () => {
              set(2, 70, () => {
                readyInner = true
              })
            })
          })
        } else {
          dim = true
          set(0, 1, () => {
            set(1, 1, () => {
              set(2, 1, () => {
                readyInner = true
              })
            })
          })
        }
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
          let text = readyInner ? "B" : "X"
          text += dim ? "D" : "B"
          return text
        } else {
          return "XX"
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
