import qs.modules.common
import qs.modules.common.functions
import qs.modules.common.widgets
import qs.services
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland

Item {
    id: root

    readonly property string separator: " · "
    readonly property string webBrowserCategory: "WebBrowser"
    readonly property string zedAppId: "dev.zed.Zed"
    readonly property string projectsDirectory: `${HerdrStatus.home}/dev`

    readonly property HyprlandMonitor monitor: Hyprland.monitorFor(root.QsWindow.window?.screen)
    readonly property Toplevel focusedToplevel: ToplevelManager.activeToplevel
    readonly property var largestWindow: HyprlandData.biggestWindowForWorkspace(HyprlandData.monitors[monitor?.id]?.activeWorkspace.id)
    readonly property bool hasWindow: Boolean(largestWindow)
    readonly property bool showsFocused: hasWindow && HyprlandData.activeWorkspace?.monitor === monitor?.name && (focusedToplevel?.activated ?? false)
    readonly property string appId: (showsFocused ? focusedToplevel.appId : largestWindow?.class) ?? ""
    readonly property string windowTitle: (showsFocused ? focusedToplevel.title : largestWindow?.title) ?? ""
    readonly property var desktopEntry: DesktopEntries.applications.values.length > 0 && appId.length > 0 ? DesktopEntries.heuristicLookup(appId) : null
    readonly property string appName: StringUtils.capitalizeFirst(desktopEntry?.name || appId)
    readonly property var zedTitle: appId === zedAppId ? windowTitle.match(/^(.+?) — (.+)$/) : null
    readonly property string zedProject: zedTitle?.[1] ?? ""
    property string zedBranch: ""

    readonly property var context: {
        if (!hasWindow) return desktopContext();
        if (HerdrStatus.ownsWindow(windowTitle)) return herdrContext(HerdrStatus.focusedPane);
        if (zedProject.length > 0) return makeContext([zedProject, zedBranch], zedTitle[2]);
        return appContext();
    }

    implicitWidth: textColumn.implicitWidth
    onZedProjectChanged: {
        zedBranch = "";
        if (zedProject.length > 0) zedBranchProcess.running = true;
    }

    function makeContext(captionParts, headline) {
        return { caption: captionParts.filter(Boolean).join(root.separator), headline };
    }

    function desktopContext() {
        const working = HerdrStatus.workingCount;
        const headline = working === 0 ? Translation.tr("Desktop")
            : working === 1 ? Translation.tr("1 agent working")
            : Translation.tr("%1 agents working").arg(working);
        return makeContext([`${Translation.tr("Workspace")} ${root.monitor?.activeWorkspace?.id ?? 1}`], headline);
    }

    function agentStatusLabel(status) {
        switch (status) {
        case HerdrStatus.agentStatus.working: return Translation.tr("working");
        case HerdrStatus.agentStatus.blocked: return Translation.tr("needs you");
        case HerdrStatus.agentStatus.done: return Translation.tr("done");
        case HerdrStatus.agentStatus.idle: return Translation.tr("idle");
        default: return "";
        }
    }

    function herdrContext(pane) {
        const title = StringUtils.stripShellPrompt(pane.terminal_title_stripped ?? "") || HerdrStatus.project;
        if (!pane.agent) return makeContext([HerdrStatus.project, HerdrStatus.branch], title);
        const agentName = pane.tokens?.badge_model ?? StringUtils.capitalizeFirst(pane.agent);
        return makeContext([HerdrStatus.project, `${agentName} ${agentStatusLabel(pane.agent_status)}`.trim()], title);
    }

    function appContext() {
        const isBrowser = root.desktopEntry?.categories?.includes(root.webBrowserCategory) ?? false;
        const cleanTitle = StringUtils.stripShellPrompt(StringUtils.stripAppName(root.windowTitle, [root.appName, root.appId]));
        const headline = isBrowser ? StringUtils.cleanWebTitle(cleanTitle) : cleanTitle;
        return headline.length > 0 ? makeContext([root.appName], headline) : makeContext([], root.appName);
    }

    Process {
        id: zedBranchProcess
        command: ["bash", "-c", 'repository=$(find "$1" -maxdepth 3 -type d -name "$2" -exec test -e "{}/.git" \\; -print -quit) && [ -n "$repository" ] && git -C "$repository" branch --show-current', "zed-branch", root.projectsDirectory, root.zedProject]
        stdout: StdioCollector {
            onStreamFinished: root.zedBranch = text.trim()
        }
    }

    ColumnLayout {
        id: textColumn
        anchors {
            left: parent.left
            right: parent.right
            verticalCenter: parent.verticalCenter
        }
        spacing: -4

        StyledText {
            Layout.fillWidth: true
            visible: text.length > 0
            font.pixelSize: Appearance.font.pixelSize.smaller
            color: Appearance.colors.colSubtext
            elide: Text.ElideRight
            text: root.context.caption
        }

        StyledText {
            Layout.fillWidth: true
            font.pixelSize: Appearance.font.pixelSize.small
            color: Appearance.colors.colOnLayer0
            elide: Text.ElideRight
            text: root.context.headline
        }
    }
}
