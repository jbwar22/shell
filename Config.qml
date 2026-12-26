pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    readonly property var widgets: adapter.widgets

    FileView {
        property string xdgConfig: Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.config")
        property string configFile: `${xdgConfig}/jbwar22-shell/config.json`

        id: jsonFile
        path: Qt.resolvedUrl(configFile)

        blockLoading: true
        watchChanges: true
        onFileChanged: reload()

        JsonAdapter {
            id: adapter

            property JsonObject widgets: JsonObject {
                property JsonObject brightness: JsonObject {
                    property bool enable: false
                }
            }
        }
    }
}

