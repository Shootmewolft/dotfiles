import QtQuick
import Quickshell
import Quickshell.Hyprland

StyledPopup {
    id: root

    property bool open: false
    readonly property var contentWindow: root.contentItem?.QsWindow.window ?? null
    readonly property var barWindow: root.hoverTarget?.QsWindow.window ?? null
    readonly property bool shown: contentWindow !== null && contentWindow !== barWindow
    readonly property HyprlandFocusGrab focusGrab: HyprlandFocusGrab {
        active: root.open && root.shown
        windows: [root.contentWindow, root.barWindow]
        onCleared: root.open = false
    }

    active: open

    function toggle() {
        root.open = !root.open;
    }
}
