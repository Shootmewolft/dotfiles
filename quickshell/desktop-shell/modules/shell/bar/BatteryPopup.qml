import qs.modules.common
import qs.modules.common.widgets
import qs.services
import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower

ClickPopup {
    id: root

    readonly property string chargingIcon: "bolt"
    readonly property string powerSaverIcon: "energy_savings_leaf"
    readonly property bool full: Battery.chargeState === UPowerDeviceState.FullyCharged
    readonly property real remainingSeconds: Battery.isCharging ? Battery.timeToFull : Battery.timeToEmpty
    readonly property var powerModes: [
        {
            name: Translation.tr("Saver"),
            icon: root.powerSaverIcon,
            profile: PowerProfile.PowerSaver
        },
        {
            name: Translation.tr("Balanced"),
            icon: "airwave",
            profile: PowerProfile.Balanced
        },
        {
            name: Translation.tr("Performance"),
            icon: "local_fire_department",
            profile: PowerProfile.Performance
        }
    ].filter(mode => mode.profile !== PowerProfile.Performance || PowerProfiles.hasPerformanceProfile)

    function formatTime(seconds) {
        const hours = Math.floor(seconds / 3600);
        const minutes = Math.floor((seconds % 3600) / 60);
        return hours > 0 ? `${hours}h ${minutes}m` : `${minutes}m`;
    }

    ColumnLayout {
        anchors.centerIn: parent
        spacing: 12

        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            StyledText {
                text: `${Math.round(Battery.percentage * 100)}%`
                font.pixelSize: Appearance.font.pixelSize.huge
                font.weight: Font.DemiBold
                color: Battery.isLowAndNotCharging ? Appearance.colors.colError : Appearance.colors.colOnSurfaceVariant
            }

            StyledText {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignRight
                text: root.full ? Translation.tr("Fully charged") : Battery.isCharging ? Translation.tr("Charging") : Battery.isPluggedIn ? Translation.tr("Plugged in") : Translation.tr("On battery")
                color: Appearance.colors.colSubtext
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 4

            StyledPopupValueRow {
                Layout.fillWidth: true
                visible: !root.full && root.remainingSeconds > 0
                icon: "schedule"
                label: Battery.isCharging ? Translation.tr("Time to full:") : Translation.tr("Time to empty:")
                value: root.formatTime(root.remainingSeconds)
            }

            StyledPopupValueRow {
                Layout.fillWidth: true
                visible: !root.full && Battery.energyRate > 0
                icon: root.chargingIcon
                label: Translation.tr("Power:")
                value: `${Battery.energyRate.toFixed(1)} W`
            }

            StyledPopupValueRow {
                Layout.fillWidth: true
                icon: "heart_check"
                label: Translation.tr("Health:")
                value: `${Battery.health.toFixed(0)}%`
            }
        }

        RowLayout {
            spacing: 2

            Repeater {
                model: root.powerModes

                SelectionGroupButton {
                    required property var modelData
                    required property int index
                    leftmost: index === 0
                    rightmost: index === root.powerModes.length - 1
                    buttonIcon: modelData.icon
                    buttonText: modelData.name
                    toggled: PowerProfiles.profile === modelData.profile
                    onClicked: PowerProfiles.profile = modelData.profile
                }
            }
        }
    }
}
