import qs.modules.common
import qs.modules.common.widgets
import qs.services
import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower

MouseArea {
    id: root

    readonly property bool powerSaving: PowerProfiles.profile === PowerProfile.PowerSaver
    readonly property color contentColor: Battery.isLowAndNotCharging ? Appearance.colors.colError : Appearance.colors.colOnLayer0

    implicitWidth: contentRow.implicitWidth
    implicitHeight: Appearance.sizes.barHeight
    cursorShape: Qt.PointingHandCursor
    onClicked: batteryPopup.toggle()

    RowLayout {
        id: contentRow
        anchors.centerIn: parent
        spacing: 5

        MaterialSymbol {
            visible: Battery.isCharging || root.powerSaving
            fill: 1
            text: Battery.isCharging ? batteryPopup.chargingIcon : batteryPopup.powerSaverIcon
            iconSize: Appearance.font.pixelSize.normal
            color: root.contentColor
        }

        BatteryGlyph {
            level: Battery.percentage
            color: root.contentColor
        }

        StyledText {
            text: Math.round(Battery.percentage * 100)
            font.pixelSize: Appearance.font.pixelSize.small
            color: root.contentColor
        }
    }

    BatteryPopup {
        id: batteryPopup
        hoverTarget: root
    }
}
