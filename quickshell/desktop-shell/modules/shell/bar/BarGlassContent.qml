import QtQuick
import QtQuick.Layouts
import Quickshell
import qs
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.common.functions

Item {
    id: root

    readonly property var screen: root.QsWindow.window?.screen
    readonly property bool compact: (screen?.width ?? 0) <= Appearance.sizes.barShortenScreenWidthThreshold
    readonly property bool hasMedia: (MprisController.activePlayer?.trackTitle?.length ?? 0) > 0

    component SectionSeparator: Rectangle {
        Layout.alignment: Qt.AlignVCenter
        implicitWidth: 1
        implicitHeight: Appearance.sizes.baseBarHeight / 3
        color: Appearance.colors.colGlassBorder
    }

    component BarSection: RowLayout {
        height: Appearance.sizes.barHeight
        spacing: Appearance.sizes.barGlassSpacing
    }

    Rectangle {
        anchors.fill: parent
        visible: Config.options.bar.showBackground
        color: Appearance.colors.colBarSurface
    }

    MouseArea {
        id: leftArea
        anchors {
            top: parent.top
            bottom: parent.bottom
            left: parent.left
            right: centerSection.left
        }

        onPressed: GlobalStates.sidebarLeftOpen = !GlobalStates.sidebarLeftOpen

        BarSection {
            anchors {
                left: parent.left
                leftMargin: Appearance.sizes.hyprlandGapsOut + Appearance.sizes.barGlassPadding
                verticalCenter: parent.verticalCenter
            }

            LeftSidebarButton {
                Layout.alignment: Qt.AlignVCenter
                colBackground: ColorUtils.transparentize(Appearance.colors.colLayer1Hover, 1)
            }

            WindowContext {
                visible: !root.compact
                Layout.preferredWidth: Math.min(Appearance.sizes.barGlassTitleWidth, leftArea.width * Appearance.sizes.barGlassTitleWidthRatio)
                Layout.fillHeight: true
            }

            SectionSeparator {
                visible: root.hasMedia && !root.compact
            }

            MediaPlayerWidget {
                visible: root.hasMedia
                textWidth: Math.min(Appearance.sizes.barGlassMediaTextWidth, leftArea.width * Appearance.sizes.barGlassMediaWidthRatio)
                Layout.alignment: Qt.AlignVCenter
            }
        }
    }

    BarSection {
        id: centerSection
        anchors.centerIn: parent

        Workspaces {
            dotsForEmpty: true
            Layout.fillHeight: true
        }
    }

    MouseArea {
        id: rightArea
        anchors {
            top: parent.top
            bottom: parent.bottom
            left: centerSection.right
            right: parent.right
        }

        onPressed: GlobalStates.sidebarRightOpen = !GlobalStates.sidebarRightOpen

        BarSection {
            anchors {
                right: parent.right
                rightMargin: Appearance.sizes.hyprlandGapsOut + Appearance.sizes.barGlassPadding
                verticalCenter: parent.verticalCenter
            }

            SysTray {
                visible: !root.compact && implicitWidth > 0
                showSeparator: false
                Layout.fillHeight: true
                invertSide: Config.options.bar.bottom
            }

            SectionSeparator {
                visible: !root.compact
            }

            ResourceRings {
                Layout.alignment: Qt.AlignVCenter
            }

            SectionSeparator {}

            DevServersIndicator {
                visible: Config.options.bar.devServers.enable && DevServers.servers.length > 0
                Layout.alignment: Qt.AlignVCenter
            }

            BatteryIndicator {
                visible: Battery.available
                Layout.alignment: Qt.AlignVCenter
            }

            RightSidebarButton {
                Layout.alignment: Qt.AlignVCenter
                colBackground: ColorUtils.transparentize(Appearance.colors.colLayer1Hover, 1)
            }

            SectionSeparator {}

            ClockIndicator {
                showDate: Config.options.bar.verbose && !root.compact
                Layout.alignment: Qt.AlignVCenter
            }
        }
    }
}
