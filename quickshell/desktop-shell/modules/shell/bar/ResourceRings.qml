import qs.modules.common
import qs.modules.common.widgets
import qs.services
import QtQuick
import QtQuick.Layouts

Item {
    id: root

    readonly property var thresholds: Config.options.bar.resources

    implicitWidth: contentRow.implicitWidth
    implicitHeight: Appearance.sizes.barHeight

    component ResourceRing: RowLayout {
        id: ring
        required property string iconName
        required property real usage
        required property int warningThreshold
        readonly property bool warning: usage * 100 >= warningThreshold
        readonly property color contentColor: warning ? Appearance.colors.colError : Appearance.colors.colOnLayer0
        spacing: 3

        CircularProgress {
            implicitSize: 26
            lineWidth: 2
            gapAngle: 0
            value: Math.min(1, ring.usage)
            colPrimary: ring.contentColor
            colSecondary: Appearance.colors.colGlassBorder

            MaterialSymbol {
                anchors.centerIn: parent
                text: ring.iconName
                fill: 1
                iconSize: Appearance.font.pixelSize.small
                color: ring.contentColor
            }
        }

        StyledText {
            visible: ring.warning
            text: Math.round(ring.usage * 100)
            font.pixelSize: Appearance.font.pixelSize.small
            color: ring.contentColor
        }
    }

    MouseArea {
        id: clickArea
        anchors {
            fill: parent
            leftMargin: -Appearance.sizes.barGlassSpacing
            rightMargin: -Appearance.sizes.barGlassSpacing
        }
        cursorShape: Qt.PointingHandCursor
        onClicked: popup.toggle()
    }

    RowLayout {
        id: contentRow
        anchors.centerIn: parent
        spacing: 6

        ResourceRing {
            iconName: "memory"
            usage: ResourceUsage.memoryUsedPercentage
            warningThreshold: root.thresholds.memoryWarningThreshold
        }

        ResourceRing {
            visible: ResourceUsage.swapTotal > 0
            iconName: "swap_horiz"
            usage: ResourceUsage.swapUsedPercentage
            warningThreshold: root.thresholds.swapWarningThreshold
        }

        ResourceRing {
            iconName: "planner_review"
            usage: ResourceUsage.cpuUsage
            warningThreshold: root.thresholds.cpuWarningThreshold
        }
    }

    ResourcesPopup {
        id: popup
        hoverTarget: clickArea
    }
}
