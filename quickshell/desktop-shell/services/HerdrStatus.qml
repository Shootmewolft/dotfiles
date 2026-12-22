pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import qs.modules.common

Singleton {
    id: root

    readonly property QtObject agentStatus: QtObject {
        readonly property string working: "working"
        readonly property string idle: "idle"
        readonly property string blocked: "blocked"
        readonly property string done: "done"
    }
    readonly property string windowTitlePrefix: `${hostnameFile.text().trim()}: `
    readonly property string home: Quickshell.env("HOME")

    property var panes: []
    property string repository: ""
    property string branch: ""
    readonly property var focusedPane: panes.find(pane => pane.focused) ?? null
    readonly property string directory: focusedPane?.foreground_cwd ?? ""
    readonly property string project: repository || (directory === home ? "~" : directory.split("/").pop())
    readonly property int workingCount: panes.filter(pane => pane.agent && pane.agent_status === agentStatus.working).length

    function ownsWindow(title) {
        return root.focusedPane !== null && title.startsWith(root.windowTitlePrefix);
    }

    function refresh() {
        listProcess.running = true;
    }

    FileView {
        id: hostnameFile
        path: "/etc/hostname"
        blockLoading: true
    }

    Timer {
        running: true
        interval: Config.options.bar.windowContext.updateInterval
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }

    Process {
        id: listProcess
        command: ["herdr", "pane", "list"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.panes = text.startsWith("{") ? JSON.parse(text).result?.panes ?? [] : [];
                if (root.directory.length > 0) repositoryProcess.exec(["git", "-C", root.directory, "rev-parse", "--show-toplevel", "--abbrev-ref", "HEAD"]);
            }
        }
    }

    Process {
        id: repositoryProcess
        stdout: StdioCollector {
            onStreamFinished: {
                const [topLevel = "", branch = ""] = text.trim().split("\n");
                root.repository = topLevel.split("/").pop();
                root.branch = branch;
            }
        }
    }
}
