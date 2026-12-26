pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
  id: root
  property string frac
  property string barcolor

  Process {
    id: df
    command: ["df", "/"]
    running: true

    onRunningChanged: {
      if (running) {
        watchdog.start()
      } else {
        watchdog.stop()
      }
    }

    stdout: StdioCollector {
      onStreamFinished: {
        let lines = text.split('\n')
        let rootfs = lines[1].trim().split(/\s+/)
        let total = parseInt(rootfs[1])
        let used = parseInt(rootfs[2])
        root.frac = used / total
        root.barcolor = root.frac > 0.8 ? '#FF0000' : '#FFFFFF'
      }
    }
  }

  Timer {
    interval: 5000
    running: true
    repeat: true
    onTriggered: df.running = true
  }

  Timer {
    id: watchdog
    interval: 10000
    repeat: false
    onTriggered: {
      if (df.running) {
        console.warn("rootfs process timed out")
        df.signal(9)
      }
    }
  }
}

