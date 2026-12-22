pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import qs.modules.common

Singleton {
    id: root

    readonly property string scriptPath: Quickshell.shellPath("scripts/devServers/dev_servers.py")
    property var servers: []

    function refresh() {
        listProcess.running = true;
    }

    function openInBrowser(server) {
        Qt.openUrlExternally(`http://localhost:${server.port}`);
    }

    function stop(server) {
        stopProcess.command = [root.scriptPath, "stop", server.pid, server.port];
        stopProcess.running = true;
    }

    Timer {
        running: Config.options.bar.devServers.enable
        interval: Config.options.bar.devServers.updateInterval
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }

    Process {
        id: listProcess
        command: [root.scriptPath, "list"]
        stdout: StdioCollector {
            onStreamFinished: {
                if (text.length === 0 || text === JSON.stringify(root.servers)) return;
                root.servers = JSON.parse(text);
            }
        }
    }

    Process {
        id: stopProcess
        onExited: refreshAfterStop.restart()
    }

    Timer {
        id: refreshAfterStop
        interval: 600
        onTriggered: root.refresh()
    }
}
