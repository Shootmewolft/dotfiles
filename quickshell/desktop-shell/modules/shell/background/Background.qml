pragma ComponentBehavior: Bound

import qs
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.common.functions as CF
import QtQuick
import Qt5Compat.GraphicalEffects
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland

Variants {
    id: root

    readonly property list<string> videoExtensions: [".mp4", ".webm", ".mkv", ".avi", ".mov"]

    model: Quickshell.screens

    PanelWindow {
        id: bgRoot

        required property var modelData

        readonly property HyprlandMonitor monitor: Hyprland.monitorFor(modelData)
        readonly property bool hasFullscreenWindow: Hyprland.workspaces.values.some(workspace => workspace.active && workspace.monitor?.name === monitor?.name && workspace.toplevels.values.some(window => window.wayland?.fullscreen))
        readonly property string wallpaperPath: Config.options.background.wallpaperPath
        readonly property bool wallpaperIsVideo: root.videoExtensions.some(extension => wallpaperPath.endsWith(extension))

        screen: modelData
        visible: GlobalStates.screenLocked || !hasFullscreenWindow || !Config.options.background.hideWhenFullscreen
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: (GlobalStates.screenLocked && !scaleAnim.running) ? WlrLayer.Overlay : WlrLayer.Bottom
        WlrLayershell.namespace: "quickshell:background"
        color: "transparent"
        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }

        StyledImage {
            id: wallpaper
            anchors.fill: parent
            visible: opacity > 0 && !blurLoader.active
            opacity: (status === Image.Ready && !bgRoot.wallpaperIsVideo) ? 1 : 0
            cache: false
            fillMode: Image.PreserveAspectCrop
            source: bgRoot.wallpaperIsVideo ? Config.options.background.thumbnailPath : bgRoot.wallpaperPath
        }

        Loader {
            id: blurLoader
            active: Config.options.lock.blur.enable && (GlobalStates.screenLocked || scaleAnim.running)
            anchors.fill: wallpaper
            scale: GlobalStates.screenLocked ? Config.options.lock.blur.extraZoom : 1
            Behavior on scale {
                NumberAnimation {
                    id: scaleAnim
                    duration: 400
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Appearance.animationCurves.expressiveDefaultSpatial
                }
            }
            sourceComponent: GaussianBlur {
                source: wallpaper
                radius: GlobalStates.screenLocked ? Config.options.lock.blur.radius : 0
                samples: radius * 2 + 1

                Rectangle {
                    opacity: GlobalStates.screenLocked ? 1 : 0
                    anchors.fill: parent
                    color: CF.ColorUtils.transparentize(Appearance.colors.colLayer0, 0.7)
                }
            }
        }
    }
}
