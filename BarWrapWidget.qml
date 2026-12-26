import Quickshell
import QtQuick

Item {
  id: root
  required property var label
  readonly property ScreenSettingsData screenSettings: ScreenSettings.get(QsWindow.window?.screen)

  property int extraWidth: 0

  required default property Item child

  implicitHeight: root.screenSettings.barHeight
  implicitWidth: bwrap.implicitWidth + extraWidth

  Item {
    id: bwrap
    implicitHeight: text.implicitHeight

    property var tw: Math.ceil(text.implicitWidth)
    implicitWidth: tw + 8 + root.child.width
    width: parent.width - root.extraWidth

    y: parent.height - height - root.screenSettings.baseline

    Item {
      implicitWidth: root.child.implicitWidth
      height: root.screenSettings.wbarHeight
      x: bwrap.tw + 4
      y: parent.height - height - root.screenSettings.wbarBase

      children: root.child
      Binding { root.child.height: root.screenSettings.wbarHeight }
    }

    // label

    Text {
      id: text
      text: label

      color: "#FFFFFF"
      font {
        pixelSize: root.screenSettings.fontSize
        family: "Noto Sans Mono"
      }
    }

    // left boundry

    Rectangle {
      height: root.screenSettings.wbarHeight
      width: 1
      x: bwrap.tw
      y: parent.height - height - root.screenSettings.wbarBase
      color: "#FFFFFF"
    }

    Rectangle {
      height: 1
      width: 3
      x: bwrap.tw
      y: parent.height - height - root.screenSettings.wbarBase
      color: "#FFFFFF"
    }

    Rectangle {
      height: 1
      width: 3
      x: bwrap.tw
      y: parent.height - height - root.screenSettings.wbarBase - root.screenSettings.wbarHeight + 1
      color: "#FFFFFF"
    }

    // right boundry

    Rectangle {
      height: root.screenSettings.wbarHeight
      width: 1
      x: bwrap.width - 1
      y: parent.height - height - root.screenSettings.wbarBase
      color: "#FFFFFF"
    }

    Rectangle {
      height: 1
      width: 3
      x: bwrap.width - 3
      y: parent.height - height - root.screenSettings.wbarBase
      color: "#FFFFFF"
    }

    Rectangle {
      height: 1
      width: 3
      x: bwrap.width - 3
      y: parent.height - height - root.screenSettings.wbarBase - root.screenSettings.wbarHeight + 1
      color: "#FFFFFF"
    }
  }
}

