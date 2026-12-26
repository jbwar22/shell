pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
  id: root
  property bool ready: false

  property var detected_monitors: []
  property var capable_monitors: []

  property var controls: { return {
    monitors: capable_monitors,
  }}

  property bool ddcutil_running: true

  property int cap_index: 0
  function runCap(): void {
    if (!ddcutil_running) {
      ddcutil_running = true
      capabilities.command = [ "ddcutil", "-d", detected_monitors[cap_index].display, "capabilities" ]
      capabilities.running = true
    }
  }

  property int get_index: 0
  function runGet(index, callback): void {
    if (!ddcutil_running) {
      ddcutil_running = true
      get_index = index
      get10.command = [ "ddcutil", "-d", capable_monitors[index].display, "getvcp", "10" ]
      get10.callback = callback ? callback : (() => {})
      get10.running = true
    }
  }

  property bool setLoopRunning: false
  function runSetLoop(cont): void {
    if (!cont && setLoopRunning) return
    setLoopRunning = true
    let found = false
    for (let monitor of capable_monitors) {
      if (monitor.brightness != monitor.brightnessDesired) {
        let desired = monitor.brightnessDesired
        found = true
        ddcutil_running = true
        set10.command = [ "ddcutil", "-d", monitor.display, "setvcp", "10", desired ]
        set10.callback = () => {
          monitor.brightness = desired
          runSetLoop(true)
        }
        set10.running = true
        break
      }
    }
    if (!found) setLoopRunning = false
  }

  function set(index, value): void {
    if (ready) {
      capable_monitors[index].brightnessDesired = value
      runSetLoop()
    }
  }

  Process {
    id: detect
    command: [ "ddcutil", "detect" ]
    running: true
    stdout: StdioCollector {
      onStreamFinished: {
        let lines = text.split('\n')

        let display = null
        let mfg = null
        let model = null
        let serial = null

        for (let line of lines) {
          let re_display = /^Display (\d+)$/.exec(line)
          if (re_display) {
            display = parseInt(re_display[1])
          }

          let re_mfg = /^\s+Mfg id:\s+(.*)$/.exec(line)
          if (re_mfg) {
            mfg = re_mfg[1]
          }

          let re_model = /^\s+Model:\s+(.*)$/.exec(line)
          if (re_model) {
            model = re_model[1]
          }

          let re_serial = /^\s+Serial number:\s+(.*)$/.exec(line)
          if (re_serial) {
            serial = re_serial[1]
          }

          let re_vcp = /^\s+VCP version:\s+(.*)$/.exec(line)
          if (re_vcp) {
            detected_monitors.push({
              display,
              mfg,
              model,
              serial
            })
          }
        }

        console.log('Brightness: detected ' + detected_monitors.length + ' monitors')

        capable_monitors = []

        ddcutil_running = false

        if (detected_monitors && detected_monitors.length) {
          cap_index = 0
          runCap()
        } else {
          runSetLoop()
        }
      }
    }
  }

  Process {
    id: capabilities
    running: false
    stdout: StdioCollector {
      onStreamFinished: {
        let lines = text.split('\n')
        let capable = false
        let index = 0

        for (let line of lines) {
          let re_brightness = /\s+Feature: 10 \(Brightness\)/.exec(line)
          if (re_brightness) {
            capable = true
            capable_monitors.push({
              display: detected_monitors[cap_index].display,
              mfg: detected_monitors[cap_index].mfg,
              model: detected_monitors[cap_index].model,
              serial: detected_monitors[cap_index].serial,
              brightness: 0,
              brightnessDesired: null,
              brightnessMax: 1,
            })
            index = capable_monitors.length - 1
            break
          }
        }

        let next = () => {
          if (cap_index + 1 < detected_monitors.length) {
            cap_index++
            runCap()
          } else {
            ready = true
          }
        }

        ddcutil_running = false

        if (capable) {
          console.log('Brightness: monitor ' + cap_index + ' (' + capable_monitors[index].model + ') is capable')
          runGet(index, (cur) => {
            capable_monitors[get_index].brightnessDesired = cur
            next()
          })
        } else {
          next()
        }
      }
    }
  }

  Process {
    id: get10
    property var callback: (() => {})
    running: false
    stdout: StdioCollector {
      onStreamFinished: {
        let cur = 0
        let max = 1
        let re_get = /: current value =\s+(\d+), max value =\s+(\d+)/.exec(text)
        if (re_get) {
          cur = re_get[1]
          max = re_get[2]
          console.log('Got brightness for monitor ' + get_index + ':', cur, max)
        } else {
          console.log('Failed to get brightness for monitor ' + get_index)
        }
        capable_monitors[get_index].brightness = cur
        capable_monitors[get_index].brightnessMax = max
        ddcutil_running = false
        get10.callback(cur, max)
      }
    }
  }

  Process {
    id: set10
    property var callback: (() => {})
    running: false
    stdout: StdioCollector {
      onStreamFinished: {
        ddcutil_running = false
        set10.callback()
      }
    }
  }
}

